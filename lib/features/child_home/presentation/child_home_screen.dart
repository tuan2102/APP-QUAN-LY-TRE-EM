import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../app_mode/presentation/app_mode_controller.dart';
import '../../devices/data/device_link_repository.dart';
import '../../devices/domain/pairing_code.dart';
import '../../devices/presentation/child_link_session.dart';
import '../../eye_care/presentation/eye_guard_providers.dart';
import '../../guard/data/guard_native_source.dart';
import '../../guard/presentation/guard_providers.dart';
import '../../protection/data/child_protection_service.dart';
import '../../protection/presentation/protection_providers.dart';
import '../../rules/domain/child_rules.dart';
import '../../rules/presentation/extra_time_sheet.dart';
import '../../usage/presentation/usage_providers.dart';
import '../../usage/presentation/widgets/today_usage_card.dart';

/// Trang chính chế độ Trẻ em: giao diện tươi sáng, chữ to.
/// - Chưa liên kết: hướng dẫn quét mã QR của bố mẹ.
/// - Đã liên kết: đã dùng / còn lại hôm nay, xin thêm thời gian, nghỉ mắt, bảo vệ mắt.
class ChildHomeScreen extends ConsumerWidget {
  const ChildHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final linked = ref.watch(linkedChildProvider).value;

    // Giữ phiên liên kết chạy: báo pin/giờ online, tự gỡ khi bố mẹ xóa máy này
    ref.watch(childLinkSessionProvider);
    // Thu thập thời gian sử dụng, bật dịch vụ bảo vệ và tác vụ nền (khi đã liên kết + có quyền)
    ref.watch(childUsageSessionProvider);
    // Nghe luật của bố mẹ, gửi sự kiện khóa app, đồng bộ danh sách app (Bước 7, 9, 10)
    ref.watch(childGuardSessionProvider);

    ref.listen(linkedChildProvider.select((value) => value.value), (previous, next) {
      if (previous != null && next == null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('Bố mẹ đã gỡ liên kết máy này. Con có thể quét mã mới.')),
          );
      }
    });

    // Màn khóa bấm "Xin thêm thời gian" / bấm thông báo nghỉ mắt -> mở đúng chỗ
    ref.listen(pendingActionsProvider, (_, next) {
      final action = next.value;
      final link = ref.read(linkedChildProvider).value;
      if (action == null || link == null) return;
      switch (action) {
        case ExtraTimeAction(:final packageName, :final appName):
          unawaited(_askForMoreTime(context, link, packageName: packageName, appName: appName));
        case EyeRestAction():
          context.push(AppRoutes.childEyeRest);
      }
    });

    // Bước 12: nhắc ngồi xa / đi ngủ khi trẻ đang mở app
    ref.listen(eyeGuardProvider.select((s) => s.reminderCount), (previous, next) {
      final kind = ref.read(eyeGuardProvider).lastReminder;
      if (previous == null || next <= previous || kind == null) return;
      unawaited(_showEyeReminder(context, kind));
    });

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (linked != null) const _CameraIndicator(),
                  _Greeting(childName: linked?.childName),
                  const SizedBox(height: 24),
                  if (linked != null)
                    _LinkedContent(link: linked)
                  else
                    const _NotLinkedContent(),
                  const SizedBox(height: 32),
                  OutlinedButton.icon(
                    onPressed: () {
                      // Rời chế độ Trẻ em -> tắt dịch vụ bảo vệ và tác vụ nền song song, không bắt
                      // người dùng chờ (Bước 14 sẽ yêu cầu mã PIN phụ huynh)
                      unawaited(
                        ref
                            .read(childProtectionServiceProvider)
                            .deactivate()
                            .catchError((Object e) => debugPrint('Chưa tắt được chế độ bảo vệ: $e')),
                      );
                      ref.read(appModeControllerProvider.notifier).reset();
                    },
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

Future<void> _askForMoreTime(
  BuildContext context,
  LinkedChild link, {
  String? packageName,
  String? appName,
}) async {
  final sent = await showExtraTimeSheet(context, link: link, packageName: packageName, appName: appName);
  if (sent && context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Đã gửi bố mẹ. Con chờ bố mẹ trả lời nhé!')));
  }
}

Future<void> _showEyeReminder(BuildContext context, EyeReminderKind kind) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    icon: Icon(kind == EyeReminderKind.tooClose ? Icons.visibility_rounded : Icons.bedtime_rounded, size: 48),
    title: Text(kind == EyeReminderKind.tooClose ? 'Con ngồi xa màn hình một chút nhé!' : 'Mắt con mỏi rồi'),
    content: Text(
      kind == EyeReminderKind.tooClose
          ? 'Giữ máy cách mắt khoảng 30 cm (một gang tay rưỡi) để mắt không bị mỏi.'
          : 'Đã khuya rồi, con cất máy và đi ngủ thôi. Chúc con ngủ ngon!',
    ),
    actions: [FilledButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Con biết rồi'))],
  ),
);

/// Biểu tượng camera đang bật (Bước 12) - trẻ luôn biết khi nào camera hoạt động.
class _CameraIndicator extends ConsumerWidget {
  const _CameraIndicator();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(eyeGuardProvider);
    if (!status.running) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final active = status.cameraActive;
    return Align(
      alignment: Alignment.centerRight,
      child: Semantics(
        liveRegion: true,
        label: active ? 'Camera đang đo khoảng cách' : 'Bảo vệ mắt đang bật',
        child: Chip(
          avatar: Icon(
            active ? Icons.photo_camera_front_rounded : Icons.remove_red_eye_outlined,
            color: active ? scheme.onErrorContainer : scheme.onSecondaryContainer,
          ),
          label: Text(active ? 'Camera đang bật' : 'Bảo vệ mắt'),
          backgroundColor: active ? scheme.errorContainer : scheme.secondaryContainer,
          labelStyle: TextStyle(color: active ? scheme.onErrorContainer : scheme.onSecondaryContainer),
        ),
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.childName});

  final String? childName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final name = childName;

    return Column(
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(color: scheme.primaryContainer, shape: BoxShape.circle),
          child: Icon(Icons.emoji_emotions_rounded, size: 84, color: scheme.onPrimaryContainer),
        ),
        const SizedBox(height: 16),
        Text(
          name == null || name.isEmpty ? 'Xin chào!' : 'Xin chào, $name!',
          style: theme.textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: scheme.primary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Máy này đang ở chế độ Trẻ em.',
          style: theme.textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _LinkedContent extends ConsumerWidget {
  const _LinkedContent({required this.link});

  final LinkedChild link;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final granted = ref.watch(usagePermissionProvider).value;
    final allowance = ref.watch(todayAllowanceProvider);
    final requests = ref.watch(childGuardStateProvider).value?.requests ?? const [];
    final checklist = ref.watch(protectionChecklistProvider).value;
    final eye = ref.watch(eyeGuardProvider);
    final window = allowance.activeWindow;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (window != null) ...[
          _ScheduleBanner(window: window),
          const SizedBox(height: 16),
        ],
        if (granted == true)
          TodayUsageCard(
            usage: ref.watch(todayUsageProvider).value,
            dailyLimit: allowance.limit,
            extraMinutes: allowance.extraMinutes,
          )
        else if (granted == false)
          const _SetupNeededCard(),
        if (granted == true && allowance.limit != null) ...[
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            onPressed: () => _askForMoreTime(context, link),
            icon: const Icon(Icons.more_time_rounded),
            label: const Text('Xin thêm thời gian'),
          ),
        ],
        if (requests.isNotEmpty) ...[
          const SizedBox(height: 16),
          TodayRequestsList(requests: requests),
        ],
        if (granted == true && checklist != null && !checklist.canLockApps) ...[
          const SizedBox(height: 16),
          _ActionCard(
            icon: Icons.lock_clock_rounded,
            text: 'Bật “Khóa ứng dụng khi hết giờ” để luật của bố mẹ được áp dụng.',
            actionLabel: 'Thiết lập',
            onAction: () => context.push(AppRoutes.childSetup),
          ),
        ],
        if (eye.enabledByParent && (!eye.calibrated || eye.problem != null)) ...[
          const SizedBox(height: 16),
          _ActionCard(
            icon: Icons.remove_red_eye_rounded,
            text: eye.problem ?? 'Bố mẹ đã bật “Bảo vệ mắt”. Con đo khoảng cách một lần nhé (mất 1 phút).',
            actionLabel: 'Bắt đầu',
            onAction: () => context.push(AppRoutes.childEyeGuard),
          ),
        ],
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () => context.push(AppRoutes.childEyeRest),
          icon: const Icon(Icons.visibility_rounded),
          label: const Text('Nghỉ mắt 20 giây'),
        ),
        const SizedBox(height: 16),
        _InfoCard(
          icon: Icons.verified_user_rounded,
          text: link.childName.isEmpty
              ? 'Máy này đã được liên kết với bố mẹ.'
              : 'Máy này đã được liên kết với hồ sơ của ${link.childName}.',
        ),
      ],
    );
  }
}

class _ScheduleBanner extends StatelessWidget {
  const _ScheduleBanner({required this.window});

  final ScheduleWindow window;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final sleep = window.type == ScheduleType.sleep;
    final end = window.endAfter(DateTime.now());
    return Card(
      color: scheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(sleep ? Icons.bedtime_rounded : Icons.menu_book_rounded, size: 40, color: scheme.onTertiaryContainer),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                '${sleep ? 'Đang là giờ ngủ' : 'Đang là giờ học'} (đến ${minuteOfDayText(end.hour * 60 + end.minute)}). '
                'Con chỉ dùng được các ứng dụng bố mẹ cho phép.',
                style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onTertiaryContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.icon, required this.text, required this.actionLabel, required this.onAction});

  final IconData icon;
  final String text;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      color: scheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, size: 32, color: scheme.primary),
                const SizedBox(width: 12),
                Expanded(child: Text(text, style: theme.textTheme.bodyLarge)),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonal(onPressed: onAction, child: Text(actionLabel)),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetupNeededCard extends StatelessWidget {
  const _SetupNeededCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      color: scheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.settings_suggest_rounded, size: 40, color: scheme.onTertiaryContainer),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    'Còn 1 bước nữa: bật quyền để bố mẹ biết con dùng máy bao lâu.',
                    style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onTertiaryContainer),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => context.push(AppRoutes.childSetup),
              icon: const Icon(Icons.arrow_forward_rounded),
              label: const Text('Thiết lập ngay'),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotLinkedContent extends StatelessWidget {
  const _NotLinkedContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _InfoCard(
          icon: Icons.qr_code_scanner_rounded,
          text: 'Nhờ bố mẹ mở hồ sơ của con, bấm “Liên kết máy mới”, rồi quét mã QR hiện ra.',
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => context.push(AppRoutes.childPair),
          icon: const Icon(Icons.qr_code_scanner_rounded),
          label: const Text('Quét mã QR liên kết'),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      color: scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(icon, size: 40, color: scheme.onSecondaryContainer),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                text,
                style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSecondaryContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
