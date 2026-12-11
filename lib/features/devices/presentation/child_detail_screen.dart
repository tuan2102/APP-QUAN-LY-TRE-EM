import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/router/app_routes.dart';
import '../../../shared/widgets/error_card.dart';
import '../../../shared/widgets/profile_avatar.dart';
import '../../alerts/data/alerts_repository.dart';
import '../../apps/data/managed_apps_repository.dart';
import '../../apps/domain/managed_app.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../children/data/child_repository.dart';
import '../../children/domain/child_profile.dart';
import '../../rules/data/extra_time_repository.dart';
import '../data/device_repository.dart';
import '../domain/pairing_code.dart';

/// Màn hình chi tiết 1 hồ sơ trẻ: thông tin, nút xem thống kê, danh sách máy đã liên kết.
class ChildDetailScreen extends ConsumerWidget {
  const ChildDetailScreen({super.key, required this.childId});

  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final childAsync = ref.watch(childDetailProvider(childId));
    final devicesAsync = ref.watch(childDevicesProvider(childId));
    final me = ref.watch(currentParentUserProvider)?.uid;
    final role = childAsync.value?.roleOf(me);
    final canEdit = childAsync.value?.canEditRules(me) ?? false;

    ref.listen(childDetailProvider(childId), (_, next) {
      if (next.hasValue && next.value == null && context.mounted) {
        context.go(AppRoutes.parentHome);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(childAsync.value?.name ?? 'Hồ sơ trẻ'),
        actions: [
          if (childAsync.value != null && canEdit)
            IconButton(
              tooltip: 'Sửa hồ sơ',
              onPressed: () => context.push(AppRoutes.childEditPath(childId)),
              icon: const Icon(Icons.edit_rounded),
            ),
        ],
      ),
      body: childAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ErrorCard(
              title: 'Không mở được hồ sơ',
              message: error is DataFailure ? error.message : mapDataError(error).message,
              onRetry: () => ref.invalidate(childDetailProvider(childId)),
            ),
          ),
        ),
        data: (child) {
          if (child == null) return const SizedBox.shrink();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      ProfileAvatar(name: child.name, photoUrl: child.photoUrl, size: 64),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              child.name,
                              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${childAgeText(child.birthDate)} · ${child.gender.label}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              'Sinh ngày ${formatVietnameseDate(child.birthDate)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            if (role != null) ...[
                              const SizedBox(height: 6),
                              Chip(
                                visualDensity: VisualDensity.compact,
                                avatar: Icon(
                                  switch (role) {
                                    ParentRole.owner => Icons.star_rounded,
                                    ParentRole.editor => Icons.edit_note_rounded,
                                    ParentRole.viewer => Icons.visibility_outlined,
                                  },
                                  size: 16,
                                ),
                                label: Text('Bạn: ${role.label}'),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Theo dõi & quản lý',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              _ManageTiles(childId: childId),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Thiết bị của con',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  if (canEdit)
                    TextButton.icon(
                      onPressed: () => context.push(AppRoutes.parentPairingPath(childId)),
                      icon: const Icon(Icons.qr_code_2_rounded),
                      label: const Text('Liên kết máy mới'),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              devicesAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (error, _) => ErrorCard(
                  message: error is DataFailure ? error.message : mapDataError(error).message,
                  onRetry: () => ref.invalidate(childDevicesProvider(childId)),
                ),
                data: (devices) {
                  if (devices.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Icon(Icons.smartphone_rounded, size: 48, color: scheme.primary),
                            const SizedBox(height: 12),
                            Text(
                              'Chưa có máy nào được liên kết',
                              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Bấm “Liên kết máy mới”, rồi dùng máy của con quét mã QR hiện ra.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            if (canEdit) ...[
                              const SizedBox(height: 16),
                              FilledButton.icon(
                                onPressed: () => context.push(AppRoutes.parentPairingPath(childId)),
                                icon: const Icon(Icons.qr_code_2_rounded),
                                label: const Text('Liên kết máy mới'),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }
                  return Column(
                    children: [
                      for (final device in devices) ...[
                        _DeviceCard(
                          device: device,
                          canEdit: canEdit,
                          onRename: () => _renameDevice(context, ref, device),
                          onUnlink: () => _unlinkDevice(context, ref, device),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _renameDevice(BuildContext context, WidgetRef ref, ChildDevice device) async {
    final controller = TextEditingController(text: device.name);
    String? error;
    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Đổi tên thiết bị'),
          content: TextField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: 'Tên thiết bị',
              helperText: 'Ví dụ: Điện thoại của Bin',
              errorText: error,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () {
                final text = controller.text.trim();
                if (text.isEmpty || text.length > 40) {
                  setDialogState(() => error = 'Tên từ 1 đến 40 ký tự');
                } else {
                  Navigator.of(dialogContext).pop(text);
                }
              },
              child: const Text('Lưu'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (newName == null || !context.mounted) return;
    try {
      await ref.read(deviceRepositoryProvider).renameDevice(
        childId: childId,
        deviceId: device.id,
        newName: newName,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã đổi tên thiết bị')),
        );
      }
    } on DataFailure catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  Future<void> _unlinkDevice(BuildContext context, WidgetRef ref, ChildDevice device) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Gỡ liên kết ${device.name}?'),
        content: const Text(
          'Máy này sẽ không nhận luật của bạn và không gửi dữ liệu nữa. Muốn quản lý lại, bạn cần liên kết lại bằng mã QR.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Gỡ liên kết'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(deviceRepositoryProvider).unlinkDevice(
        childId: childId,
        deviceId: device.id,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã gỡ liên kết thiết bị')),
        );
      }
    } on DataFailure catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }
}

class _DeviceCard extends StatelessWidget {
  const _DeviceCard({
    required this.device,
    required this.canEdit,
    required this.onRename,
    required this.onUnlink,
  });

  final ChildDevice device;
  final bool canEdit;
  final VoidCallback onRename;
  final VoidCallback onUnlink;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: scheme.secondaryContainer,
              foregroundColor: scheme.onSecondaryContainer,
              child: const Icon(Icons.phone_android_rounded),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    device.name,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${device.model} · Android ${device.androidVersion}',
                    style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        lastSeenText(device.lastOnlineAt),
                        style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                      if (device.batteryPercent != null) ...[
                        const SizedBox(width: 12),
                        Icon(
                          device.batteryPercent! <= 15
                              ? Icons.battery_alert_rounded
                              : Icons.battery_full_rounded,
                          size: 16,
                          color: device.batteryPercent! <= 15 ? scheme.error : scheme.primary,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '${device.batteryPercent}%',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            if (canEdit)
              PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'rename') onRename();
                if (value == 'unlink') onUnlink();
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'rename', child: Text('Đổi tên')),
                PopupMenuItem(value: 'unlink', child: Text('Gỡ liên kết')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Các mục quản lý của 1 hồ sơ trẻ, kèm số đếm việc cần làm (yêu cầu chờ, cảnh báo mới, app chờ duyệt).
class _ManageTiles extends ConsumerWidget {
  const _ManageTiles({required this.childId});

  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = formatIsoDate(DateTime.now());
    final pendingRequests =
        ref.watch(pendingRequestsProvider(childId)).value?.where((r) => r.date == today).length ?? 0;
    final unreadAlerts = ref.watch(unreadAlertsProvider(childId)).value?.length ?? 0;
    final pendingApps = ref
            .watch(managedAppsProvider(childId))
            .value
            ?.where((a) => a.status == AppStatus.pending && !a.uninstalled)
            .length ??
        0;

    Widget tile(IconData icon, String title, String subtitle, String path, {int badge = 0}) {
      final scheme = Theme.of(context).colorScheme;
      return ListTile(
        leading: CircleAvatar(
          backgroundColor: scheme.primaryContainer,
          foregroundColor: scheme.onPrimaryContainer,
          child: Icon(icon),
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (badge > 0) Badge(label: Text('$badge'), backgroundColor: scheme.error),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
        onTap: () => context.push(path),
      );
    }

    return Card(
      child: Column(
        children: [
          tile(Icons.insights_rounded, 'Thống kê sử dụng', 'Thời gian dùng, app dùng nhiều, lịch sử mở app',
              AppRoutes.childStatsPath(childId)),
          const Divider(height: 1),
          tile(Icons.hourglass_bottom_rounded, 'Giới hạn & lịch', 'Giới hạn mỗi ngày, giờ ngủ/học, nghỉ giải lao',
              AppRoutes.childRulesPath(childId)),
          const Divider(height: 1),
          tile(Icons.apps_rounded, 'Ứng dụng', 'Chặn app, luôn được phép, giới hạn từng app',
              AppRoutes.childAppsPath(childId), badge: pendingApps),
          const Divider(height: 1),
          tile(Icons.more_time_rounded, 'Xin thêm thời gian', 'Đồng ý / từ chối yêu cầu của con',
              AppRoutes.childRequestsPath(childId), badge: pendingRequests),
          const Divider(height: 1),
          tile(Icons.notifications_active_rounded, 'Cảnh báo', 'Cố mở app bị chặn, app mới cài',
              AppRoutes.childAlertsPath(childId), badge: unreadAlerts),
          const Divider(height: 1),
          tile(Icons.diversity_3_rounded, 'Phụ huynh', 'Mời bố/mẹ/ông bà cùng quản lý, phân quyền',
              AppRoutes.childParentsPath(childId)),
        ],
      ),
    );
  }
}
