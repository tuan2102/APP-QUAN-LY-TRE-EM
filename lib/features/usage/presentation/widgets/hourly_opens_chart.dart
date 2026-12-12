import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/formatters/date_text.dart';
import '../../../eye_care/domain/eye_guard_logic.dart' show EyeReminderKind;
import '../../domain/usage_stats.dart';

typedef HourlyOpens = Map<int, List<({String packageName, String appName, int count})>>;

/// Bước 10: lịch sử mở app theo giờ trong ngày (0h - 23h).
///
/// 1 chuỗi số liệu -> 1 màu, không cần chú thích. Chạm vào cột để xem app nào được mở.
/// Bên dưới có dòng tóm tắt giờ mở nhiều nhất (đọc được cả khi không nhìn biểu đồ).
class HourlyOpensChart extends StatelessWidget {
  const HourlyOpensChart({super.key, required this.opensByHour});

  final HourlyOpens opensByHour;

  static int totalOf(HourlyOpens opens, int hour) =>
      opens[hour]?.fold<int>(0, (sum, a) => sum + a.count) ?? 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final totals = [for (var h = 0; h < 24; h++) totalOf(opensByHour, h)];
    final maxCount = totals.fold<int>(0, (m, v) => v > m ? v : m);
    if (maxCount == 0) {
      return Text(
        'Chưa có lần mở app nào được ghi lại trong kỳ này.',
        style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      );
    }
    final interval = _niceInterval(maxCount);
    final maxY = (maxCount / interval).ceil() * interval;
    final axisStyle = theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant);
    final peak = totals.indexOf(maxCount);
    final peakApps = (opensByHour[peak] ?? const []).take(3).map((a) => '${a.appName} (${a.count})').join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: 2,
          child: BarChart(
            BarChartData(
              maxY: maxY.toDouble(),
              alignment: BarChartAlignment.spaceBetween,
              borderData: FlBorderData(
                show: true,
                border: Border(bottom: BorderSide(color: scheme.outline.withValues(alpha: 0.6))),
              ),
              gridData: FlGridData(
                drawVerticalLine: false,
                horizontalInterval: interval.toDouble(),
                getDrawingHorizontalLine: (_) =>
                    FlLine(color: scheme.outlineVariant.withValues(alpha: 0.5), strokeWidth: 1),
              ),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    interval: interval.toDouble(),
                    getTitlesWidget: (value, meta) => value == 0 || value > maxY
                        ? const SizedBox.shrink()
                        : SideTitleWidget(meta: meta, child: Text('${value.round()}', style: axisStyle)),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 24,
                    getTitlesWidget: (value, meta) {
                      final hour = value.toInt();
                      if (hour % 6 != 0) return const SizedBox.shrink();
                      return SideTitleWidget(meta: meta, child: Text('${hour}h', style: axisStyle));
                    },
                  ),
                ),
              ),
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  fitInsideHorizontally: true,
                  fitInsideVertically: true,
                  tooltipBorderRadius: BorderRadius.circular(8),
                  getTooltipColor: (_) => scheme.inverseSurface,
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    final hour = group.x;
                    final apps = (opensByHour[hour] ?? const []).take(3);
                    return BarTooltipItem(
                      '${clockText(hour, 0)} - ${clockText((hour + 1) % 24, 0)}\n',
                      TextStyle(color: scheme.onInverseSurface, fontSize: 12),
                      children: [
                        TextSpan(
                          text: '${totals[hour]} lần mở',
                          style: TextStyle(color: scheme.onInverseSurface, fontWeight: FontWeight.w700, fontSize: 14),
                        ),
                        for (final a in apps)
                          TextSpan(
                            text: '\n${a.appName}: ${a.count}',
                            style: TextStyle(color: scheme.onInverseSurface, fontSize: 12),
                          ),
                      ],
                    );
                  },
                ),
              ),
              barGroups: [
                for (var h = 0; h < 24; h++)
                  BarChartGroupData(
                    x: h,
                    barRods: [
                      BarChartRodData(
                        toY: totals[h].toDouble(),
                        width: 7,
                        color: scheme.primary,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Mở app nhiều nhất lúc ${clockText(peak, 0)} - ${clockText((peak + 1) % 24, 0)}: '
          '$maxCount lần${peakApps.isEmpty ? '' : ' · $peakApps'}',
          style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }

  static int _niceInterval(int max) {
    const steps = [1, 2, 5, 10, 20, 50, 100];
    for (final step in steps) {
      if (max <= step * 4) return step;
    }
    return 200;
  }
}

/// Bước 12 + Nhóm 1: số lần nhắc bảo vệ mắt và tư thế (chỉ là con số, không có ảnh).
class EyeCareSummary extends StatelessWidget {
  const EyeCareSummary({super.key, required this.summary});

  final UsageSummary summary;

  static const _items = [
    (EyeReminderKind.tooClose, Icons.social_distance_rounded, 'Ngồi quá gần màn hình'),
    (EyeReminderKind.sleepy, Icons.bedtime_rounded, 'Buồn ngủ (sau 21h)'),
    (EyeReminderKind.fewBlinks, Icons.remove_red_eye_rounded, 'Ít chớp mắt'),
    (EyeReminderKind.headDown, Icons.accessibility_new_rounded, 'Cúi đầu quá lâu'),
    (EyeReminderKind.lyingDown, Icons.airline_seat_flat_rounded, 'Nằm dùng máy'),
    (EyeReminderKind.tooDark, Icons.light_mode_rounded, 'Phòng quá tối'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final counts = summary.eyeCare;

    Widget tile(IconData icon, String label, int count) => Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: count > 0 ? scheme.primary : scheme.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$count lần', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                Text(label, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Số lần app đã nhắc con',
          style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < _items.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 8),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, item) in _items.skip(i).take(2).indexed) ...[
                  if (index > 0) const SizedBox(width: 8),
                  Expanded(child: tile(item.$2, item.$3, counts[item.$1])),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: 8),
        Text(
          'Camera và cảm biến xử lý ngay trên máy của con; không ảnh nào được lưu hay gửi đi, chỉ gửi số lần nhắc.',
          style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
