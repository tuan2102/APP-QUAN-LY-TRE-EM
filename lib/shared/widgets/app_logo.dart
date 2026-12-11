import 'package:material_ui/material_ui.dart';

/// Logo app: chiếc khiên trong vòng tròn, màu theo theme đang dùng (Phụ huynh xanh, Trẻ em cam).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 88});

  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: scheme.primaryContainer, shape: BoxShape.circle),
      child: Icon(
        Icons.shield_rounded,
        size: size * 0.55,
        color: scheme.onPrimaryContainer,
        semanticLabel: 'Logo Quản lý trẻ em',
      ),
    );
  }
}
