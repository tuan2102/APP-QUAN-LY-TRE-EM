import 'dart:math';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'pairing_code.freezed.dart';

/// Mã liên kết máy trẻ với hồ sơ: 8 ký tự, hiệu lực 10 phút, dùng 1 lần.
abstract final class PairingCode {
  static const length = 8;
  static const validMinutes = 10;
  static const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  static const _qrPrefix = 'quanlytreem://pair?code=';
  static final _validPattern = RegExp(r'^[A-HJ-NP-Z2-9]{8}$');

  static String generate([Random? random]) {
    final rng = random ?? Random.secure();
    final buffer = StringBuffer();
    for (var i = 0; i < length; i++) {
      buffer.write(alphabet[rng.nextInt(alphabet.length)]);
    }
    return buffer.toString();
  }

  static String toQrContent(String code) => '$_qrPrefix$code';

  static String? parse(String input) {
    final trimmed = input.trim();
    final raw = trimmed.toLowerCase().startsWith(_qrPrefix)
        ? trimmed.substring(_qrPrefix.length)
        : trimmed;
    final normalized = raw.toUpperCase().replaceAll(RegExp(r'[\s-]+'), '');
    return _validPattern.hasMatch(normalized) ? normalized : null;
  }

  /// `"ABCD2345"` -> `"ABCD-2345"` để dễ đọc.
  static String format(String code) {
    if (code.length != length) return code;
    return '${code.substring(0, 4)}-${code.substring(4)}';
  }
}

/// Thông tin đọc được từ mã liên kết (máy trẻ hiển thị để xác nhận).
class PairingInfo {
  const PairingInfo({
    required this.code,
    required this.childId,
    required this.childName,
    required this.isUsed,
  });

  final String code;
  final String childId;
  final String childName;
  final bool isUsed;
}

sealed class PairingCodeStatus {
  const PairingCodeStatus();
}

final class PairingWaiting extends PairingCodeStatus {
  const PairingWaiting();
}

final class PairingUsed extends PairingCodeStatus {
  const PairingUsed(this.deviceId);
  final String deviceId;
}

final class PairingGone extends PairingCodeStatus {
  const PairingGone();
}

/// Liên kết đã lưu trên MÁY TRẺ.
@freezed
sealed class LinkedChild with _$LinkedChild {
  const factory LinkedChild({
    required String childId,
    required String childName,
    required String deviceId,
  }) = _LinkedChild;
}

/// Máy của trẻ đã liên kết: `children/{childId}/devices/{deviceId}`.
@freezed
sealed class ChildDevice with _$ChildDevice {
  const factory ChildDevice({
    required String id,
    required String name,
    required String manufacturer,
    required String model,
    required String androidVersion,
    required int sdkInt,
    int? batteryPercent,
    DateTime? lastOnlineAt,
    DateTime? linkedAt,
  }) = _ChildDevice;
}

String lastSeenText(DateTime? lastOnlineAt, [DateTime? now]) {
  if (lastOnlineAt == null) return 'Chưa có dữ liệu';
  final refNow = now ?? DateTime.now();
  var diff = refNow.difference(lastOnlineAt);
  if (diff.isNegative) diff = Duration.zero;
  if (diff.inMinutes < 2) return 'Vừa hoạt động';
  if (diff.inHours < 1) return 'Hoạt động ${diff.inMinutes} phút trước';
  if (diff.inDays < 1) return 'Hoạt động ${diff.inHours} giờ trước';
  return 'Hoạt động ${diff.inDays} ngày trước';
}
