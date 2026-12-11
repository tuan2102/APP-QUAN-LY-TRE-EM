import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/formatters/date_text.dart';
import '../../../../shared/formatters/duration_text.dart';
import '../../domain/usage_stats.dart';

/// Biểu đồ cột: thời gian dùng máy mỗi ngày (1 chuỗi số liệu -> 1 màu, không cần chú thích).
/// Chạm vào cột để xem số liệu chính xác.
class DailyUsageChart extends StatelessWidget {
  const DailyUsageChart({super.key, required this.summary});

  final UsageSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final window = summary.window;
    final points = summary.dailyMinutes;
    final isMonth = window.period == StatsPeriod.month;
    final maxMinutes = points.fold<int>(0, (m, p) => p.minutes > m ? p.minutes : m);
    final interval = _niceInterval(maxMinutes);
    final maxY = ((maxMinutes / interval).ceil() * interval).clamp(interval, double.infinity).toDouble();
    final barWidth = isMonth ? 6.0 : 20.0;
    final axisStyle = theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant);

    Color barColor(DateTime day) {
      // Ngày: tô đậm ngày đang xem, các ngày còn lại làm nền tham chiếu
      if (window.period == StatsPeriod.day && day != window.anchor) return scheme.outlineVariant;
      return scheme.primary;
    }

    return AspectRatio(
      aspectRatio: 1.7,
      child: BarChart(
        BarChartData(
          maxY: maxY,
          alignment: BarChartAlignment.spaceAround,
          borderData: FlBorderData(
            show: true,
            border: Border(bottom: BorderSide(color: scheme.outline.withValues(alpha: 0.6))),
          ),
          gridData: FlGridData(
            drawVerticalLine: false,
            horizontalInterval: interval,
            getDrawingHorizontalLine: (_) => FlLine(color: scheme.outlineVariant.withValues(alpha: 0.5), strokeWidth: 1),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                interval: interval,
                getTitlesWidget: (value, meta) => value == 0 || value > maxY
                    ? const SizedBox.shrink()
                    : SideTitleWidget(
                        meta: meta,
                        child: Text(durationShortText(Duration(minutes: value.round())), style: axisStyle),
                      ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= points.length) return const SizedBox.shrink();
                  final day = points[index].day;
                  // Tháng: chỉ ghi ngày 1, 5, 10, 15... cho đỡ rối
                  if (isMonth && day.day != 1 && day.day % 5 != 0) return const SizedBox.shrink();
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(isMonth ? '${day.day}' : weekdayShort(day), style: axisStyle),
                  );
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
                final point = points[group.x];
                return BarTooltipItem(
                  '${weekdayShort(point.day)} ${dayMonthText(point.day)}\n',
                  TextStyle(color: scheme.onInverseSurface, fontSize: 12),
                  children: [
                    TextSpan(
                      text: durationText(Duration(minutes: point.minutes), zeroAsMinutes: true),
                      style: TextStyle(color: scheme.onInverseSurface, fontWeight: FontWeight.w700, fontSize: 14),
                    ),
                  ],
                );
              },
            ),
          ),
          barGroups: [
            for (var i = 0; i < points.length; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: points[i].minutes.toDouble(),
                    width: barWidth,
                    color: barColor(points[i].day),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  /// Vạch chia trục dọc tròn số: 15p, 30p, 1g, 2g...
  static double _niceInterval(int maxMinutes) {
    const steps = [15, 30, 60, 120, 180, 240, 360];
    for (final step in steps) {
      if (maxMinutes <= step * 4) return step.toDouble();
    }
    return 480;
  }

}
