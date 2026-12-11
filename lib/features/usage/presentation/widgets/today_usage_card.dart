import 'package:material_ui/material_ui.dart';

import '../../../../shared/formatters/duration_text.dart';
import '../../domain/app_usage.dart';
import '../app_category_icon.dart';

/// Thẻ "Hôm nay" trên máy trẻ: đã dùng / còn lại và 3 app dùng nhiều nhất.
class TodayUsageCard extends StatelessWidget {
  const TodayUsageCard({super.key, required this.usage, this.dailyLimit, this.extraMinutes = 0});

  final DailyUsage? usage;

  /// Giới hạn hôm nay do bố mẹ đặt (Bước 7, đã cộng giờ được thêm); null = chưa đặt.
  final Duration? dailyLimit;

  /// Số phút bố mẹ đồng ý cho thêm hôm nay.
  final int extraMinutes;

  /// Còn ít hơn mức này thì đổi sang màu cảnh báo.
  static const warningThreshold = Duration(minutes: 10);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final used = usage?.total ?? Duration.zero;
    final limit = dailyLimit;
    final remaining = limit == null ? null : (limit - used).isNegative ? Duration.zero : limit - used;
    final isLow = remaining != null && remaining <= warningThreshold;
    final topApps = (usage?.apps ?? const <AppUsage>[]).take(3).toList();

    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Hôm nay của con',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _StatTile(
                    icon: Icons.hourglass_bottom_rounded,
                    label: 'Đã dùng',
                    value: durationText(used, zeroAsMinutes: true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatTile(
                    icon: Icons.timer_outlined,
                    label: 'Còn lại',
                    value: remaining == null ? 'Thoải mái' : durationText(remaining, zeroAsMinutes: true),
                    highlight: isLow,
                  ),
                ),
              ],
            ),
            if (limit != null) ...[
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  minHeight: 12,
                  value: limit.inSeconds == 0 ? 1 : (used.inSeconds / limit.inSeconds).clamp(0, 1),
                  color: isLow ? scheme.error : scheme.primary,
                  backgroundColor: scheme.surface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                extraMinutes > 0
                    ? 'Hôm nay con được dùng ${durationText(limit)} (bố mẹ cho thêm $extraMinutes phút).'
                    : 'Hôm nay con được dùng ${durationText(limit)}.',
                style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onPrimaryContainer),
              ),
            ] else ...[
              const SizedBox(height: 12),
              Text(
                'Bố mẹ chưa đặt giới hạn thời gian. Nhớ nghỉ mắt sau mỗi 20 phút nhé!',
                style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onPrimaryContainer),
              ),
            ],
            if (topApps.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text(
                'Con dùng nhiều nhất',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 8),
              for (final app in topApps)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: scheme.surface,
                        foregroundColor: scheme.primary,
                        child: Icon(app.category.icon, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          app.appName,
                          style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onPrimaryContainer),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        durationShortText(app.usage),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = highlight ? scheme.onErrorContainer : scheme.onSurface;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: highlight ? scheme.errorContainer : scheme.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 32, color: highlight ? scheme.error : scheme.primary),
          const SizedBox(height: 8),
          Text(label, style: theme.textTheme.labelLarge?.copyWith(color: foreground)),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: foreground),
          ),
        ],
      ),
    );
  }
}
