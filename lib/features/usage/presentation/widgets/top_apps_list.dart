import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../../shared/formatters/duration_text.dart';
import '../../domain/usage_stats.dart';
import '../app_category_icon.dart';

/// Top ứng dụng dùng nhiều nhất: mỗi dòng có icon, tên, thời gian và thanh so sánh
/// (cùng 1 màu, dài nhất = app dùng nhiều nhất).
class TopAppsList extends StatelessWidget {
  const TopAppsList({super.key, required this.apps, this.limit = 5, this.icons = const {}});

  final List<AppMinutes> apps;
  final int limit;

  /// Icon thật của app (PNG nhỏ máy trẻ gửi lên ở Bước 10), theo packageName.
  final Map<String, Uint8List> icons;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final top = apps.where((a) => a.minutes > 0).take(limit).toList();
    if (top.isEmpty) {
      return Text(
        'Chưa có ứng dụng nào dùng quá 1 phút.',
        style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      );
    }
    final maxMinutes = top.first.minutes;

    return Column(
      children: [
        for (var i = 0; i < top.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                if (icons[top[i].packageName] case final icon?)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.memory(icon, width: 40, height: 40, gaplessPlayback: true),
                  )
                else
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: scheme.secondaryContainer,
                    foregroundColor: scheme.onSecondaryContainer,
                    child: Icon(top[i].category.icon, size: 22),
                  ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${i + 1}. ${top[i].appName}',
                              style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            durationText(Duration(minutes: top[i].minutes)),
                            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: top[i].minutes / maxMinutes,
                          minHeight: 8,
                          color: scheme.primary,
                          backgroundColor: scheme.primaryContainer.withValues(alpha: 0.5),
                        ),
                      ),
                      Text(
                        top[i].category.label,
                        style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
