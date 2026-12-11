import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:intl/intl.dart';

part 'app_usage.freezed.dart';

/// 5 nhóm ứng dụng. Máy trẻ tự phân loại (ApplicationInfo.category + từ khóa trong tên/gói),
/// phụ huynh sửa lại được trong màn Quản lý ứng dụng.
enum AppCategory {
  study('study', 'Học tập'),
  entertainment('entertainment', 'Giải trí'),
  game('game', 'Trò chơi'),
  social('social', 'Mạng xã hội'),
  other('other', 'Khác');

  const AppCategory(this.key, this.label);

  /// Chuỗi lưu trong Firestore / drift.
  final String key;

  /// Tên hiển thị tiếng Việt.
  final String label;

  static AppCategory fromKey(String? key) => switch (key) {
    'study' || 'productivity' => study,
    // Các khóa cũ (trước khi gộp còn 5 nhóm) vẫn đọc được
    'entertainment' || 'video' || 'audio' || 'image' || 'news' => entertainment,
    'game' => game,
    'social' => social,
    _ => other,
  };
}

/// Thời gian dùng một ứng dụng trong một khoảng thời gian.
@freezed
sealed class AppUsage with _$AppUsage {
  const AppUsage._();

  const factory AppUsage({
    required String packageName,
    required String appName,
    required AppCategory category,
    required Duration usage,
  }) = _AppUsage;

  /// Làm tròn tới phút gần nhất (dùng khi đồng bộ lên Firestore).
  int get roundedMinutes => (usage.inSeconds / 60).round();
}

/// Thời gian dùng máy trong một ngày (theo giờ máy), các app sắp xếp giảm dần.
@freezed
sealed class DailyUsage with _$DailyUsage {
  const DailyUsage._();

  const factory DailyUsage({
    /// Ngày dạng `yyyy-MM-dd`.
    required String date,
    required List<AppUsage> apps,
    required DateTime updatedAt,
  }) = _DailyUsage;

  Duration get total => apps.fold(Duration.zero, (sum, app) => sum + app.usage);

  int get totalRoundedMinutes => (total.inSeconds / 60).round();
}

/// Tiện ích về ngày dùng chung cho thu thập và thống kê.
abstract final class UsageDay {
  static final _format = DateFormat('yyyy-MM-dd');

  /// `2026-12-11`
  static String keyOf(DateTime time) => _format.format(time);

  static DateTime startOf(DateTime time) => DateTime(time.year, time.month, time.day);

  /// 0 giờ ngày hôm sau (dùng DateTime(...) để đúng cả khi đổi giờ mùa hè).
  static DateTime endOf(DateTime time) => DateTime(time.year, time.month, time.day + 1);

  static DateTime parse(String key) => _format.parseStrict(key);
}
