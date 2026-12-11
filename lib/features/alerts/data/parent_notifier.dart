import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/notifications/local_notifications.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/storage/preferences_provider.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../children/data/child_repository.dart';
import '../../protection/data/background_scheduler.dart';
import '../../rules/data/extra_time_repository.dart';
import '../../rules/domain/extra_time_request.dart';
import '../../usage/domain/app_usage.dart';
import '../domain/child_alert.dart';
import 'alerts_repository.dart';

part 'parent_notifier.g.dart';

/// Những gì cần báo cho bố mẹ (hàm thuần, viết unit test được).
///
/// - Yêu cầu xin thêm giờ: đang chờ, của hôm nay, chưa báo.
/// - Cảnh báo: chưa đọc, trong 24 giờ qua, chưa báo.
({List<ExtraTimeRequest> requests, List<ChildAlert> alerts}) selectParentNotifications({
  required String childId,
  required List<ExtraTimeRequest> pending,
  required List<ChildAlert> unread,
  required Set<String> notifiedKeys,
  required DateTime now,
}) {
  final today = UsageDay.keyOf(now);
  return (
    requests: [
      for (final r in pending)
        if (r.isPending && r.date == today && !notifiedKeys.contains(ParentNotifier.requestKey(childId, r.id))) r,
    ],
    alerts: [
      for (final a in unread)
        if (!a.isRead &&
            (a.createdAt == null || now.difference(a.createdAt!) < ParentNotifier.maxAlertAge) &&
            !notifiedKeys.contains(ParentNotifier.alertKey(childId, a.id)))
          a,
    ],
  );
}

/// Báo cho bố mẹ khi máy con gửi yêu cầu / cảnh báo mới - không cần FCM/Cloud Functions:
/// - App đang mở: [parentAlertsWatcher] nghe Firestore realtime.
/// - App đã đóng: tác vụ nền workmanager 15 phút/lần (`runParentCheck` trong background_dispatcher).
class ParentNotifier {
  ParentNotifier(this._prefs, this._notifications, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final SharedPreferencesWithCache _prefs;
  final LocalNotifications _notifications;
  final DateTime Function() _clock;
  Future<void> _queue = Future.value();

  static const maxAlertAge = Duration(hours: 24);
  static const _keep = 300;

  static String requestKey(String childId, String id) => 'r:$childId/$id';
  static String alertKey(String childId, String id) => 'a:$childId/$id';

  /// Hiện thông báo cho các mục mới; trả về số thông báo đã hiện. Gọi tuần tự (tránh báo trùng).
  Future<int> notify({
    required String childId,
    required String childName,
    List<ExtraTimeRequest> pending = const [],
    List<ChildAlert> unread = const [],
  }) {
    final completer = Completer<int>();
    _queue = _queue.then((_) async {
      try {
        completer.complete(await _notify(childId, childName, pending, unread));
      } catch (e) {
        debugPrint('Không báo được cho phụ huynh: $e');
        completer.complete(0);
      }
    });
    return completer.future;
  }

  Future<int> _notify(
    String childId,
    String childName,
    List<ExtraTimeRequest> pending,
    List<ChildAlert> unread,
  ) async {
    final notified = (_prefs.getStringList(PrefKeys.parentNotifiedIds) ?? const <String>[]).toList();
    final fresh = selectParentNotifications(
      childId: childId,
      pending: pending,
      unread: unread,
      notifiedKeys: notified.toSet(),
      now: _clock(),
    );
    if (fresh.requests.isEmpty && fresh.alerts.isEmpty) return 0;
    var shown = 0;

    for (final r in fresh.requests) {
      final target = r.appName == null ? '' : ' cho ${r.appName}';
      await _notifications.show(
        id: LocalNotifications.idFor(requestKey(childId, r.id)),
        title: '$childName xin thêm ${r.minutes} phút$target',
        body: '${r.reason.isEmpty ? '' : 'Lý do: ${r.reason}. '}Chạm để Đồng ý hoặc Từ chối.',
        payload: AppRoutes.childRequestsPath(childId),
      );
      shown++;
    }

    final alerts = fresh.alerts;
    if (alerts.length <= 2) {
      for (final a in alerts) {
        await _notifications.show(
          id: LocalNotifications.idFor(alertKey(childId, a.id)),
          title: a.title,
          body: a.message.isEmpty ? 'Chạm để xem chi tiết.' : a.message,
          payload: AppRoutes.childAlertsPath(childId),
        );
        shown++;
      }
    } else {
      // Nhiều cảnh báo cùng lúc -> gộp 1 thông báo cho đỡ làm phiền
      await _notifications.show(
        id: LocalNotifications.idFor('alerts_summary_$childId'),
        title: '$childName có ${alerts.length} cảnh báo mới',
        body: alerts.take(3).map((a) => '• ${a.title}').join('\n'),
        payload: AppRoutes.childAlertsPath(childId),
      );
      shown++;
    }

    final kept = [
      ...notified,
      ...fresh.requests.map((r) => requestKey(childId, r.id)),
      ...alerts.map((a) => alertKey(childId, a.id)),
    ];
    await _prefs.setStringList(
      PrefKeys.parentNotifiedIds,
      kept.length > _keep ? kept.sublist(kept.length - _keep) : kept,
    );
    return shown;
  }
}

@Riverpod(keepAlive: true)
ParentNotifier parentNotifications(Ref ref) =>
    ParentNotifier(ref.watch(sharedPreferencesProvider), ref.watch(localNotificationsProvider));

/// Chạy suốt khi phụ huynh đăng nhập (app.dart watch): nghe yêu cầu + cảnh báo của mọi hồ sơ trẻ.
@Riverpod(keepAlive: true)
void parentAlertsWatcher(Ref ref) {
  final user = ref.watch(currentParentUserProvider);
  final scheduler = ref.read(backgroundSchedulerProvider);
  if (user == null) {
    unawaited(scheduler.disableParentCheck());
    return;
  }
  unawaited(scheduler.enableParentCheck());
  unawaited(_requestNotificationPermission());

  final notifier = ref.read(parentNotificationsProvider);
  final children = ref.watch(childrenListProvider).value ?? const [];
  for (final child in children) {
    ref.listen(pendingRequestsProvider(child.id), (_, next) {
      final pending = next.value;
      if (pending != null) notifier.notify(childId: child.id, childName: child.name, pending: pending);
    }, fireImmediately: true);
    ref.listen(unreadAlertsProvider(child.id), (_, next) {
      final unread = next.value;
      if (unread != null) notifier.notify(childId: child.id, childName: child.name, unread: unread);
    }, fireImmediately: true);
  }
}

bool _permissionAsked = false;

/// Android 13+: xin quyền hiện thông báo (1 lần mỗi lần mở app).
Future<void> _requestNotificationPermission() async {
  if (_permissionAsked || kIsWeb || !Platform.isAndroid) return;
  _permissionAsked = true;
  try {
    await Permission.notification.request();
  } catch (e) {
    debugPrint('Không xin được quyền thông báo: $e');
  }
}
