import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../apps/data/managed_apps_repository.dart';
import '../../devices/data/device_link_repository.dart';
import '../../rules/data/extra_time_repository.dart';
import '../../rules/data/rules_repository.dart';
import '../../usage/domain/app_usage.dart';
import '../data/child_guard_service.dart';
import '../data/guard_native_source.dart';
import '../domain/guard_snapshot.dart';

part 'guard_providers.g.dart';

/// Luật bố mẹ đặt, đọc từ bản lưu trên máy (drift) -> vẫn hiện khi mất mạng.
@riverpod
Stream<GuardState> childGuardState(Ref ref) {
  final link = ref.watch(linkedChildProvider.select((value) => value.value));
  if (link == null) return Stream.value(GuardState.empty);
  return ref.watch(childGuardServiceProvider).watchCache(link.childId);
}

/// Hôm nay còn được dùng bao lâu (giới hạn + giờ được thêm), tính lại mỗi phút.
@riverpod
TodayAllowance todayAllowance(Ref ref) {
  final state = ref.watch(childGuardStateProvider).value ?? GuardState.empty;
  final timer = Timer(const Duration(minutes: 1), ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return TodayAllowance.compute(state.rules, state.requests, DateTime.now());
}

/// Chu kỳ đồng bộ lại danh sách app đã cài khi app đang mở.
const appsSyncInterval = Duration(minutes: 30);

/// Phiên "bảo vệ" trên máy trẻ khi app đang mở:
/// - Nghe luật, trạng thái app, yêu cầu xin thêm giờ hôm nay (realtime) -> drift -> Kotlin.
/// - Nghe sự kiện "cố mở app bị chặn"/"cài app mới" (EventChannel) -> gửi bố mẹ.
/// - Đồng bộ danh sách app đã cài.
@riverpod
void childGuardSession(Ref ref) {
  final link = ref.watch(linkedChildProvider.select((value) => value.value));
  if (link == null) return;

  final service = ref.watch(childGuardServiceProvider);
  final native = ref.watch(guardNativeSourceProvider);
  final rulesRepository = ref.watch(rulesRepositoryProvider);
  final appsRepository = ref.watch(managedAppsRepositoryProvider);
  final requestsRepository = ref.watch(extraTimeRepositoryProvider);

  void logError(Object e) => debugPrint('Phiên bảo vệ: $e');

  // Có luật cũ trong máy thì áp dụng ngay (kể cả khi đang mất mạng)
  unawaited(service.pushCached(link).catchError(logError));

  final subscriptions = <StreamSubscription<Object?>>[
    rulesRepository.watchRules(link.childId).listen(
      (rules) => unawaited(service.save(link, rules: rules).catchError(logError)),
      onError: logError,
    ),
    appsRepository.watchApps(link.childId).listen(
      (apps) => unawaited(service.save(link, apps: apps).catchError(logError)),
      onError: logError,
    ),
    native.watchEvents().listen((_) => unawaited(service.uploadEvents(link))),
  ];

  // Yêu cầu xin thêm giờ chỉ tính trong ngày -> qua 0 giờ thì nghe ngày mới
  var dayKey = UsageDay.keyOf(DateTime.now());
  StreamSubscription<Object?>? requestsSubscription;
  void listenRequests() {
    unawaited(requestsSubscription?.cancel());
    requestsSubscription = requestsRepository.watchDay(link.childId, dayKey).listen(
      (requests) => unawaited(service.save(link, requests: requests).catchError(logError)),
      onError: logError,
    );
  }

  listenRequests();
  unawaited(service.uploadEvents(link));
  unawaited(service.syncApps(link));

  final minuteTimer = Timer.periodic(const Duration(minutes: 1), (_) {
    final today = UsageDay.keyOf(DateTime.now());
    if (today != dayKey) {
      dayKey = today;
      listenRequests();
      unawaited(service.pushCached(link).catchError(logError));
    }
  });
  final appsTimer = Timer.periodic(appsSyncInterval, (_) => unawaited(service.syncApps(link)));
  final lifecycle = AppLifecycleListener(
    onResume: () {
      unawaited(service.uploadEvents(link));
      unawaited(service.pushCached(link).catchError(logError));
    },
  );

  ref.onDispose(() {
    for (final s in subscriptions) {
      unawaited(s.cancel());
    }
    unawaited(requestsSubscription?.cancel());
    minuteTimer.cancel();
    appsTimer.cancel();
    lifecycle.dispose();
  });
}

/// Việc native nhờ Dart làm khi app hiện lên (màn khóa bấm "Xin thêm thời gian",
/// thông báo nghỉ mắt 20-20-20). Kiểm tra lúc mở và mỗi lần quay lại app.
@riverpod
Stream<PendingAction> pendingActions(Ref ref) {
  final native = ref.watch(guardNativeSourceProvider);
  final controller = StreamController<PendingAction>();
  Future<void> check() async {
    final action = await native.takePendingAction();
    if (action != null && !controller.isClosed) controller.add(action);
  }

  unawaited(check());
  final lifecycle = AppLifecycleListener(onResume: () => unawaited(check()));
  ref.onDispose(() {
    lifecycle.dispose();
    unawaited(controller.close());
  });
  return controller.stream;
}
