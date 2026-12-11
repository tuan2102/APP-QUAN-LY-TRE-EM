import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:quanlytreem_native/quanlytreem_native.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../apps/domain/managed_app.dart';
import '../../usage/domain/app_usage.dart';

part 'guard_native_source.g.dart';

/// Sự kiện native gửi lên (cố mở app bị chặn, cài/gỡ app).
class GuardEvent {
  const GuardEvent({
    required this.id,
    required this.type,
    required this.packageName,
    required this.appName,
    required this.reason,
    required this.time,
  });

  final int id;

  /// `blocked_app` | `new_app` | `app_removed`
  final String type;
  final String packageName;
  final String appName;

  /// Lý do khóa: blocked | sleep | study | break | daily_limit | app_limit
  final String reason;
  final DateTime time;

  static GuardEvent? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final pkg = raw['packageName'];
    if (id is! num || pkg is! String) return null;
    return GuardEvent(
      id: id.toInt(),
      type: (raw['type'] as String?) ?? '',
      packageName: pkg,
      appName: (raw['appName'] as String?) ?? pkg,
      reason: (raw['reason'] as String?) ?? '',
      time: DateTime.fromMillisecondsSinceEpoch((raw['time'] as num?)?.toInt() ?? 0),
    );
  }
}

/// Việc cần làm khi app hiện lên (do màn khóa hoặc thông báo native yêu cầu).
sealed class PendingAction {
  const PendingAction();
}

final class ExtraTimeAction extends PendingAction {
  const ExtraTimeAction({this.packageName, this.appName});

  final String? packageName;
  final String? appName;
}

final class EyeRestAction extends PendingAction {
  const EyeRestAction();
}

/// Số lần mở một app trong một giờ.
class AppOpenCount {
  const AppOpenCount({required this.packageName, required this.hour, required this.count});

  final String packageName;
  final int hour;
  final int count;
}

/// Kênh native "quanlytreem/guard" + EventChannel "quanlytreem/guard_events".
class GuardNativeSource {
  GuardNativeSource({MethodChannel? channel, EventChannel? events})
    : _channel = channel ?? const MethodChannel(NativeChannels.guard),
      _events = events ?? const EventChannel(NativeChannels.guardEvents);

  final MethodChannel _channel;
  final EventChannel _events;

  bool get isSupported => !kIsWeb && Platform.isAndroid;

  Future<T?> _call<T>(String method, [Map<String, Object?>? args]) async {
    if (!isSupported) return null;
    try {
      return await _channel.invokeMethod<T>(method, args);
    } on MissingPluginException {
      return null;
    } on PlatformException catch (e) {
      debugPrint('Kênh guard lỗi ($method): ${e.message}');
      return null;
    }
  }

  Future<bool> saveSnapshot(String json) async =>
      await _call<bool>('saveSnapshot', {'json': json}) ?? false;

  Future<void> clear() => _call<void>('clearGuard');

  Future<bool> isAccessibilityEnabled() async => await _call<bool>('isAccessibilityEnabled') ?? false;

  Future<void> openAccessibilitySettings() => _call<void>('openAccessibilitySettings');

  Future<bool> canDrawOverlays() async => await _call<bool>('canDrawOverlays') ?? false;

  Future<void> openOverlaySettings() => _call<void>('openOverlaySettings');

  Future<String> manufacturer() async {
    final status = await _call<Map<Object?, Object?>>('getGuardStatus');
    return (status?['manufacturer'] as String?) ?? '';
  }

  Future<List<InstalledApp>> installedApps() async {
    final raw = await _call<List<Object?>>('getInstalledApps') ?? const [];
    return [
      for (final item in raw)
        if (item is Map && item['packageName'] is String)
          InstalledApp(
            packageName: item['packageName'] as String,
            appName: (item['appName'] as String?) ?? item['packageName'] as String,
            category: AppCategory.fromKey(item['category'] as String?),
            installedAt: DateTime.fromMillisecondsSinceEpoch((item['installedAt'] as num?)?.toInt() ?? 0),
            icon: item['icon'] is Uint8List ? item['icon'] as Uint8List : null,
          ),
    ];
  }

  Future<List<AppOpenCount>> appOpens(DateTime start, DateTime end) async {
    final raw = await _call<List<Object?>>('getAppOpens', {
          'start': start.millisecondsSinceEpoch,
          'end': end.millisecondsSinceEpoch,
        }) ??
        const [];
    return [
      for (final item in raw)
        if (item is Map && item['packageName'] is String)
          AppOpenCount(
            packageName: item['packageName'] as String,
            hour: (item['hour'] as num?)?.toInt() ?? 0,
            count: (item['count'] as num?)?.toInt() ?? 0,
          ),
    ];
  }

  Future<List<GuardEvent>> peekEvents() async {
    final raw = await _call<List<Object?>>('peekEvents') ?? const [];
    return raw.map(GuardEvent.fromMap).nonNulls.toList();
  }

  Future<void> ackEvents(int upToId) => _call<void>('ackEvents', {'upToId': upToId});

  Future<PendingAction?> takePendingAction() async {
    final raw = await _call<Map<Object?, Object?>>('takePendingAction');
    return switch (raw?['type']) {
      'extra_time' => ExtraTimeAction(
        packageName: raw?['packageName'] as String?,
        appName: raw?['appName'] as String?,
      ),
      'eye_rest' => const EyeRestAction(),
      _ => null,
    };
  }

  /// Sự kiện tức thời (khi app hoặc tác vụ nền đang chạy).
  Stream<GuardEvent> watchEvents() {
    if (!isSupported) return const Stream.empty();
    return _events
        .receiveBroadcastStream()
        .map(GuardEvent.fromMap)
        .where((e) => e != null)
        .cast<GuardEvent>()
        .handleError((Object e) => debugPrint('EventChannel guard lỗi: $e'));
  }
}

@Riverpod(keepAlive: true)
GuardNativeSource guardNativeSource(Ref ref) => GuardNativeSource();
