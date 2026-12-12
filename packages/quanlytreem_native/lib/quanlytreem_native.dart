/// Tên các MethodChannel do plugin native (Kotlin) đăng ký.
///
/// Kotlin: `packages/quanlytreem_native/android/src/main/kotlin/com/example/quanlytreem/nativebridge/`
abstract final class NativeChannels {
  /// Thời gian sử dụng ứng dụng.
  /// - `hasUsagePermission()` -> `bool`
  /// - `openUsageSettings()` -> `null`
  /// - `getUsageStats({start: int ms, end: int ms})` ->
  ///   `List<Map{packageName: String, appName: String, category: String, totalTimeMs: int}>`
  static const usage = 'quanlytreem/usage';

  /// Quyền hệ thống và dịch vụ bảo vệ chạy nền (Foreground Service).
  /// - `hasNotificationPermission()` -> `bool`
  /// - `openNotificationSettings()` -> `null`
  /// - `isIgnoringBatteryOptimizations()` -> `bool`
  /// - `openBatteryOptimizationSettings()` -> `null`
  /// - `startProtectionService({summary: String?})` -> `null`
  /// - `stopProtectionService()` -> `null`
  /// - `isProtectionActive()` -> `bool`
  /// - `androidSdkInt()` -> `int`
  static const protection = 'quanlytreem/protection';

  /// Khóa ứng dụng, danh sách app, sự kiện (Bước 7, 9, 10, 11).
  /// - `saveSnapshot({json: String})` -> `bool` (bộ luật gọn cho AccessibilityService)
  /// - `clearGuard()` -> `null`
  /// - `isAccessibilityEnabled()` -> `bool`, `openAccessibilitySettings()` -> `null`
  /// - `canDrawOverlays()` -> `bool`, `openOverlaySettings()` -> `null`
  /// - `getInstalledApps()` ->
  ///   `List<Map{packageName: String, appName: String, category: String, installedAt: int ms, icon: Uint8List?}>`
  /// - `getAppOpens({start: int ms, end: int ms})` -> `List<Map{packageName: String, hour: int, count: int}>`
  /// - `peekEvents()` -> `List<Map{id: int, type: String, packageName: String, appName: String, reason: String, time: int ms}>`
  /// - `ackEvents({upToId: int})` -> `null`
  /// - `takePendingAction()` -> `Map{type: 'extra_time' | 'eye_rest', packageName: String?, appName: String?}?`
  /// - `getGuardStatus()` -> `Map{breakUntil: int ms, manufacturer: String}`
  static const guard = 'quanlytreem/guard';

  /// EventChannel: mỗi sự kiện (cố mở app bị chặn `blocked_app`, cài app mới `new_app`,
  /// gỡ app `app_removed`) là một Map cùng dạng với `peekEvents`.
  static const guardEvents = 'quanlytreem/guard_events';

  /// Cảm biến cho Bảo vệ mắt (Nhóm 1), không cần quyền, đọc xong tắt ngay.
  /// - `readEnvironment({timeoutMs: int})` ->
  ///   `Map{lux: double?, gravityX: double?, gravityY: double?, gravityZ: double?}`
  ///   (lux = ánh sáng môi trường; gravity = trọng lực m/s² theo trục của máy:
  ///   x sang phải, y lên trên màn hình, z hướng ra khỏi màn hình)
  static const sensors = 'quanlytreem/sensors';
}
