import 'dart:convert';

import '../../apps/domain/managed_app.dart';
import '../../rules/domain/child_rules.dart';
import '../../rules/domain/extra_time_request.dart';
import '../../usage/domain/app_usage.dart';

/// Bộ luật gọn gửi xuống Kotlin (kênh "quanlytreem/guard", method `saveSnapshot`).
/// Kotlin đọc bằng `GuardSnapshot.parse` trong GuardRules.kt - giữ hai bên khớp tên trường.
String compileGuardSnapshot({
  required String childName,
  required ChildRules rules,
  required Iterable<ManagedApp> apps,
  required Iterable<ExtraTimeRequest> requests,
  required DateTime now,
}) {
  final today = UsageDay.keyOf(now);
  final extra = approvedExtraMinutes(requests, today);
  return jsonEncode({
    'v': 1,
    'childName': childName,
    'weekdayLimit': rules.weekdayLimitMinutes ?? 0,
    'weekendLimit': rules.weekendLimitMinutes ?? 0,
    'schedules': [for (final s in rules.schedules) s.toMap()],
    'breakEnabled': rules.breakRule.enabled,
    'breakAfter': rules.breakRule.afterMinutes,
    'breakMinutes': rules.breakRule.breakMinutes,
    'eyeRest': rules.eyeRestReminder,
    'bedtimeReminder': rules.bedtimeReminder,
    'lockNewApps': rules.lockNewApps,
    'apps': {
      for (final a in apps)
        if (!a.uninstalled)
          a.packageName: {
            's': a.status.key,
            'a': a.alwaysAllowed,
            'l': a.dailyLimitMinutes ?? 0,
            'n': a.appName,
          },
    },
    'grants': {'date': today, 'total': extra.total, 'perApp': extra.perApp},
    'updatedAt': now.millisecondsSinceEpoch,
  });
}

/// Hôm nay trẻ còn được dùng bao lâu (hiện trên trang chính Trẻ em).
class TodayAllowance {
  const TodayAllowance({
    required this.limitMinutes,
    required this.extraMinutes,
    required this.activeWindow,
  });

  /// Giới hạn hôm nay đã cộng giờ được thêm; null = không giới hạn.
  final int? limitMinutes;

  /// Số phút bố mẹ cho thêm hôm nay.
  final int extraMinutes;

  /// Đang trong giờ ngủ/giờ học.
  final ScheduleWindow? activeWindow;

  Duration? get limit => limitMinutes == null ? null : Duration(minutes: limitMinutes!);

  static TodayAllowance compute(ChildRules rules, Iterable<ExtraTimeRequest> requests, DateTime now) {
    final base = rules.limitFor(now);
    final extra = approvedExtraMinutes(requests, UsageDay.keyOf(now)).total;
    return TodayAllowance(
      limitMinutes: base == null ? null : base + extra,
      extraMinutes: extra,
      activeWindow: rules.activeWindow(now),
    );
  }
}
