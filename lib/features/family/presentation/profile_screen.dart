import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/router/app_routes.dart';
import '../../../shared/widgets/error_card.dart';
import '../../../shared/widgets/profile_avatar.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../children/domain/child_profile.dart';
import '../data/profile_repository.dart';

/// Bước 8: hồ sơ cá nhân phụ huynh - tên, ảnh, SĐT, đổi mật khẩu, nhập mã mời.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentParentUserProvider);
    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final profileAsync = ref.watch(parentProfileProvider(user.uid));
    return Scaffold(
      appBar: AppBar(title: const Text('Hồ sơ của tôi')),
      body: SafeArea(
        child: profileAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ErrorCard(
                title: 'Không tải được hồ sơ',
                message: mapDataError(error).message,
                onRetry: () => ref.invalidate(parentProfileProvider(user.uid)),
              ),
            ),
          ),
          data: (profile) => _ProfileForm(
            // Dựng lại form khi tải xong lần đầu, không dựng lại mỗi lần lưu
            key: ValueKey(user.uid),
            profile: profile ?? ParentProfile(uid: user.uid, email: user.email, fullName: user.displayName),
          ),
        ),
      ),
    );
  }
}

class _ProfileForm extends ConsumerStatefulWidget {
  const _ProfileForm({super.key, required this.profile});

  final ParentProfile profile;

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  late final _nameController = TextEditingController(text: widget.profile.fullName ?? '');
  late final _phoneController = TextEditingController(text: widget.profile.phone ?? '');
  final _picker = ImagePicker();

  PhotoChange _photoChange = const KeepPhoto();
  Uint8List? _pickedBytes;
  bool _isSaving = false;
  String? _nameError;
  String? _phoneError;
  String? _generalError;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    if (_isSaving) return;
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() {
      _pickedBytes = bytes;
      _photoChange = ReplacePhoto(bytes);
    });
  }

  void _removePhoto() => setState(() {
    _pickedBytes = null;
    _photoChange = const RemovePhoto();
  });

  Future<void> _save() async {
    if (_isSaving) return;
    final nameErr = ProfileValidator.validateName(_nameController.text);
    final phoneErr = ProfileValidator.validatePhone(_phoneController.text);
    setState(() {
      _nameError = nameErr;
      _phoneError = phoneErr;
      _generalError = null;
    });
    if (nameErr != null || phoneErr != null) return;

    setState(() => _isSaving = true);
    try {
      await ref.read(profileRepositoryProvider).saveProfile(
        current: widget.profile,
        fullName: _nameController.text,
        phone: _phoneController.text,
        photo: _photoChange,
      );
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _photoChange = const KeepPhoto();
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã lưu hồ sơ')));
    } on DataFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _generalError = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // Ảnh mới nhất từ Firestore (sau khi lưu) nếu chưa chọn ảnh khác
    final latest = ref.watch(parentProfileProvider(widget.profile.uid)).value ?? widget.profile;
    final showUrl = _photoChange is KeepPhoto ? latest.photoUrl : null;
    final hasPhoto = _pickedBytes != null || (_photoChange is KeepPhoto && latest.photoUrl != null);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_generalError != null) ...[
                ErrorCard(message: _generalError!),
                const SizedBox(height: 16),
              ],
              Center(
                child: InkWell(
                  onTap: _isSaving ? null : _pickPhoto,
                  customBorder: const CircleBorder(),
                  child: ProfileAvatar(
                    name: _nameController.text.isEmpty ? latest.displayName : _nameController.text,
                    photoUrl: showUrl,
                    memoryBytes: _pickedBytes,
                    size: 96,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                children: [
                  TextButton.icon(
                    onPressed: _isSaving ? null : _pickPhoto,
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: Text(hasPhoto ? 'Đổi ảnh' : 'Chọn ảnh'),
                  ),
                  if (hasPhoto)
                    TextButton(onPressed: _isSaving ? null : _removePhoto, child: const Text('Xóa ảnh')),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nameController,
                enabled: !_isSaving,
                textCapitalization: TextCapitalization.words,
                maxLength: ProfileValidator.nameMaxLength,
                onChanged: (_) => setState(() => _nameError = null),
                decoration: InputDecoration(
                  labelText: 'Họ tên',
                  prefixIcon: const Icon(Icons.badge_outlined),
                  errorText: _nameError,
                  counterText: '',
                ),
              ),
              const SizedBox(height: 16),
              InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Email đăng nhập',
                  prefixIcon: Icon(Icons.email_outlined),
                  enabled: false,
                ),
                child: Text(latest.email, style: theme.textTheme.bodyLarge),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _phoneController,
                enabled: !_isSaving,
                keyboardType: TextInputType.phone,
                onChanged: (_) => setState(() => _phoneError = null),
                decoration: InputDecoration(
                  labelText: 'Số điện thoại (không bắt buộc)',
                  prefixIcon: const Icon(Icons.phone_outlined),
                  errorText: _phoneError,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                    : const Text('Lưu thay đổi'),
              ),
              const SizedBox(height: 28),
              Text('Bảo mật & gia đình', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.lock_reset_rounded),
                      title: const Text('Đổi mật khẩu'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => showDialog<void>(
                        context: context,
                        builder: (_) => const _ChangePasswordDialog(),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.group_add_outlined),
                      title: const Text('Nhập mã mời phụ huynh'),
                      subtitle: const Text('Cùng quản lý con với phụ huynh khác'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push(AppRoutes.joinFamily),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Thông tin của bạn chỉ hiển thị cho các phụ huynh cùng quản lý con (Nghị định 13/2023/NĐ-CP).',
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChangePasswordDialog extends ConsumerStatefulWidget {
  const _ChangePasswordDialog();

  @override
  ConsumerState<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends ConsumerState<_ChangePasswordDialog> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    if (_current.text.isEmpty) {
      setState(() => _error = 'Nhập mật khẩu hiện tại');
      return;
    }
    final err = ProfileValidator.validateNewPassword(_next.text, _confirm.text);
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(profileRepositoryProvider).changePassword(
        currentPassword: _current.text,
        newPassword: _next.text,
      );
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(const SnackBar(content: Text('Đã đổi mật khẩu')));
    } on AuthFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e.type == AuthErrorType.invalidCredentials ? 'Mật khẩu hiện tại không đúng.' : e.message;
      });
    } on DataFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    InputDecoration decoration(String label) => InputDecoration(
      labelText: label,
      suffixIcon: IconButton(
        tooltip: _obscure ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
        onPressed: () => setState(() => _obscure = !_obscure),
        icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
      ),
    );

    return AlertDialog(
      title: const Text('Đổi mật khẩu'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: _current, obscureText: _obscure, decoration: decoration('Mật khẩu hiện tại')),
            const SizedBox(height: 12),
            TextField(controller: _next, obscureText: _obscure, decoration: decoration('Mật khẩu mới')),
            const SizedBox(height: 12),
            TextField(controller: _confirm, obscureText: _obscure, decoration: decoration('Nhập lại mật khẩu mới')),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.of(context).pop(), child: const Text('Hủy')),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: _busy
              ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Đổi mật khẩu'),
        ),
      ],
    );
  }
}
