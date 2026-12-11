import 'package:flutter_test/flutter_test.dart';
import 'package:quanlytreem/features/usage/domain/app_usage.dart';
import 'package:quanlytreem/features/usage/domain/usage_stats.dart';

import '../../helpers/usage_stats_fakes.dart';

void main() {
  // Thứ Năm 10/12/2026
  final today = DateTime(2026, 12, 10, 15, 30);

  group('StatsWindow', () {
    test('Ngày: kỳ này là 1 ngày, kỳ trước là hôm qua, biểu đồ 7 ngày', () {
      final w = StatsWindow(StatsPeriod.day, today, today: today);
      expect(w.current.firstKey, '2026-12-10');
      expect(w.current.lastKey, '2026-12-10');
      expect(w.previous.firstKey, '2026-12-09');
      expect(w.chart.firstKey, '2026-12-04');
      expect(w.chart.length, 7);
      expect(w.isOngoing, isTrue);
      expect(w.hasNext, isFalse);
    });

    test('Tuần bắt đầu từ thứ Hai; lùi một tuần thì xem được tuần sau', () {
      final w = StatsWindow(StatsPeriod.week, today, today: today);
      expect(w.current.firstKey, '2026-12-07');
      expect(w.current.lastKey, '2026-12-13');
      expect(w.previous.firstKey, '2026-11-30');
      expect(w.hasNext, isFalse);

      final last = w.shift(-1);
      expect(last.current.firstKey, '2026-11-30');
      expect(last.isOngoing, isFalse);
      expect(last.hasNext, isTrue);
    });

    test('Tháng theo lịch, qua năm đúng', () {
      final w = StatsWindow(StatsPeriod.month, DateTime(2027, 1, 20), today: DateTime(2027, 1, 20));
      expect(w.current.firstKey, '2027-01-01');
      expect(w.current.lastKey, '2027-01-31');
      expect(w.previous.firstKey, '2026-12-01');
      expect(w.previous.lastKey, '2026-12-31');
      expect(w.queryRange.firstKey, '2026-12-01');
      expect(w.queryRange.lastKey, '2027-01-31');
    });

    test('So sánh theo giá trị (dùng làm khóa provider)', () {
      expect(
        StatsWindow(StatsPeriod.week, DateTime(2026, 12, 8), today: today),
        StatsWindow(StatsPeriod.week, DateTime(2026, 12, 8, 9), today: today),
      );
    });
  });

  group('UsageSummary', () {
    test('Cộng nhiều máy theo ngày, gộp app, so với kỳ trước', () {
      final w = StatsWindow(StatsPeriod.day, today, today: today);
      final s = UsageSummary.from(w, [
        usageRecord(DateTime(2026, 12, 10), {'com.google.android.youtube': 40, 'com.duolingo': 20}),
        usageRecord(DateTime(2026, 12, 10), {'com.google.android.youtube': 15}, deviceId: 'tablet'),
        usageRecord(DateTime(2026, 12, 9), {'com.roblox.client': 50}),
      ]);

      expect(s.totalMinutes, 75);
      expect(s.previousMinutes, 50);
      expect(s.changePercent, closeTo(50, 0.001));
      expect(s.apps.first.appName, 'YouTube');
      expect(s.apps.first.minutes, 55);
      expect(s.categories[AppCategory.entertainment], 55);
      expect(s.categories[AppCategory.game], isNull, reason: 'Roblox thuộc hôm qua, không tính vào kỳ này');
      expect(s.dailyMinutes.length, 7);
      expect(s.dailyMinutes.last.minutes, 75);
      expect(s.dailyMinutes[5].minutes, 50);
    });

    test('Tuần đang diễn ra so với cùng số ngày của tuần trước', () {
      final w = StatsWindow(StatsPeriod.week, today, today: today);
      final s = UsageSummary.from(w, [
        // Tuần này: T2 và T5 (hôm nay)
        usageRecord(DateTime(2026, 12, 7), {'com.zing.zalo': 30}),
        usageRecord(DateTime(2026, 12, 10), {'com.zing.zalo': 30}),
        // Tuần trước: chỉ T2..T5 được đem so sánh, T6 thì không
        usageRecord(DateTime(2026, 11, 30), {'com.zing.zalo': 20}),
        usageRecord(DateTime(2026, 12, 2), {'com.zing.zalo': 20}),
        usageRecord(DateTime(2026, 12, 4), {'com.zing.zalo': 100}),
      ]);

      expect(s.comparedDays, 4);
      expect(s.totalMinutes, 60);
      expect(s.previousMinutes, 40);
      expect(s.changePercent, closeTo(50, 0.001));
      expect(s.activeDays, 2);
      expect(s.averagePerDay, 15, reason: '60 phút / 4 ngày đã qua');
    });

    test('Kỳ trước không có dữ liệu thì không hiện % thay đổi', () {
      final w = StatsWindow(StatsPeriod.month, today, today: today);
      final s = UsageSummary.from(w, [usageRecord(DateTime(2026, 12, 1), {'com.duolingo': 10})]);
      expect(s.changePercent, isNull);
      expect(s.isEmpty, isFalse);
      expect(UsageSummary.from(w, const []).isEmpty, isTrue);
    });
  });
}
