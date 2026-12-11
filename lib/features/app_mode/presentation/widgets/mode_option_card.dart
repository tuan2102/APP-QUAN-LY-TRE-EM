import 'package:material_ui/material_ui.dart';

/// Thẻ lựa chọn 1 chế độ: biểu tượng lớn + tên + mô tả, bấm cả thẻ để chọn.
class ModeOptionCard extends StatelessWidget {
  const ModeOptionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.containerColor,
    required this.contentColor,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final Color containerColor;
  final Color contentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      color: containerColor,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(color: contentColor.withValues(alpha: 0.12), shape: BoxShape.circle),
                child: Icon(icon, size: 36, color: contentColor),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: textTheme.titleLarge?.copyWith(color: contentColor, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(description, style: textTheme.bodyMedium?.copyWith(color: contentColor)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: contentColor),
            ],
          ),
        ),
      ),
    );
  }
}
