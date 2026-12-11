import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../devices/data/device_link_repository.dart';
import '../../protection/data/child_protection_service.dart';
import '../data/usage_native_source.dart';
import '../data/usage_repository.dart';
import '../domain/app_usage.dart';

part 'usage_providers.g.dart';

/// Máy đã cấp quyền "Truy cập dữ liệu sử dụng" chưa. Tự kiểm tra lại mỗi khi app quay về
/// từ nền (ví dụ trẻ vừa bật quyền trong Cài đặt rồi bấm Quay lại).
@riverpod
Future<bool> usagePermission(Ref ref) {
  final listener = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref.onDispose(listener.dispose);
  return ref.watch(usageNativeSourceProvider).hasPermission();
}

/// Thời gian dùng máy hôm nay (đọc từ drift, tự cập nhật).
@riverpod
Stream<DailyUsage?> todayUsage(Ref ref) =>
    ref.watch(usageRepositoryProvider).watchDay(UsageDay.keyOf(DateTime.now()));

/// Chu kỳ thu thập khi app đang mở (nhanh hơn tác vụ nền để trẻ thấy số liệu mới).
const usageCollectInterval = Duration(minutes: 1);

/// Chu kỳ đồng bộ Firestore khi app đang mở (khớp tác vụ nền).
const usageSyncInterval = Duration(minutes: 15);

/// Phiên thu thập thời gian sử dụng trên máy trẻ, chạy khi trang chính Trẻ em đang mở
/// và máy đã liên kết + đã cấp quyền:
/// - Bật dịch vụ bảo vệ (Foreground Service) và tác vụ nền 15 phút/lần.
/// - Thu thập mỗi phút, đồng bộ Firestore khi mở app, mỗi 15 phút và khi quay lại app.
@riverpod
void childUsageSession(Ref ref) {
  final link = ref.watch(linkedChildProvider.select((value) => value.value));
  final granted = ref.watch(usagePermissionProvider.select((value) => value.value ?? false));
  if (link == null || !granted) return;

  final usage = ref.watch(usageRepositoryProvider);
  final protection = ref.watch(childProtectionServiceProvider);
  var disposed = false;
  var dayKey = UsageDay.keyOf(DateTime.now());

  Future<void> refresh({required bool sync}) async {
    try {
      await usage.collectRecent();
      if (disposed) return;
      final today = UsageDay.keyOf(DateTime.now());
      if (today != dayKey) {
        // Qua 0 giờ: chuyển sang theo dõi ngày mới
        dayKey = today;
        ref.invalidate(todayUsageProvider);
      }
      if (sync) await usage.syncPending(link);
    } catch (e) {
      debugPrint('Chưa thu thập được thời gian sử dụng: $e');
    }
  }

  unawaited(
    protection.activate().catchError((Object e) => debugPrint('Chưa bật được chạy nền: $e')),
  );
  unawaited(refresh(sync: true));

  final collectTimer = Timer.periodic(usageCollectInterval, (_) => unawaited(refresh(sync: false)));
  final syncTimer = Timer.periodic(usageSyncInterval, (_) => unawaited(refresh(sync: true)));
  final lifecycle = AppLifecycleListener(onResume: () => unawaited(refresh(sync: true)));

  ref.onDispose(() {
    disposed = true;
    collectTimer.cancel();
    syncTimer.cancel();
    lifecycle.dispose();
  });
}
