import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/storage/preferences_provider.dart';
import '../data/face_sampler.dart';
import 'eye_guard_providers.dart';

/// Màn hình cho trẻ: giải thích rõ camera dùng để làm gì, xin quyền camera, đo mốc 30 cm.
class EyeGuardSetupScreen extends ConsumerStatefulWidget {
  const EyeGuardSetupScreen({super.key});

  @override
  ConsumerState<EyeGuardSetupScreen> createState() => _EyeGuardSetupScreenState();
}

class _EyeGuardSetupScreenState extends ConsumerState<EyeGuardSetupScreen> {
  bool? _permission;
  bool _measuring = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    ref.read(sharedPreferencesProvider).setBool(PrefKeys.faceConsentSeen, true);
    ref.read(faceSamplerProvider).hasPermission().then((value) {
      if (mounted) setState(() => _permission = value);
    });
  }

  Future<void> _requestPermission() async {
    final granted = await ref.read(faceSamplerProvider).requestPermission();
    if (mounted) setState(() => _permission = granted);
  }

  Future<void> _calibrate() async {
    setState(() {
      _measuring = true;
      _message = null;
    });
    final error = await ref.read(eyeGuardProvider.notifier).calibrate();
    if (!mounted) return;
    setState(() {
      _measuring = false;
      _message = error ?? 'Xong rồi! Từ giờ app sẽ nhắc nếu con ngồi quá gần màn hình.';
      if (error == null) _permission = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = ref.watch(eyeGuardProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Bảo vệ mắt')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                Text(
                  'Camera giúp con giữ mắt khỏe',
                  style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700, color: scheme.primary),
                ),
                const SizedBox(height: 12),
                Card(
                  color: scheme.secondaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Camera trước dùng để làm gì?',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: scheme.onSecondaryContainer,
                          ),
                        ),
                        const SizedBox(height: 8),
                        for (final line in const [
                          (Icons.straighten_rounded, 'Khoảng 45 giây một lần, khi con đang mở app này, camera bật trong 1-2 giây để đo mắt con cách màn hình bao xa.'),
                          (Icons.bedtime_rounded, 'Sau 9 giờ tối, nếu mắt con lim dim nhiều lần, app nhắc con đi ngủ.'),
                          (Icons.no_photography_rounded, 'Ảnh được xử lý ngay trên máy rồi bỏ đi: KHÔNG lưu, KHÔNG gửi cho ai, kể cả bố mẹ.'),
                          (Icons.bar_chart_rounded, 'Bố mẹ chỉ biết số lần app đã nhắc con.'),
                          (Icons.photo_camera_front_rounded, 'Khi camera đang bật, trang chính có biểu tượng camera để con biết.'),
                        ])
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(line.$1, color: scheme.onSecondaryContainer),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    line.$2,
                                    style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSecondaryContainer),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (!status.enabledByParent)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.info_outline_rounded),
                      title: const Text('Bố mẹ chưa bật tính năng này'),
                      subtitle: const Text('Khi bố mẹ bật “Bảo vệ mắt bằng camera”, app mới bắt đầu đo.'),
                    ),
                  ),
                const SizedBox(height: 8),
                _StepCard(
                  number: 1,
                  title: 'Cho phép dùng camera',
                  done: _permission == true,
                  child: FilledButton.tonal(onPressed: _requestPermission, child: const Text('Cho phép')),
                ),
                const SizedBox(height: 12),
                _StepCard(
                  number: 2,
                  title: 'Đo mốc 30 cm',
                  done: status.calibrated,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Con ngồi thẳng, cầm máy cách mắt khoảng 30 cm (dài bằng cây thước kẻ 30 cm '
                        'hoặc một gang tay rưỡi của bố mẹ), nhìn vào màn hình rồi bấm “Đo ngay”.',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: _measuring ? null : _calibrate,
                        icon: _measuring
                            ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.center_focus_strong_rounded),
                        label: Text(_measuring ? 'Đang đo...' : (status.calibrated ? 'Đo lại' : 'Đo ngay')),
                      ),
                    ],
                  ),
                ),
                if (_message != null) ...[
                  const SizedBox(height: 12),
                  Text(_message!, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                ],
                const SizedBox(height: 24),
                OutlinedButton(
                  onPressed: () => context.canPop() ? context.pop() : context.go(AppRoutes.childHome),
                  child: const Text('Xong'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({required this.number, required this.title, required this.done, required this.child});

  final int number;
  final String title;
  final bool done;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      color: done ? scheme.secondaryContainer : scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: done ? scheme.primary : scheme.primaryContainer,
                  foregroundColor: done ? scheme.onPrimary : scheme.onPrimaryContainer,
                  child: done ? const Icon(Icons.check_rounded) : Text('$number'),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                if (done) Text('Đã xong', style: theme.textTheme.labelLarge?.copyWith(color: scheme.primary)),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}
