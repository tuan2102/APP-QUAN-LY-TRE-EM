import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

/// Ảnh đại diện hình tròn: ưu tiên ảnh mới chọn (bytes), rồi ảnh mạng (photoUrl),
/// nếu không có hoặc tải lỗi thì hiện chữ cái đầu của tên.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.name,
    this.photoUrl,
    this.memoryBytes,
    this.size = 56,
  });

  final String name;
  final String? photoUrl;
  final Uint8List? memoryBytes;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final initial = name.trim().isNotEmpty ? name.trim().characters.first.toUpperCase() : '?';

    Widget fallback() => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: scheme.primaryContainer, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          fontSize: size * 0.42,
          fontWeight: FontWeight.w700,
          color: scheme.onPrimaryContainer,
        ),
      ),
    );

    if (memoryBytes != null) {
      return ClipOval(
        child: Image.memory(
          memoryBytes!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => fallback(),
        ),
      );
    }

    if (photoUrl != null && photoUrl!.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          photoUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => fallback(),
        ),
      );
    }

    return fallback();
  }
}
