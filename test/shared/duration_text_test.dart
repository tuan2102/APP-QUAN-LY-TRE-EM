import 'package:flutter_test/flutter_test.dart';
import 'package:quanlytreem/shared/formatters/duration_text.dart';

void main() {
  test('durationText đọc thời lượng bằng tiếng Việt', () {
    expect(durationText(Duration.zero), '0 phút');
    expect(durationText(const Duration(seconds: 20)), 'Dưới 1 phút');
    expect(durationText(const Duration(seconds: 20), zeroAsMinutes: true), '0 phút');
    expect(durationText(const Duration(minutes: 45)), '45 phút');
    expect(durationText(const Duration(minutes: 60)), '1 giờ');
    expect(durationText(const Duration(minutes: 85)), '1 giờ 25 phút');
    expect(durationText(const Duration(minutes: -5)), '0 phút');
  });

  test('durationShortText dạng ngắn', () {
    expect(durationShortText(const Duration(minutes: 45)), '45p');
    expect(durationShortText(const Duration(minutes: 120)), '2g');
    expect(durationShortText(const Duration(minutes: 85)), '1g 25p');
    expect(durationShortText(const Duration(seconds: 20)), '<1p');
    expect(durationShortText(Duration.zero), '0p');
  });
}
