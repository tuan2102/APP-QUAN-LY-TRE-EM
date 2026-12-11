import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:quanlytreem_native/quanlytreem_native.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/app_usage.dart';

part 'usage_native_source.g.dart';

/// Phần Dart gọi Kotlin qua MethodChannel "quanlytreem/usage" (UsageStatsManager).
///
/// | method               | tham số Dart -> Kotlin        | kết quả Kotlin -> Dart                         |
/// |----------------------|-------------------------------|------------------------------------------------|
/// | hasUsagePermission   | không                         | `bool`                                         |
/// | openUsageSettings    | không                         | `null`                                         |
/// | getUsageStats        | `{start: int ms, end: int ms}`| `List<Map>`: packageName, appName, category (String), totalTimeMs (int) |
class UsageNativeSource {
  const UsageNativeSource([MethodChannel? channel])
    : _channel = channel ?? const MethodChannel(NativeChannels.usage);

  final MethodChannel _channel;

  /// Chỉ Android có UsageStatsManager.
  bool get isSupported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<bool> hasPermission() async {
    if (!isSupported) return false;
    try {
      return await _channel.invokeMethod<bool>('hasUsagePermission') ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<void> openSettings() async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod<void>('openUsageSettings');
    } on MissingPluginException {
      debugPrint('Kênh native openUsageSettings chưa có (đang chạy test hoặc nền tảng khác)');
    }
  }

  /// Thời gian dùng từng app trong [start, end), đã bỏ màn hình chính (launcher) và app hệ thống.
  Future<List<AppUsage>> query(DateTime start, DateTime end) async {
    if (!isSupported || !end.isAfter(start)) return const [];
    try {
      final raw = await _channel.invokeListMethod<Object?>('getUsageStats', {
        'start': start.millisecondsSinceEpoch,
        'end': end.millisecondsSinceEpoch,
      });
      return [
        for (final item in raw ?? const <Object?>[])
          if (_parse(item) case final AppUsage usage) usage,
      ];
    } on MissingPluginException {
      return const [];
    }
  }

  static AppUsage? _parse(Object? item) {
    if (item is! Map) return null;
    final packageName = item['packageName'];
    final totalMs = item['totalTimeMs'];
    if (packageName is! String || totalMs is! num || totalMs <= 0) return null;
    final appName = item['appName'];
    return AppUsage(
      packageName: packageName,
      appName: appName is String && appName.isNotEmpty ? appName : packageName,
      category: AppCategory.fromKey(item['category'] as String?),
      usage: Duration(milliseconds: totalMs.toInt()),
    );
  }
}

@Riverpod(keepAlive: true)
UsageNativeSource usageNativeSource(Ref ref) => const UsageNativeSource();
