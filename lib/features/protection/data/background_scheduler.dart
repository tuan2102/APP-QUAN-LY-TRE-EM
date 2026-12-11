import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:workmanager/workmanager.dart';

import '../../../background_dispatcher.dart';

part 'background_scheduler.g.dart';

/// Hẹn tác vụ nền định kỳ bằng workmanager (Android WorkManager).
/// Tác vụ chạy trong `backgroundDispatcher` (lib/background_dispatcher.dart), kể cả khi app đã đóng.
class BackgroundScheduler {
  BackgroundScheduler([Workmanager? workmanager]) : _workmanagerOverride = workmanager;

  final Workmanager? _workmanagerOverride;
  Workmanager get _workmanager => _workmanagerOverride ?? Workmanager();
  bool _initialized = false;

  /// Android cho phép tác vụ định kỳ ngắn nhất 15 phút.
  static const syncInterval = Duration(minutes: 15);

  bool get isSupported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Bật đồng bộ nền 15 phút/lần. Gọi nhiều lần không sao (giữ lịch cũ).
  Future<void> enableUsageSync() => _guard('bật', () async {
    await _ensureInitialized();
    await _workmanager.registerPeriodicTask(
      BackgroundTasks.usageSyncUniqueName,
      BackgroundTasks.usageSync,
      frequency: syncInterval,
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      backoffPolicy: BackoffPolicy.exponential,
      backoffPolicyDelay: const Duration(minutes: 1),
    );
  });

  Future<void> disableUsageSync() => _guard('tắt', () async {
    await _workmanager.cancelByUniqueName(BackgroundTasks.usageSyncUniqueName);
  });

  /// Máy phụ huynh: 15 phút/lần kiểm tra yêu cầu xin thêm giờ / cảnh báo mới khi app đã đóng.
  Future<void> enableParentCheck() => _guard('bật', () async {
    await _ensureInitialized();
    await _workmanager.registerPeriodicTask(
      BackgroundTasks.parentCheckUniqueName,
      BackgroundTasks.parentCheck,
      frequency: syncInterval,
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      constraints: Constraints(networkType: NetworkType.connected),
    );
  });

  Future<void> disableParentCheck() => _guard('tắt', () async {
    await _workmanager.cancelByUniqueName(BackgroundTasks.parentCheckUniqueName);
  });

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    await _workmanager.initialize(backgroundDispatcher);
    _initialized = true;
  }

  Future<void> _guard(String action, Future<void> Function() body) async {
    if (!isSupported) return;
    try {
      await body();
    } on MissingPluginException {
      debugPrint('workmanager chưa có (đang chạy test hoặc nền tảng khác)');
    } on PlatformException catch (e) {
      debugPrint('Không $action được tác vụ nền: ${e.message}');
    } catch (e) {
      // Lịch chạy nền lỗi không được làm hỏng thao tác của người dùng (đổi chế độ, gỡ liên kết...)
      debugPrint('Không $action được tác vụ nền: $e');
    }
  }
}

@Riverpod(keepAlive: true)
BackgroundScheduler backgroundScheduler(Ref ref) => BackgroundScheduler();
