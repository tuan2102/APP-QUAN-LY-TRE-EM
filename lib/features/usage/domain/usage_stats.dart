import 'app_usage.dart';

/// Một tài liệu `children/{childId}/usage/{yyyy-MM-dd}_{deviceId}` đọc từ Firestore.
class UsageRecord {
  const UsageRecord({
    required this.date,
    required this.deviceId,
    required this.totalMinutes,
    required this.apps,
    this.opens = const [],
    this.eyeTooClose = 0,
    this.eyeSleepy = 0,
  });

  /// `yyyy-MM-dd`
  final String date;
  final String deviceId;
  final int totalMinutes;
  final List<AppMinutes> apps;

  /// Bước 10: số lần mở app theo giờ.
  final List<HourlyOpen> opens;

  /// Bước 12: số lần nhắc ngồi xa / mắt mỏi.
  final int eyeTooClose;
  final int eyeSleepy;
}

/// Số lần mở một app trong một giờ của một ngày.
class HourlyOpen {
  const HourlyOpen({required this.packageName, required this.hour, required this.count});

  final String packageName;
  final int hour;
  final int count;
}

/// Số phút dùng một ứng dụng.
class AppMinutes {
  const AppMinutes({
    required this.packageName,
    required this.appName,
    required this.category,
    required this.minutes,
  });

  final String packageName;
  final String appName;
  final AppCategory category;
  final int minutes;

  AppMinutes withMinutes(int value) =>
      AppMinutes(packageName: packageName, appName: appName, category: category, minutes: value);

  AppMinutes withCategory(AppCategory value) =>
      AppMinutes(packageName: packageName, appName: appName, category: value, minutes: minutes);
}

enum StatsPeriod {
  day('Ngày'),
  week('Tuần'),
  month('Tháng');

  const StatsPeriod(this.label);

  final String label;
}

/// Khoảng ngày [start, end) theo giờ máy, luôn bắt đầu lúc 0 giờ.
class DayRange {
  DayRange(DateTime start, DateTime end) : start = UsageDay.startOf(start), end = UsageDay.startOf(end);

  final DateTime start;

  /// Không bao gồm.
  final DateTime end;

  /// Danh sách các ngày trong khoảng (dùng DateTime(...) để đúng cả khi đổi giờ mùa hè).
  List<DateTime> get days => [
    for (var d = start; d.isBefore(end); d = DateTime(d.year, d.month, d.day + 1)) d,
  ];

  int get length => days.length;

  bool contains(DateTime day) {
    final d = UsageDay.startOf(day);
    return !d.isBefore(start) && d.isBefore(end);
  }

  String get firstKey => UsageDay.keyOf(start);

  String get lastKey => UsageDay.keyOf(DateTime(end.year, end.month, end.day - 1));

  @override
  bool operator ==(Object other) => other is DayRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);
}

/// Các khoảng ngày của một kỳ thống kê (Ngày/Tuần/Tháng) quanh ngày [anchor].
class StatsWindow {
  factory StatsWindow(StatsPeriod period, DateTime anchor, {DateTime? today}) {
    final day = UsageDay.startOf(anchor);
    final now = UsageDay.startOf(today ?? DateTime.now());

    switch (period) {
      case StatsPeriod.day:
        return StatsWindow._(
          period: period,
          anchor: day,
          current: DayRange(day, _addDays(day, 1)),
          previous: DayRange(_addDays(day, -1), day),
          // Ngày: biểu đồ cột hiện 7 ngày gần nhất tính đến ngày đang xem
          chart: DayRange(_addDays(day, -6), _addDays(day, 1)),
          today: now,
        );
      case StatsPeriod.week:
        final monday = _addDays(day, -(day.weekday - DateTime.monday));
        return StatsWindow._(
          period: period,
          anchor: day,
          current: DayRange(monday, _addDays(monday, 7)),
          previous: DayRange(_addDays(monday, -7), monday),
          chart: DayRange(monday, _addDays(monday, 7)),
          today: now,
        );
      case StatsPeriod.month:
        final first = DateTime(day.year, day.month);
        final next = DateTime(day.year, day.month + 1);
        return StatsWindow._(
          period: period,
          anchor: day,
          current: DayRange(first, next),
          previous: DayRange(DateTime(day.year, day.month - 1), first),
          chart: DayRange(first, next),
          today: now,
        );
    }
  }

  StatsWindow._({
    required this.period,
    required this.anchor,
    required this.current,
    required this.previous,
    required this.chart,
    required this.today,
  });

  final StatsPeriod period;
  final DateTime anchor;
  final DayRange current;
  final DayRange previous;
  final DayRange chart;
  final DateTime today;

  static DateTime _addDays(DateTime d, int days) => DateTime(d.year, d.month, d.day + days);

  /// Kỳ đang xem có chứa hôm nay không (chưa kết thúc).
  bool get isOngoing => current.contains(today);

  /// Kỳ sau đã bắt đầu chưa (không cho xem tương lai).
  bool get hasNext => !current.end.isAfter(today);

  StatsWindow shift(int direction) {
    final next = switch (period) {
      StatsPeriod.day => _addDays(anchor, direction),
      StatsPeriod.week => _addDays(anchor, 7 * direction),
      StatsPeriod.month => DateTime(anchor.year, anchor.month + direction),
    };
    return StatsWindow(period, next, today: today);
  }

  /// Khoảng cần đọc từ Firestore (kỳ trước + kỳ này + các ngày trên biểu đồ).
  DayRange get queryRange {
    final starts = [current.start, previous.start, chart.start]..sort();
    final ends = [current.end, previous.end, chart.end]..sort();
    return DayRange(starts.first, ends.last);
  }

  // So sánh theo giá trị: Riverpod dùng làm khóa provider, tránh đăng ký lại Firestore mỗi lần vẽ
  @override
  bool operator ==(Object other) =>
      other is StatsWindow && other.period == period && other.anchor == anchor && other.today == today;

  @override
  int get hashCode => Object.hash(period, anchor, today);
}

/// Số liệu tổng hợp cho màn hình thống kê.
class UsageSummary {
  UsageSummary._({
    required this.window,
    required this.totalMinutes,
    required this.previousMinutes,
    required this.comparedDays,
    required this.dailyMinutes,
    required this.apps,
    required this.categories,
    required this.activeDays,
    required this.eyeTooClose,
    required this.eyeSleepy,
    required this.opensByHour,
  });

  /// Gộp các tài liệu (nhiều máy của cùng một trẻ được cộng lại theo ngày).
  /// [categoryOverrides]: nhóm bố mẹ sửa tay trong màn Quản lý ứng dụng (Bước 10).
  factory UsageSummary.from(
    StatsWindow window,
    List<UsageRecord> records, {
    Map<String, AppCategory> categoryOverrides = const {},
  }) {
    final byDate = <String, int>{};
    for (final r in records) {
      byDate[r.date] = (byDate[r.date] ?? 0) + r.totalMinutes;
    }

    int sumOver(Iterable<DateTime> days) =>
        days.fold(0, (total, d) => total + (byDate[UsageDay.keyOf(d)] ?? 0));

    final currentDays = window.current.days;
    // Kỳ đang diễn ra: so với cùng số ngày đầu của kỳ trước cho công bằng
    // (Ngày thì so với cả ngày hôm trước vì chỉ có tổng theo ngày).
    final elapsed = window.isOngoing && window.period != StatsPeriod.day
        ? currentDays.where((d) => !d.isAfter(window.today)).length
        : window.previous.length;
    final previousDays = window.previous.days.take(elapsed);

    final appTotals = <String, AppMinutes>{};
    var eyeTooClose = 0;
    var eyeSleepy = 0;
    final appNames = <String, String>{};
    final opens = <int, Map<String, int>>{};
    for (final r in records.where((r) => window.current.contains(UsageDay.parse(r.date)))) {
      eyeTooClose += r.eyeTooClose;
      eyeSleepy += r.eyeSleepy;
      for (final raw in r.apps) {
        final override = categoryOverrides[raw.packageName];
        final a = override == null ? raw : raw.withCategory(override);
        appNames[a.packageName] = a.appName;
        final existing = appTotals[a.packageName];
        appTotals[a.packageName] = existing == null ? a : existing.withMinutes(existing.minutes + a.minutes);
      }
      for (final o in r.opens) {
        final hour = opens.putIfAbsent(o.hour, () => {});
        hour[o.packageName] = (hour[o.packageName] ?? 0) + o.count;
      }
    }
    final apps = appTotals.values.toList()..sort((a, b) => b.minutes.compareTo(a.minutes));

    final categories = <AppCategory, int>{};
    for (final a in apps) {
      categories[a.category] = (categories[a.category] ?? 0) + a.minutes;
    }

    return UsageSummary._(
      window: window,
      totalMinutes: sumOver(currentDays),
      previousMinutes: sumOver(previousDays),
      comparedDays: elapsed,
      dailyMinutes: [for (final d in window.chart.days) (day: d, minutes: byDate[UsageDay.keyOf(d)] ?? 0)],
      apps: apps,
      categories: categories,
      activeDays: currentDays.where((d) => (byDate[UsageDay.keyOf(d)] ?? 0) > 0).length,
      eyeTooClose: eyeTooClose,
      eyeSleepy: eyeSleepy,
      opensByHour: {
        for (final entry in opens.entries)
          entry.key: (entry.value.entries
                  .map((e) => (packageName: e.key, appName: appNames[e.key] ?? e.key, count: e.value))
                  .toList()
                ..sort((a, b) => b.count.compareTo(a.count))),
      },
    );
  }

  final StatsWindow window;
  final int totalMinutes;
  final int previousMinutes;

  /// Số ngày của kỳ trước được đem ra so sánh.
  final int comparedDays;

  /// Số phút từng ngày trên biểu đồ cột.
  final List<({DateTime day, int minutes})> dailyMinutes;

  /// Ứng dụng trong kỳ, nhiều nhất trước.
  final List<AppMinutes> apps;

  final Map<AppCategory, int> categories;

  /// Số ngày có dùng máy trong kỳ.
  final int activeDays;

  /// Bước 12: số lần nhắc ngồi xa / mắt mỏi trong kỳ.
  final int eyeTooClose;
  final int eyeSleepy;

  /// Bước 10: lịch sử mở app theo giờ (0-23) trong kỳ, nhiều lần nhất trước.
  final Map<int, List<({String packageName, String appName, int count})>> opensByHour;

  bool get isEmpty => totalMinutes == 0 && apps.isEmpty;

  /// % thay đổi so với kỳ trước; null khi kỳ trước không có dữ liệu.
  double? get changePercent =>
      previousMinutes == 0 ? null : (totalMinutes - previousMinutes) * 100 / previousMinutes;

  /// Trung bình mỗi ngày (chỉ tính các ngày đã qua của kỳ).
  int get averagePerDay {
    final days = window.isOngoing ? window.current.days.where((d) => !d.isAfter(window.today)).length : window.current.length;
    return days == 0 ? 0 : (totalMinutes / days).round();
  }
}
