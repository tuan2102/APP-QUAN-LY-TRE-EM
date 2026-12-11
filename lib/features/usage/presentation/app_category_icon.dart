import 'package:material_ui/material_ui.dart';

import '../domain/app_usage.dart';

/// Icon đại diện cho từng nhóm ứng dụng (dùng khi chưa có icon thật của app).
extension AppCategoryIcon on AppCategory {
  IconData get icon => switch (this) {
    AppCategory.study => Icons.school_rounded,
    AppCategory.entertainment => Icons.smart_display_rounded,
    AppCategory.game => Icons.sports_esports_rounded,
    AppCategory.social => Icons.forum_rounded,
    AppCategory.other => Icons.apps_rounded,
  };
}
