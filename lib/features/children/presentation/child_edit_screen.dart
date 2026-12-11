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
import '../data/child_repository.dart';
import '../domain/child_profile.dart';
import '../domain/child_profile_validator.dart';

/// Màn hình Thêm mới (childId == null) hoặc Chỉnh sửa / Xóa hồ sơ trẻ.
class ChildEditScreen extends ConsumerStatefulWidget {
  const ChildEditScreen({super.key, this.childId});

  final String? childId;

  @override
  ConsumerState<ChildEditScreen> createState() => _ChildEditScreenState();
}

class _ChildEditScreenState extends ConsumerState<ChildEditScreen> {
  final _nameController = TextEditingController();
  final _picker = ImagePicker();

  ChildProfile? _existing;
  bool _isInitialLoading = false;
  String? _loadError;

  DateTime? _birthDate;
  Gender? _gender;
  PhotoChange _photoChange = const KeepPhoto();
  Uint8List? _pickedBytes;

  bool _isSaving = false;
  bool _isDeleting = false;
  String? _nameError;
  String? _birthDateError;
  String? _genderError;
  String? _generalError;

  bool get _isEditMode => widget.childId != null;
  bool get _isBusy => _isSaving || _isDeleting;

  @override
  void initState() {
    super.initState();
    if (_isEditMode) {
      _loadExisting();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadExisting() async {
    setState(() {
      _isInitialLoading = true;
      _loadError = null;
    });
    try {
      final child = await ref.read(childRepositoryProvider).getChild(widget.childId!);
      if (!mounted) return;
      setState(() {
        _existing = child;
        _nameController.text = child.name;
        _birthDate = child.birthDate;
        _gender = child.gender;
        _isInitialLoading = false;
      });
    } on DataFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _isInitialLoading = false;
        _loadError = e.message;
      });
    }
  }

  Future<void> _pickPhoto() async {
    if (_isBusy) return;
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

  void _removePhoto() {
    setState(() {
      _pickedBytes = null;
      _photoChange = const RemovePhoto();
    });
  }

  Future<void> _pickBirthDate() async {
    if (_isBusy) return;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final firstDate = ChildProfileValidator.earliestBirthDate(today);
    final initial = _birthDate ?? DateTime(today.year - 8, today.month, today.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(firstDate) ? firstDate : initial,
      firstDate: firstDate,
      lastDate: today,
      helpText: 'Chọn ngày sinh của con',
      cancelText: 'Hủy',
      confirmText: 'Chọn',
    );
    if (picked != null && mounted) {
      setState(() {
        _birthDate = picked;
        _birthDateError = null;
      });
    }
  }

  Future<void> _save() async {
    if (_isBusy) return;
    final normalizedName = ChildProfileValidator.normalizeName(_nameController.text);
    final nameErr = ChildProfileValidator.validateName(normalizedName);
    final dateErr = ChildProfileValidator.validateBirthDate(_birthDate, DateTime.now());
    final genderErr = ChildProfileValidator.validateGender(_gender);

    if (nameErr != null || dateErr != null || genderErr != null) {
      setState(() {
        _nameError = nameErr;
        _birthDateError = dateErr;
        _genderError = genderErr;
        _generalError = null;
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _nameError = null;
      _birthDateError = null;
      _genderError = null;
      _generalError = null;
    });

    try {
      final result = await ref.read(childRepositoryProvider).saveChild(
        existing: _existing,
        input: ChildProfileInput(
          name: normalizedName,
          birthDate: _birthDate!,
          gender: _gender!,
        ),
        photo: _photoChange,
      );
      if (!mounted) return;

      if (result.photoError != null) {
        await showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Đã lưu hồ sơ'),
            content: const Text(
              'Hồ sơ đã được lưu nhưng ảnh chưa tải lên được. Bạn có thể mở hồ sơ để chọn lại ảnh sau.',
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
      if (!mounted) return;
      context.pop();
    } on DataFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _generalError = e.message;
      });
    }
  }

  Future<void> _confirmDelete() async {
    final existing = _existing;
    if (existing == null || _isBusy) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Xóa hồ sơ của ${existing.name}?'),
        content: const Text(
          'Toàn bộ dữ liệu của con (ảnh, thống kê, luật, nhiệm vụ, vị trí…) sẽ bị xóa vĩnh viễn và không thể khôi phục. Cần có kết nối mạng.',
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
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _isDeleting = true;
      _generalError = null;
    });

    try {
      await ref.read(childRepositoryProvider).deleteChild(existing);
      if (!mounted) return;
      context.go(AppRoutes.parentHome);
    } on DataFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _isDeleting = false;
        _generalError = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final currentUid = ref.watch(currentParentUserProvider)?.uid;
    final canDelete = _existing != null && _existing!.isOwnedBy(currentUid);

    final showCurrentUrl =
        _photoChange is KeepPhoto ? _existing?.photoUrl : null;
    final hasAnyPhoto = _pickedBytes != null ||
        (_photoChange is KeepPhoto && (_existing?.photoUrl?.isNotEmpty ?? false));

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Sửa hồ sơ' : 'Thêm hồ sơ trẻ'),
      ),
      body: SafeArea(
        child: _isInitialLoading
            ? const Center(child: CircularProgressIndicator())
            : _loadError != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: ErrorCard(
                        title: 'Không mở được hồ sơ',
                        message: _loadError!,
                        onRetry: _loadExisting,
                      ),
                    ),
                  )
                : SingleChildScrollView(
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
                              child: Column(
                                children: [
                                  InkWell(
                                    onTap: _isBusy ? null : _pickPhoto,
                                    customBorder: const CircleBorder(),
                                    child: ProfileAvatar(
                                      name: _nameController.text.isEmpty
                                          ? 'B'
                                          : _nameController.text,
                                      photoUrl: showCurrentUrl,
                                      memoryBytes: _pickedBytes,
                                      size: 96,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    children: [
                                      TextButton.icon(
                                        onPressed: _isBusy ? null : _pickPhoto,
                                        icon: const Icon(Icons.photo_camera_outlined),
                                        label: Text(hasAnyPhoto ? 'Đổi ảnh' : 'Chọn ảnh'),
                                      ),
                                      if (hasAnyPhoto)
                                        TextButton(
                                          onPressed: _isBusy ? null : _removePhoto,
                                          child: const Text('Xóa ảnh'),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _nameController,
                              enabled: !_isBusy,
                              textCapitalization: TextCapitalization.words,
                              onChanged: (_) {
                                setState(() {
                                  _nameError = null;
                                  _generalError = null;
                                });
                              },
                              decoration: InputDecoration(
                                labelText: 'Tên của con',
                                helperText: 'Tên hoặc tên ở nhà, ví dụ: Bin',
                                prefixIcon: const Icon(Icons.face_rounded),
                                errorText: _nameError,
                              ),
                            ),
                            const SizedBox(height: 16),
                            InkWell(
                              onTap: _isBusy ? null : _pickBirthDate,
                              borderRadius: BorderRadius.circular(12),
                              child: InputDecorator(
                                decoration: InputDecoration(
                                  labelText: 'Ngày sinh',
                                  prefixIcon: const Icon(Icons.cake_outlined),
                                  errorText: _birthDateError,
                                  helperText: _birthDate != null
                                      ? 'Hiện ${childAgeText(_birthDate!)}'
                                      : null,
                                ),
                                child: Text(
                                  _birthDate != null
                                      ? formatVietnameseDate(_birthDate!)
                                      : 'Chọn ngày sinh',
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    color: _birthDate != null
                                        ? scheme.onSurface
                                        : scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text('Giới tính', style: theme.textTheme.titleSmall),
                            const SizedBox(height: 8),
                            SegmentedButton<Gender>(
                              segments: Gender.values
                                  .map(
                                    (g) => ButtonSegment<Gender>(
                                      value: g,
                                      label: Text(g.label),
                                    ),
                                  )
                                  .toList(),
                              selected: _gender == null ? <Gender>{} : {_gender!},
                              emptySelectionAllowed: true,
                              onSelectionChanged: _isBusy
                                  ? null
                                  : (selection) {
                                      setState(() {
                                        _gender = selection.firstOrNull;
                                        _genderError = null;
                                      });
                                    },
                            ),
                            if (_genderError != null) ...[
                              const SizedBox(height: 6),
                              Text(
                                _genderError!,
                                style: theme.textTheme.bodySmall?.copyWith(color: scheme.error),
                              ),
                            ],
                            const SizedBox(height: 20),
                            Text(
                              'Ảnh và thông tin của con được lưu trên Firebase và chỉ phụ huynh đã liên kết mới xem được (theo Nghị định 13/2023/NĐ-CP).',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 24),
                            FilledButton(
                              onPressed: _isBusy ? null : _save,
                              child: _isSaving
                                  ? const SizedBox(
                                      height: 22,
                                      width: 22,
                                      child: CircularProgressIndicator(strokeWidth: 2.5),
                                    )
                                  : Text(_isEditMode ? 'Lưu thay đổi' : 'Tạo hồ sơ'),
                            ),
                            if (canDelete) ...[
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                onPressed: _isBusy ? null : _confirmDelete,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: scheme.error,
                                  side: BorderSide(color: scheme.error),
                                ),
                                icon: _isDeleting
                                    ? const SizedBox(
                                        height: 18,
                                        width: 18,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      )
                                    : const Icon(Icons.delete_outline_rounded),
                                label: const Text('Xóa hồ sơ'),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
      ),
    );
  }
}
