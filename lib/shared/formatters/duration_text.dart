/// Đổi thời lượng sang chữ tiếng Việt dễ đọc.
///
/// `Duration(minutes: 85)` -> `"1 giờ 25 phút"`, `Duration(minutes: 60)` -> `"1 giờ"`,
/// dưới 1 phút -> `"Dưới 1 phút"` (hoặc `"0 phút"` khi [zeroAsMinutes] = true).
String durationText(Duration duration, {bool zeroAsMinutes = false}) {
  final totalMinutes = duration.isNegative ? 0 : (duration.inSeconds / 60).round();
  if (totalMinutes == 0) {
    return duration > Duration.zero && !zeroAsMinutes ? 'Dưới 1 phút' : '0 phút';
  }
  final hours = totalMinutes ~/ 60;
  final minutes = totalMinutes % 60;
  if (hours == 0) return '$minutes phút';
  if (minutes == 0) return '$hours giờ';
  return '$hours giờ $minutes phút';
}

/// Dạng ngắn cho chỗ hẹp (biểu đồ, chip): `"1g 25p"`, `"45p"`, dưới 1 phút -> `"<1p"`.
String durationShortText(Duration duration) {
  final totalMinutes = duration.isNegative ? 0 : (duration.inSeconds / 60).round();
  if (totalMinutes == 0 && duration > Duration.zero) return '<1p';
  final hours = totalMinutes ~/ 60;
  final minutes = totalMinutes % 60;
  if (hours == 0) return '${minutes}p';
  if (minutes == 0) return '${hours}g';
  return '${hours}g ${minutes}p';
}
