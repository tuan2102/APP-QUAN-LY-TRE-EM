import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../devices/data/device_link_repository.dart';
import '../../guard/data/child_guard_service.dart';
import '../../usage/data/usage_repository.dart';
import 'background_scheduler.dart';
import 'protection_native_source.dart';

part 'child_protection_service.g.dart';

/// Bật / tắt toàn bộ phần bảo vệ chạy nền trên máy trẻ:
/// - Foreground Service (thông báo thường trực "Đang bảo vệ con bạn") – Kotlin.
/// - Tác vụ nền workmanager 15 phút/lần: thu thập + đồng bộ thời gian sử dụng – Dart.
class ChildProtectionService {
  ChildProtectionService({
    required this._native,
    required this._scheduler,
    required UsageRepository Function() usageRepository,
    required DeviceLinkRepository Function() deviceLinkRepository,
    ChildGuardService Function()? guardService,
  }) : _usageOf = usageRepository,
       _deviceLinkOf = deviceLinkRepository,
       _guardOf = guardService;

  final ProtectionNativeSource _native;
  final BackgroundScheduler _scheduler;
  // Chỉ lấy CSDL / liên kết khi thật sự cần (lúc gỡ liên kết), để bật/tắt luôn chạy được
  final UsageRepository Function() _usageOf;
  final DeviceLinkRepository Function() _deviceLinkOf;
  final ChildGuardService Function()? _guardOf;

  Future<void> activate() async {
    await _native.startService();
    await _scheduler.enableUsageSync();
  }

  Future<void> deactivate() async {
    await _native.stopService();
    await _scheduler.disableUsageSync();
  }

  /// Bố mẹ đã gỡ liên kết máy này: quên liên kết, tắt chạy nền, xóa dữ liệu sử dụng và luật khóa app.
  Future<void> handleUnlinked() async {
    await _deviceLinkOf().clearLocalLink();
    try {
      await deactivate();
      await _usageOf().clearLocalData();
      await _guardOf?.call().clear();
    } catch (e) {
      debugPrint('Dọn dẹp sau khi gỡ liên kết chưa xong: $e');
    }
  }
}

@Riverpod(keepAlive: true)
ChildProtectionService childProtectionService(Ref ref) => ChildProtectionService(
  native: ref.watch(protectionNativeSourceProvider),
  scheduler: ref.watch(backgroundSchedulerProvider),
  usageRepository: () => ref.read(usageRepositoryProvider),
  deviceLinkRepository: () => ref.read(deviceLinkRepositoryProvider),
  guardService: () => ref.read(childGuardServiceProvider),
);
