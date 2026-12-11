import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/router/app_routes.dart';
import '../../../shared/widgets/error_card.dart';
import '../../children/domain/child_profile.dart';
import '../data/family_repository.dart';

/// Bước 8: phụ huynh phụ nhập (hoặc quét) mã mời để cùng quản lý con.
class JoinFamilyScreen extends ConsumerStatefulWidget {
  const JoinFamilyScreen({super.key, this.initialCode});

  final String? initialCode;

  @override
  ConsumerState<JoinFamilyScreen> createState() => _JoinFamilyScreenState();
}

class _JoinFamilyScreenState extends ConsumerState<JoinFamilyScreen> {
  late final _codeController = TextEditingController(text: widget.initialCode ?? '');
  InviteInfo? _invite;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (InviteCode.parse(_codeController.text) != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _lookup());
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  String _messageOf(Object e) => switch (e) {
    InviteFailure() => e.message,
    DataFailure() => e.message,
    _ => mapDataError(e).message,
  };

  Future<void> _lookup() async {
    if (_busy) return;
    final code = InviteCode.parse(_codeController.text);
    if (code == null) {
      setState(() => _error = 'Mã mời gồm 8 ký tự (chữ in hoa và số), ví dụ ABCD-2345');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _invite = null;
    });
    try {
      final invite = await ref.read(familyRepositoryProvider).lookupInvite(code);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _invite = invite;
        _error = invite.isUsed
            ? const InviteFailure(InviteError.used).message
            : invite.isExpired
            ? const InviteFailure(InviteError.expired).message
            : null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = _messageOf(e);
      });
    }
  }

  Future<void> _accept() async {
    final invite = _invite;
    if (invite == null || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(familyRepositoryProvider).acceptInvite(invite);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Bạn đã cùng quản lý ${invite.childName}')),
      );
      context.go(AppRoutes.parentHome);
      context.push(AppRoutes.childDetailPath(invite.childId));
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        // Rules từ chối khi đã là thành viên / mã vừa bị dùng
        _error = e is DataFailure && e.type == DataErrorType.permissionDenied
            ? 'Không tham gia được. Có thể bạn đã là phụ huynh của bé, hoặc mã đã được dùng/hết hạn.'
            : _messageOf(e);
      });
    }
  }

  Future<void> _scan() async {
    final raw = await Navigator.of(context).push<String>(
      MaterialPageRoute(fullscreenDialog: true, builder: (_) => const _InviteScannerPage()),
    );
    if (raw == null || !mounted) return;
    final code = InviteCode.parse(raw);
    if (code == null) {
      setState(() => _error = 'Mã QR này không phải mã mời phụ huynh.');
      return;
    }
    _codeController.text = code;
    await _lookup();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final invite = _invite;
    final canAccept = invite != null && !invite.isUsed && !invite.isExpired;

    return Scaffold(
      appBar: AppBar(title: const Text('Nhập mã mời')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.diversity_3_rounded, size: 56, color: scheme.primary),
                  const SizedBox(height: 12),
                  Text(
                    'Cùng quản lý con',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Nhờ phụ huynh chính mở hồ sơ của con → “Phụ huynh” → “Mời phụ huynh”, rồi nhập mã 8 ký tự hoặc quét mã QR.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _codeController,
                    enabled: !_busy,
                    textCapitalization: TextCapitalization.characters,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(letterSpacing: 4),
                    onChanged: (_) => setState(() {
                      _error = null;
                      _invite = null;
                    }),
                    onSubmitted: (_) => _lookup(),
                    decoration: const InputDecoration(labelText: 'Mã mời', hintText: 'ABCD-2345'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _busy ? null : _scan,
                          icon: const Icon(Icons.qr_code_scanner_rounded),
                          label: const Text('Quét QR'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.tonal(
                          onPressed: _busy ? null : _lookup,
                          child: const Text('Kiểm tra mã'),
                        ),
                      ),
                    ],
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    ErrorCard(message: _error!),
                  ],
                  if (invite != null) ...[
                    const SizedBox(height: 20),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              invite.childName,
                              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text('Người mời: ${invite.createdByName}'),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(
                                  invite.role == ParentRole.editor
                                      ? Icons.edit_note_rounded
                                      : Icons.visibility_outlined,
                                  size: 20,
                                  color: scheme.primary,
                                ),
                                const SizedBox(width: 6),
                                Text('Quyền: ${invite.role.label}', style: theme.textTheme.titleSmall),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              invite.role == ParentRole.editor
                                  ? 'Bạn xem được thống kê, đặt giới hạn, duyệt yêu cầu thêm giờ và chặn ứng dụng.'
                                  : 'Bạn xem được thống kê và cảnh báo, nhưng không thay đổi luật.',
                              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                            const SizedBox(height: 16),
                            FilledButton.icon(
                              onPressed: canAccept && !_busy ? _accept : null,
                              icon: _busy
                                  ? const SizedBox(
                                      height: 18,
                                      width: 18,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : const Icon(Icons.check_rounded),
                              label: const Text('Tham gia quản lý'),
                            ),
                          ],
                        ),
                      ),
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

class _InviteScannerPage extends StatefulWidget {
  const _InviteScannerPage();

  @override
  State<_InviteScannerPage> createState() => _InviteScannerPageState();
}

class _InviteScannerPageState extends State<_InviteScannerPage> {
  final _controller = MobileScannerController();
  bool _done = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quét mã mời')),
      body: MobileScanner(
        controller: _controller,
        onDetect: (capture) {
          if (_done) return;
          final value = capture.barcodes.map((b) => b.rawValue).whereType<String>().firstOrNull;
          if (value == null) return;
          _done = true;
          Navigator.of(context).pop(value);
        },
      ),
    );
  }
}
