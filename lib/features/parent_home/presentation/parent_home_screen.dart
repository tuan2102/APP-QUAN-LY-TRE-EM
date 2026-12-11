import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/router/app_routes.dart';
import '../../../shared/widgets/error_card.dart';
import '../../../shared/widgets/profile_avatar.dart';
import '../../app_mode/presentation/app_mode_controller.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../children/data/child_repository.dart';
import '../../children/domain/child_profile.dart';

/// Trang chính chế độ Phụ huynh: lời chào, danh sách hồ sơ các con, thêm hồ sơ, đăng xuất.
class ParentHomeScreen extends ConsumerWidget {
  const ParentHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final user = ref.watch(currentParentUserProvider);
    final greetingName = user?.displayName ?? user?.email ?? 'Phụ huynh';
    final childrenAsync = ref.watch(childrenListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý trẻ em'),
        actions: [
          IconButton(
            tooltip: 'Hồ sơ của tôi',
            onPressed: () => context.push(AppRoutes.profile),
            icon: const Icon(Icons.account_circle_outlined),
          ),
          IconButton(
            tooltip: 'Đổi chế độ (tạm thời)',
            onPressed: () => ref.read(appModeControllerProvider.notifier).reset(),
            icon: const Icon(Icons.swap_horiz_rounded),
          ),
          IconButton(
            tooltip: 'Đăng xuất',
            onPressed: () => _confirmSignOut(context, ref),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.childAdd),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Thêm hồ sơ'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
          children: [
            Card(
              color: scheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: scheme.primary,
                      foregroundColor: scheme.onPrimary,
                      child: const Icon(Icons.family_restroom_rounded),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Xin chào, $greetingName',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: scheme.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Chọn hồ sơ của con để xem thống kê và liên kết thiết bị.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onPrimaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            childrenAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => ErrorCard(
                title: 'Không tải được danh sách hồ sơ',
                message: error is DataFailure ? error.message : mapDataError(error).message,
                onRetry: () => ref.invalidate(childrenListProvider),
              ),
              data: (children) {
                if (children.isEmpty) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Icon(Icons.child_care_rounded, size: 56, color: scheme.primary),
                          const SizedBox(height: 12),
                          Text(
                            'Chưa có hồ sơ nào',
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tạo hồ sơ cho từng con để đặt giới hạn thời gian, xem thống kê và liên kết máy của con.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: () => context.push(AppRoutes.childAdd),
                            icon: const Icon(Icons.add_rounded),
                            label: const Text('Thêm hồ sơ'),
                          ),
                          const SizedBox(height: 8),
                          TextButton.icon(
                            onPressed: () => context.push(AppRoutes.joinFamily),
                            icon: const Icon(Icons.group_add_outlined),
                            label: const Text('Tôi có mã mời của phụ huynh khác'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Hồ sơ của con',
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '${children.length} hồ sơ',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (final child in children) ...[
                      _ChildCard(
                        child: child,
                        role: child.roleOf(user?.uid),
                        onTap: () => context.push(AppRoutes.childDetailPath(child.id)),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            Text(
              'Thông tin của con chỉ hiển thị với phụ huynh đã liên kết. Bạn có thể xóa hồ sơ và toàn bộ dữ liệu của con bất cứ lúc nào.',
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Đăng xuất?'),
        content: const Text('Bạn sẽ cần đăng nhập lại để xem thông tin và quản lý thiết bị của con.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(authRepositoryProvider).signOut();
    }
  }
}

class _ChildCard extends StatelessWidget {
  const _ChildCard({required this.child, required this.role, required this.onTap});

  final ChildProfile child;
  final ParentRole? role;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              ProfileAvatar(name: child.name, photoUrl: child.photoUrl, size: 56),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      child.name,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${childAgeText(child.birthDate)} · ${child.gender.label}',
                      style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    if (role != null && role != ParentRole.owner)
                      Text(
                        'Cùng quản lý · ${role!.label}',
                        style: theme.textTheme.bodySmall?.copyWith(color: scheme.primary),
                      ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
