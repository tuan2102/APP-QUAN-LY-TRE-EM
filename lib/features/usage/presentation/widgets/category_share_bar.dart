import 'package:material_ui/material_ui.dart';

import '../../../../shared/formatters/duration_text.dart';
import '../../domain/app_usage.dart';
import '../app_category_icon.dart';
import '../chart_palette.dart';

/// Tỉ lệ thời gian theo nhóm ứng dụng: một thanh chia khối (dễ đọc hơn biểu đồ tròn)
/// + chú thích tên, thời gian của từng nhóm. Tối đa 5 nhóm, phần còn lại gộp vào "Khác".
class CategoryShareBar extends StatelessWidget {
  const CategoryShareBar({super.key, required this.categories});

  final Map<AppCategory, int> categories;

  static const maxParts = 5;
  static const _barHeight = 28.0;
  static const _gap = 2.0;

  /// Gộp nhóm nhỏ vào "Khác", giữ thứ tự màu cố định.
  static List<({AppCategory category, int minutes})> parts(Map<AppCategory, int> categories) {
    final ranked = categories.entries.where((e) => e.value > 0 && e.key != AppCategory.other).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final kept = ranked.take(maxParts).map((e) => e.key).toSet();
    final otherMinutes = (categories[AppCategory.other] ?? 0) +
        ranked.skip(maxParts).fold<int>(0, (total, e) => total + e.value);

    return [
      for (final category in ChartPalette.categoryOrder)
        if (kept.contains(category)) (category: category, minutes: categories[category]!),
      if (otherMinutes > 0) (category: AppCategory.other, minutes: otherMinutes),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = theme.brightness;
    final items = parts(categories);
    final total = items.fold<int>(0, (sum, p) => sum + p.minutes);
    if (total == 0) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: items.map((p) => '${p.category.label} ${_percent(p.minutes, total)}').join(', '),
          child: SizedBox(
            height: _barHeight,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final usable = constraints.maxWidth - _gap * (items.length - 1);
                return Row(
                  children: [
                    for (var i = 0; i < items.length; i++) ...[
                      if (i > 0) const SizedBox(width: _gap),
                      _Block(
                        width: usable * items[i].minutes / total,
                        color: ChartPalette.category(items[i].category, brightness),
                        labelColor: ChartPalette.labelOn(items[i].category, brightness),
                        label: _percent(items[i].minutes, total),
                        tooltip: '${items[i].category.label}: ${durationText(Duration(minutes: items[i].minutes))}',
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Chú thích theo đúng thứ tự khối; chữ dùng màu chữ, ô màu bên cạnh mang nhận diện
        for (final p in items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: ChartPalette.category(p.category, brightness),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 10),
                Icon(p.category.icon, size: 18, color: scheme.onSurfaceVariant),
                const SizedBox(width: 6),
                Expanded(child: Text(p.category.label, style: theme.textTheme.bodyMedium)),
                Text(
                  durationText(Duration(minutes: p.minutes)),
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
      ],
    );
  }

  static String _percent(int part, int total) => '${(part * 100 / total).round()}%';
}

class _Block extends StatelessWidget {
  const _Block({
    required this.width,
    required this.color,
    required this.labelColor,
    required this.label,
    required this.tooltip,
  });

  final double width;
  final Color color;
  final Color labelColor;
  final String label;
  final String tooltip;

  /// Khối hẹp hơn mức này thì không in % (số liệu vẫn có ở chú thích bên dưới).
  static const _minLabelWidth = 40.0;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Container(
        width: width,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
        child: width >= _minLabelWidth
            ? Text(
                label,
                maxLines: 1,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: labelColor,
                  fontWeight: FontWeight.w700,
                ),
              )
            : null,
      ),
    );
  }
}
