import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../guard/data/guard_native_source.dart';
import '../../usage/data/usage_native_source.dart';
import '../data/protection_native_source.dart';

part 'protection_providers.g.dart';

/// Trạng thái các quyền cần cho chế độ bảo vệ trên máy trẻ.
class ProtectionChecklist {
  const ProtectionChecklist({
    required this.usageAccess,
    required this.notifications,
    required this.unrestrictedBattery,
    this.accessibility = false,
    this.overlay = false,
    this.manufacturer = '',
  });

  /// Bắt buộc: đọc thời gian dùng từng app.
  final bool usageAccess;

  /// Khuyên dùng: hiện thông báo "Đang bảo vệ" và nhắc giờ.
  final bool notifications;

  /// Khuyên dùng: không bị hệ thống tắt khi tiết kiệm pin.
  final bool unrestrictedBattery;

  /// Bước 9: dịch vụ Hỗ trợ tiếp cận để khóa app khi hết giờ / bị chặn.
  final bool accessibility;

  /// Bước 9: "Hiển thị trên ứng dụng khác" để màn khóa hiện ngay lập tức.
  final bool overlay;

  /// Hãng máy (Xiaomi, Oppo, Samsung...) để hiện ghi chú riêng.
  final String manufacturer;

  bool get isReady => usageAccess;

  bool get canLockApps => accessibility;

  bool get isComplete => usageAccess && notifications && unrestrictedBattery && accessibility && overlay;
}

/// Kiểm tra lại mỗi khi app quay về từ màn hình Cài đặt.
@riverpod
Future<ProtectionChecklist> protectionChecklist(Ref ref) async {
  final listener = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref.onDispose(listener.dispose);

  final usage = ref.watch(usageNativeSourceProvider);
  final native = ref.watch(protectionNativeSourceProvider);
  final guard = ref.watch(guardNativeSourceProvider);
  final (usageAccess, notifications, battery, accessibility, overlay, manufacturer) = await (
    usage.hasPermission(),
    native.hasNotificationPermission(),
    native.isIgnoringBatteryOptimizations(),
    guard.isAccessibilityEnabled(),
    guard.canDrawOverlays(),
    guard.manufacturer(),
  ).wait;

  return ProtectionChecklist(
    usageAccess: usageAccess,
    notifications: notifications,
    unrestrictedBattery: battery,
    accessibility: accessibility,
    overlay: overlay,
    manufacturer: manufacturer,
  );
}
