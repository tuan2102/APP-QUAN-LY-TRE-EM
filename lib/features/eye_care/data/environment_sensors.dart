import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:quanlytreem_native/quanlytreem_native.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/eye_guard_logic.dart';

part 'environment_sensors.g.dart';

/// Ánh sáng phòng và độ nghiêng của máy ở một thời điểm.
class EnvironmentReading {
  const EnvironmentReading({this.lux, this.tilt});

  /// Lux từ cảm biến ánh sáng; null nếu máy không có.
  final double? lux;

  /// Trọng lực theo trục của máy; null nếu không có cảm biến.
  final DeviceTilt? tilt;
}

/// Đọc nhanh cảm biến ánh sáng + trọng lực qua kênh `quanlytreem/sensors` (Kotlin: EnvironmentSensors.kt).
/// Không cần quyền, không chạy nền: chỉ đọc lúc app đang đo bảo vệ mắt rồi tắt ngay.
class EnvironmentSensors {
  EnvironmentSensors({MethodChannel? channel}) : _channel = channel ?? const MethodChannel(NativeChannels.sensors);

  final MethodChannel _channel;

  Future<EnvironmentReading> read({Duration timeout = const Duration(milliseconds: 600)}) async {
    if (kIsWeb || !Platform.isAndroid) return const EnvironmentReading();
    try {
      final raw = await _channel
          .invokeMapMethod<String, Object?>('readEnvironment', {'timeoutMs': timeout.inMilliseconds})
          .timeout(timeout + const Duration(seconds: 1));
      return parse(raw);
    } catch (e) {
      debugPrint('Không đọc được cảm biến: $e');
      return const EnvironmentReading();
    }
  }

  @visibleForTesting
  static EnvironmentReading parse(Map<String, Object?>? raw) {
    if (raw == null) return const EnvironmentReading();
    double? number(String key) => (raw[key] as num?)?.toDouble();
    final x = number('gravityX');
    final y = number('gravityY');
    final z = number('gravityZ');
    return EnvironmentReading(
      lux: number('lux'),
      tilt: x == null || y == null || z == null ? null : DeviceTilt(x, y, z),
    );
  }
}

@Riverpod(keepAlive: true)
EnvironmentSensors environmentSensors(Ref ref) => EnvironmentSensors();
