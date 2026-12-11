import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/router/app_routes.dart';
import '../../../shared/widgets/error_card.dart';
import '../../../shared/widgets/profile_avatar.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../children/data/child_repository.dart';
import '../../children/domain/child_profile.dart';
import '../../devices/domain/pairing_code.dart';
import '../data/family_repository.dart';

/// Bước 8: danh sách phụ huynh cùng quản lý 1 bé, mời thêm, đổi quyền, xóa / rời.
class ChildParentsScreen extends ConsumerWidget {
  const ChildParentsScreen({super.key, required this.childId});

  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final me = ref.watch(currentParentUserProvider)?.uid;
    final childAsync = ref.watch(childDetailProvider(childId));

    return Scaffold(
      appBar: AppBar(title: const Text('Phụ huynh của con')),
      body: SafeArea(
        child: childAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ErrorCard(
                message: mapDataError(error).message,
                onRetry: () => ref.invalidate(childDetailProvider(childId)),
              ),
            ),
          ),
          data: (child) {
            if (child == null) return const SizedBox.shrink();
            final myRole = child.roleOf(me);
            final isOwner = myRole == ParentRole.owner;
            final members = [
              child.ownerId,
              ...child.parentIds.where((uid) => uid != child.ownerId),
            ];
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  isOwner
                      ? 'Bạn là phụ huynh chính của ${child.name}. Mời thêm bố/mẹ/ông bà để cùng theo dõi.'
                      : 'Bạn đang cùng quản lý ${child.name} với quyền “${myRole?.label ?? '—'}”.',
                  style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                for (final uid in members)
                  Card(
                    child: ListTile(
                      leading: ProfileAvatar(name: child.parentNames[uid] ?? 'P', size: 40),
                      title: Text(
                        '${child.parentNames[uid] ?? 'Phụ huynh'}${uid == me ? ' (bạn)' : ''}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(child.roleOf(uid)?.label ?? ''),
                      trailing: isOwner && uid != child.ownerId
                          ? PopupMenuButton<String>(
                              tooltip: 'Tùy chọn',
                              onSelected: (value) => switch (value) {
                                'editor' => _changeRole(context, ref, uid, ParentRole.editor),
                                'viewer' => _changeRole(context, ref, uid, ParentRole.viewer),
                                _ => _remove(context, ref, child, uid),
                              },
                              itemBuilder: (_) => [
                                if (child.roleOf(uid) != ParentRole.editor)
                                  const PopupMenuItem(value: 'editor', child: Text('Cho phép sửa luật')),
                                if (child.roleOf(uid) != ParentRole.viewer)
                                  const PopupMenuItem(value: 'viewer', child: Text('Chuyển thành chỉ xem')),
                                const PopupMenuItem(value: 'remove', child: Text('Xóa khỏi hồ sơ')),
                              ],
                            )
                          : null,
                    ),
                  ),
                const SizedBox(height: 16),
                Card(
                  color: scheme.surfaceContainerHighest,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Quyền hạn', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        const _RoleLine(icon: Icons.star_rounded, text: 'Phụ huynh chính: toàn quyền, mời/xóa phụ huynh khác, xóa hồ sơ.'),
                        const _RoleLine(icon: Icons.edit_note_rounded, text: 'Được sửa luật: đặt giới hạn, lịch, chặn app, duyệt xin thêm giờ.'),
                        const _RoleLine(icon: Icons.visibility_outlined, text: 'Chỉ xem: xem thống kê, cảnh báo; không thay đổi được gì.'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                if (isOwner)
                  FilledButton.icon(
                    onPressed: () => _invite(context, ref, child),
                    icon: const Icon(Icons.person_add_alt_1_rounded),
                    label: const Text('Mời phụ huynh'),
                  )
                else if (me != null)
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: scheme.error,
                      side: BorderSide(color: scheme.error),
                    ),
                    onPressed: () => _leave(context, ref, child, me),
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Rời khỏi hồ sơ này'),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _showError(BuildContext context, Object e) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mapDataError(e).message)));
  }

  Future<void> _changeRole(BuildContext context, WidgetRef ref, String uid, ParentRole role) async {
    try {
      await ref.read(familyRepositoryProvider).changeRole(childId, uid, role);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Đã đổi quyền thành “${role.label}”')));
      }
    } catch (e) {
      if (context.mounted) _showError(context, e);
    }
  }

  Future<bool> _confirm(BuildContext context, String title, String body, String action) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Hủy')),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(action),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> _remove(BuildContext context, WidgetRef ref, ChildProfile child, String uid) async {
    final name = child.parentNames[uid] ?? 'phụ huynh này';
    if (!await _confirm(context, 'Xóa $name?', '$name sẽ không xem và quản lý ${child.name} được nữa.', 'Xóa')) return;
    try {
      await ref.read(familyRepositoryProvider).removeParent(childId, uid);
    } catch (e) {
      if (context.mounted) _showError(context, e);
    }
  }

  Future<void> _leave(BuildContext context, WidgetRef ref, ChildProfile child, String me) async {
    if (!await _confirm(
      context,
      'Rời khỏi hồ sơ của ${child.name}?',
      'Bạn sẽ không xem thống kê và cảnh báo của con nữa. Muốn quay lại cần mã mời mới.',
      'Rời khỏi',
    )) {
      return;
    }
    try {
      await ref.read(familyRepositoryProvider).removeParent(childId, me);
      if (context.mounted) context.go(AppRoutes.parentHome);
    } catch (e) {
      if (context.mounted) _showError(context, e);
    }
  }

  Future<void> _invite(BuildContext context, WidgetRef ref, ChildProfile child) async {
    final role = await showModalBottomSheet<ParentRole>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text('Phụ huynh được mời có quyền gì?', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            ),
            ListTile(
              leading: const Icon(Icons.edit_note_rounded),
              title: Text(ParentRole.editor.label),
              subtitle: const Text('Đặt giới hạn, lịch, chặn app, duyệt xin thêm giờ'),
              onTap: () => Navigator.of(sheetContext).pop(ParentRole.editor),
            ),
            ListTile(
              leading: const Icon(Icons.visibility_outlined),
              title: Text(ParentRole.viewer.label),
              subtitle: const Text('Chỉ xem thống kê và cảnh báo'),
              onTap: () => Navigator.of(sheetContext).pop(ParentRole.viewer),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (role == null || !context.mounted) return;

    final String code;
    try {
      code = await ref.read(familyRepositoryProvider).createInvite(child, role);
    } catch (e) {
      if (context.mounted) _showError(context, e);
      return;
    }
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Mã mời phụ huynh'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 200,
                height: 200,
                child: QrImageView(data: InviteCode.toQrContent(code), backgroundColor: Colors.white),
              ),
              const SizedBox(height: 12),
              SelectableText(
                PairingCode.format(code),
                style: Theme.of(dialogContext).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Quyền: ${role.label}. Mã dùng 1 lần, hết hạn sau ${InviteCode.validHours} giờ.\n'
                'Phụ huynh kia đăng nhập app → Hồ sơ của tôi → “Nhập mã mời phụ huynh”.',
                textAlign: TextAlign.center,
                style: Theme.of(dialogContext).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: code));
              if (dialogContext.mounted) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(const SnackBar(content: Text('Đã sao chép mã')));
              }
            },
            icon: const Icon(Icons.copy_rounded),
            label: const Text('Sao chép'),
          ),
          FilledButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('Xong')),
        ],
      ),
    );
  }
}

class _RoleLine extends StatelessWidget {
  const _RoleLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: Theme.of(context).textTheme.bodySmall)),
      ],
    ),
  );
}
