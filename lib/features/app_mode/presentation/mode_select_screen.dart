import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/widgets/app_logo.dart';
import '../domain/app_mode.dart';
import 'app_mode_controller.dart';
import 'widgets/mode_option_card.dart';

/// Màn hình đầu tiên: chọn máy này dùng cho Phụ huynh hay Trẻ em.
/// Chọn xong, router tự chuyển sang màn hình chính của chế độ đó (xem app_router.dart).
class ModeSelectScreen extends ConsumerWidget {
  const ModeSelectScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                children: [
                  const AppLogo(),
                  const SizedBox(height: 16),
                  Text(
                    'Quản lý trẻ em',
                    style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Máy này sẽ được dùng bởi ai?',
                    style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  ModeOptionCard(
                    icon: Icons.family_restroom_rounded,
                    title: 'Phụ huynh',
                    description: 'Quản lý hồ sơ của con, đặt giới hạn thời gian, xem thống kê và nhận cảnh báo.',
                    containerColor: scheme.primaryContainer,
                    contentColor: scheme.onPrimaryContainer,
                    onTap: () => ref.read(appModeControllerProvider.notifier).select(AppMode.parent),
                  ),
                  const SizedBox(height: 16),
                  ModeOptionCard(
                    icon: Icons.child_care_rounded,
                    title: 'Trẻ em',
                    description: 'Cài trên máy của con. Ứng dụng chạy nền để giúp con dùng điện thoại an toàn, đúng giờ.',
                    containerColor: scheme.tertiaryContainer,
                    contentColor: scheme.onTertiaryContainer,
                    onTap: () => _confirmChildMode(context, ref),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Chỉ cần chọn 1 lần, lần sau mở app sẽ vào thẳng màn hình chính.',
                    style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Chế độ Trẻ em sẽ chạy nền và áp dụng luật -> hỏi lại để tránh phụ huynh bấm nhầm.
  Future<void> _confirmChildMode(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.child_care_rounded),
        title: const Text('Đây là máy của con?'),
        content: const Text(
          'Ở chế độ Trẻ em, ứng dụng sẽ chạy nền để đếm thời gian dùng máy và áp dụng giới hạn do bố mẹ đặt.\n\n'
          'Nếu đây là máy của bố mẹ, hãy chọn "Phụ huynh".',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Quay lại'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Đúng, máy của con'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(appModeControllerProvider.notifier).select(AppMode.child);
    }
  }
}
