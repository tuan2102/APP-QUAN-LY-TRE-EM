import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_mode/presentation/app_mode_controller.dart';

/// Trang chính chế độ Trẻ em (tạm thời): giao diện tươi sáng, chữ to.
/// Bước 4 thêm quét mã QR liên kết với bố mẹ, Bước 5 hiển thị thời gian đã dùng / còn lại.
class ChildHomeScreen extends ConsumerWidget {
  const ChildHomeScreen({super.key});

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
                  Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(color: scheme.primaryContainer, shape: BoxShape.circle),
                    child: Icon(Icons.emoji_emotions_rounded, size: 96, color: scheme.onPrimaryContainer),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Xin chào!',
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Máy này đang ở chế độ Trẻ em.',
                    style: theme.textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Card(
                    color: scheme.secondaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Icon(Icons.qr_code_scanner_rounded, size: 40, color: scheme.onSecondaryContainer),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              'Sắp tới con sẽ quét mã QR trên máy của bố mẹ để liên kết.',
                              style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSecondaryContainer),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  OutlinedButton.icon(
                    onPressed: () => ref.read(appModeControllerProvider.notifier).reset(),
                    icon: const Icon(Icons.swap_horiz_rounded),
                    label: const Text('Đổi chế độ (tạm thời)'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
