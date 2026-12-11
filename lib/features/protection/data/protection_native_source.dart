import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:quanlytreem_native/quanlytreem_native.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'protection_native_source.g.dart';

/// Phần Dart gọi Kotlin qua MethodChannel "quanlytreem/protection".
///
/// | method                          | tham số Dart -> Kotlin | kết quả Kotlin -> Dart |
/// |---------------------------------|------------------------|------------------------|
/// | hasNotificationPermission       | không                  | `bool`                 |
/// | openNotificationSettings        | không                  | `null`                 |
/// | isIgnoringBatteryOptimizations  | không                  | `bool`                 |
/// | openBatteryOptimizationSettings | không                  | `null`                 |
/// | startProtectionService          | `{summary: String?}`   | `null`                 |
/// | stopProtectionService           | không                  | `null`                 |
/// | isProtectionActive              | không                  | `bool`                 |
class ProtectionNativeSource {
  const ProtectionNativeSource([MethodChannel? channel])
    : _channel = channel ?? const MethodChannel(NativeChannels.protection);

  final MethodChannel _channel;

  bool get isSupported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<bool> hasNotificationPermission() => _getBool('hasNotificationPermission');

  Future<bool> isIgnoringBatteryOptimizations() => _getBool('isIgnoringBatteryOptimizations');

  Future<bool> isProtectionActive() => _getBool('isProtectionActive');

  Future<void> openNotificationSettings() => _call('openNotificationSettings');

  Future<void> openBatteryOptimizationSettings() => _call('openBatteryOptimizationSettings');

  /// Bật Foreground Service với thông báo thường trực "Đang bảo vệ con bạn".
  Future<void> startService({String? summary}) =>
      _call('startProtectionService', {'summary': summary});

  Future<void> stopService() => _call('stopProtectionService');

  Future<bool> _getBool(String method) async {
    if (!isSupported) return false;
    try {
      return await _channel.invokeMethod<bool>(method) ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<void> _call(String method, [Map<String, Object?>? arguments]) async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod<void>(method, arguments);
    } on MissingPluginException {
      debugPrint('Kênh native $method chưa có (đang chạy test hoặc nền tảng khác)');
    }
  }
}

@Riverpod(keepAlive: true)
ProtectionNativeSource protectionNativeSource(Ref ref) => const ProtectionNativeSource();
