import 'package:freezed_annotation/freezed_annotation.dart';

part 'child_rules.freezed.dart';

/// Loại khung giờ đặc biệt: trong khung giờ chỉ dùng được các app "luôn được phép".
enum ScheduleType {
  sleep('sleep', 'Giờ ngủ'),
  study('study', 'Giờ học');

  const ScheduleType(this.key, this.label);

  final String key;
  final String label;

  static ScheduleType fromKey(String? key) =>
      values.firstWhere((t) => t.key == key, orElse: () => ScheduleType.sleep);
}

/// Một khung giờ ngủ/học lặp lại theo các thứ trong tuần.
///
/// [days] dùng quy ước của [DateTime.weekday]: 1 = Thứ Hai ... 7 = Chủ nhật.
/// [startMinute]/[endMinute] tính từ 0 giờ (0..1439). Nếu end <= start thì khung giờ
/// kéo qua nửa đêm (ví dụ ngủ 21:00 -> 06:30) và [days] là ngày BẮT ĐẦU khung giờ.
@freezed
sealed class ScheduleWindow with _$ScheduleWindow {
  const ScheduleWindow._();

  const factory ScheduleWindow({
    required ScheduleType type,
    required List<int> days,
    required int startMinute,
    required int endMinute,
  }) = _ScheduleWindow;

  bool get crossesMidnight => endMinute <= startMinute;

  /// Thời điểm [now] có nằm trong khung giờ không.
  bool contains(DateTime now) {
    final minute = now.hour * 60 + now.minute;
    if (!crossesMidnight) {
      return days.contains(now.weekday) && minute >= startMinute && minute < endMinute;
    }
    final yesterday = now.weekday == DateTime.monday ? DateTime.sunday : now.weekday - 1;
    return (days.contains(now.weekday) && minute >= startMinute) ||
        (days.contains(yesterday) && minute < endMinute);
  }

  /// Lần bắt đầu kế tiếp sau [now] (trong 8 ngày tới), null nếu không chọn ngày nào.
  DateTime? nextStart(DateTime now) {
    for (var offset = 0; offset <= 7; offset++) {
      final day = DateTime(now.year, now.month, now.day + offset);
      if (!days.contains(day.weekday)) continue;
      final start = DateTime(day.year, day.month, day.day, startMinute ~/ 60, startMinute % 60);
      if (start.isAfter(now)) return start;
    }
    return null;
  }

  /// Thời điểm kết thúc của khung giờ đang diễn ra lúc [now].
  DateTime endAfter(DateTime now) {
    final minute = now.hour * 60 + now.minute;
    final endsTomorrow = crossesMidnight && minute >= startMinute;
    return DateTime(now.year, now.month, now.day + (endsTomorrow ? 1 : 0), endMinute ~/ 60, endMinute % 60);
  }

  Map<String, Object?> toMap() => {
    'type': type.key,
    'days': [...days]..sort(),
    'start': startMinute,
    'end': endMinute,
  };

  static ScheduleWindow? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final start = raw['start'];
    final end = raw['end'];
    final days = raw['days'];
    if (start is! num || end is! num || days is! List) return null;
    final validDays = days.whereType<num>().map((d) => d.toInt()).where((d) => d >= 1 && d <= 7);
    return ScheduleWindow(
      type: ScheduleType.fromKey(raw['type'] as String?),
      days: validDays.toSet().toList()..sort(),
      startMinute: start.toInt().clamp(0, 1439),
      endMinute: end.toInt().clamp(0, 1439),
    );
  }
}

/// Cảnh báo dùng máy liên tục: sau [afterMinutes] phút liên tục thì bắt nghỉ [breakMinutes] phút.
@freezed
sealed class BreakRule with _$BreakRule {
  const factory BreakRule({
    @Default(false) bool enabled,
    @Default(45) int afterMinutes,
    @Default(10) int breakMinutes,
  }) = _BreakRule;
}

/// Bộ luật bố mẹ đặt cho một trẻ - document `children/{childId}/rules/current`.
///
/// Máy trẻ lưu bản sao vào drift (chạy được khi mất mạng) và chuyển sang dạng gọn cho
/// AccessibilityService native (khóa app khi app Flutter đã đóng).
@freezed
sealed class ChildRules with _$ChildRules {
  const ChildRules._();

  const factory ChildRules({
    /// Giới hạn tổng mỗi ngày (phút) cho Thứ Hai - Thứ Sáu; null = không giới hạn.
    int? weekdayLimitMinutes,

    /// Giới hạn tổng mỗi ngày cho Thứ Bảy, Chủ nhật; null = không giới hạn.
    int? weekendLimitMinutes,
    @Default(<ScheduleWindow>[]) List<ScheduleWindow> schedules,
    @Default(BreakRule()) BreakRule breakRule,

    /// Nhắc 20-20-20: mỗi 20 phút nhìn xa 6 m trong 20 giây.
    @Default(true) bool eyeRestReminder,

    /// Nhắc trước giờ ngủ 15 phút.
    @Default(true) bool bedtimeReminder,

    /// App mới cài bị khóa cho đến khi bố mẹ duyệt.
    @Default(false) bool lockNewApps,

    /// Bước 12: dùng camera trước ước lượng khoảng cách mắt - màn hình.
    @Default(false) bool faceDistanceCheck,
    DateTime? updatedAt,
    String? updatedBy,
  }) = _ChildRules;

  static const empty = ChildRules();

  /// Giới hạn áp dụng cho ngày [day] (cuối tuần = Thứ Bảy, Chủ nhật).
  int? limitFor(DateTime day) =>
      isWeekend(day) ? weekendLimitMinutes : weekdayLimitMinutes;

  static bool isWeekend(DateTime day) =>
      day.weekday == DateTime.saturday || day.weekday == DateTime.sunday;

  /// Khung giờ ngủ/học đang diễn ra lúc [now] (giờ ngủ ưu tiên nếu trùng).
  ScheduleWindow? activeWindow(DateTime now) {
    ScheduleWindow? found;
    for (final w in schedules) {
      if (!w.contains(now)) continue;
      if (w.type == ScheduleType.sleep) return w;
      found ??= w;
    }
    return found;
  }

  /// Giờ ngủ gần nhất sắp bắt đầu sau [now].
  DateTime? nextBedtime(DateTime now) {
    DateTime? best;
    for (final w in schedules.where((w) => w.type == ScheduleType.sleep)) {
      final start = w.nextStart(now);
      if (start != null && (best == null || start.isBefore(best))) best = start;
    }
    return best;
  }

  /// Dữ liệu ghi Firestore (không gồm updatedAt/updatedBy - repository tự thêm).
  Map<String, Object?> toMap() => {
    RulesFields.weekdayLimitMinutes: weekdayLimitMinutes,
    RulesFields.weekendLimitMinutes: weekendLimitMinutes,
    RulesFields.schedules: [for (final s in schedules) s.toMap()],
    RulesFields.breakEnabled: breakRule.enabled,
    RulesFields.breakAfterMinutes: breakRule.afterMinutes,
    RulesFields.breakMinutes: breakRule.breakMinutes,
    RulesFields.eyeRestReminder: eyeRestReminder,
    RulesFields.bedtimeReminder: bedtimeReminder,
    RulesFields.lockNewApps: lockNewApps,
    RulesFields.faceDistanceCheck: faceDistanceCheck,
  };

  static ChildRules fromMap(Map<String, Object?>? data) {
    if (data == null) return empty;
    int? minutesOrNull(Object? v) => v is num && v > 0 ? v.toInt() : null;
    int minutesOr(Object? v, int fallback) => v is num && v > 0 ? v.toInt() : fallback;
    bool flag(Object? v, bool fallback) => v is bool ? v : fallback;
    final rawSchedules = data[RulesFields.schedules];
    final updatedAt = data[RulesFields.updatedAt];

    return ChildRules(
      weekdayLimitMinutes: minutesOrNull(data[RulesFields.weekdayLimitMinutes]),
      weekendLimitMinutes: minutesOrNull(data[RulesFields.weekendLimitMinutes]),
      schedules: [
        if (rawSchedules is List) ...rawSchedules.map(ScheduleWindow.fromMap).nonNulls,
      ],
      breakRule: BreakRule(
        enabled: flag(data[RulesFields.breakEnabled], false),
        afterMinutes: minutesOr(data[RulesFields.breakAfterMinutes], 45),
        breakMinutes: minutesOr(data[RulesFields.breakMinutes], 10),
      ),
      eyeRestReminder: flag(data[RulesFields.eyeRestReminder], true),
      bedtimeReminder: flag(data[RulesFields.bedtimeReminder], true),
      lockNewApps: flag(data[RulesFields.lockNewApps], false),
      faceDistanceCheck: flag(data[RulesFields.faceDistanceCheck], false),
      // Timestamp (Firestore) hoặc số ms (bản lưu drift)
      updatedAt: switch (updatedAt) {
        final DateTime d => d,
        final num ms => DateTime.fromMillisecondsSinceEpoch(ms.toInt()),
        _ => _dateFromTimestamp(updatedAt),
      },
      updatedBy: data[RulesFields.updatedBy] as String?,
    );
  }

  /// Đọc `Timestamp` mà không phụ thuộc cloud_firestore (domain thuần Dart).
  static DateTime? _dateFromTimestamp(Object? value) {
    try {
      return (value as dynamic)?.toDate() as DateTime?;
    } catch (_) {
      return null;
    }
  }
}

/// Tên field trong `rules/current` (khớp Security Rules).
abstract final class RulesFields {
  static const weekdayLimitMinutes = 'weekdayLimitMinutes';
  static const weekendLimitMinutes = 'weekendLimitMinutes';
  static const schedules = 'schedules';
  static const breakEnabled = 'breakEnabled';
  static const breakAfterMinutes = 'breakAfterMinutes';
  static const breakMinutes = 'breakMinutes';
  static const eyeRestReminder = 'eyeRestReminder';
  static const bedtimeReminder = 'bedtimeReminder';
  static const lockNewApps = 'lockNewApps';
  static const faceDistanceCheck = 'faceDistanceCheck';
  static const updatedAt = 'updatedAt';
  static const updatedBy = 'updatedBy';

  static const all = [
    weekdayLimitMinutes,
    weekendLimitMinutes,
    schedules,
    breakEnabled,
    breakAfterMinutes,
    breakMinutes,
    eyeRestReminder,
    bedtimeReminder,
    lockNewApps,
    faceDistanceCheck,
    updatedAt,
    updatedBy,
  ];
}

/// "HH:mm" từ số phút tính từ 0 giờ.
String minuteOfDayText(int minute) =>
    '${(minute ~/ 60).toString().padLeft(2, '0')}:${(minute % 60).toString().padLeft(2, '0')}';
