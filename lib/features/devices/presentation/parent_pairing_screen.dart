import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/errors/app_error.dart';
import '../../../shared/widgets/error_card.dart';
import '../../children/data/child_repository.dart';
import '../data/device_repository.dart';
import '../domain/pairing_code.dart';

/// Phụ huynh tạo mã QR (hết hạn sau 10 phút) để máy trẻ quét liên kết.
class ParentPairingScreen extends ConsumerStatefulWidget {
  const ParentPairingScreen({super.key, required this.childId});

  final String childId;

  @override
  ConsumerState<ParentPairingScreen> createState() => _ParentPairingScreenState();
}

class _ParentPairingScreenState extends ConsumerState<ParentPairingScreen> {
  String _childName = '';
  String? _activeCode;
  int _secondsLeft = PairingCode.validMinutes * 60;
  bool _isCreating = true;
  bool _isExpired = false;
  String? _linkedDeviceName;
  String? _error;

  Timer? _countdownTimer;
  StreamSubscription<PairingCodeStatus>? _watchSub;

  // Riverpod 3 không cho dùng `ref` trong dispose() -> giữ sẵn repository để xóa mã khi thoát
  late final DeviceRepository _deviceRepository;

  @override
  void initState() {
    super.initState();
    _deviceRepository = ref.read(deviceRepositoryProvider);
    _createCode();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _watchSub?.cancel();
    final code = _activeCode;
    if (code != null) {
      unawaited(_deviceRepository.deletePairingCode(code));
    }
    super.dispose();
  }

  Future<void> _createCode() async {
    _countdownTimer?.cancel();
    await _watchSub?.cancel();
    final oldCode = _activeCode;
    _activeCode = null;
    if (oldCode != null) {
      unawaited(ref.read(deviceRepositoryProvider).deletePairingCode(oldCode));
    }

    setState(() {
      _isCreating = true;
      _isExpired = false;
      _linkedDeviceName = null;
      _error = null;
    });

    try {
      final child = await ref.read(childRepositoryProvider).getChild(widget.childId);
      final code = await ref.read(deviceRepositoryProvider).createPairingCode(child);
      if (!mounted) {
        unawaited(ref.read(deviceRepositoryProvider).deletePairingCode(code));
        return;
      }
      _activeCode = code;
      setState(() {
        _childName = child.name;
        _secondsLeft = PairingCode.validMinutes * 60;
        _isCreating = false;
      });
      _startCountdown(code);
      _watchCode(code);
    } on DataFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _isCreating = false;
        _error = e.message;
      });
    }
  }

  void _startCountdown(String code) {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        timer.cancel();
        _watchSub?.cancel();
        _activeCode = null;
        unawaited(ref.read(deviceRepositoryProvider).deletePairingCode(code));
        setState(() => _isExpired = true);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _watchCode(String code) {
    _watchSub?.cancel();
    _watchSub = ref.read(deviceRepositoryProvider).observePairingCode(code).listen(
      (status) async {
        switch (status) {
          case PairingWaiting():
            break;
          case PairingUsed(:final deviceId):
            _countdownTimer?.cancel();
            _activeCode = null;
            unawaited(ref.read(deviceRepositoryProvider).deletePairingCode(code));
            String? deviceName;
            try {
              final device = await ref
                  .read(deviceRepositoryProvider)
                  .getDevice(widget.childId, deviceId);
              deviceName = device.name;
            } catch (_) {}
            if (!mounted) return;
            setState(() => _linkedDeviceName = deviceName ?? 'của con');
            await _watchSub?.cancel();
          case PairingGone():
            if (_linkedDeviceName != null || !mounted) return;
            _countdownTimer?.cancel();
            _activeCode = null;
            setState(() => _isExpired = true);
        }
      },
      onError: (Object err) {
        if (!mounted) return;
        _countdownTimer?.cancel();
        setState(() {
          _error = err is DataFailure ? err.message : mapDataError(err).message;
        });
      },
    );
  }

  String _formatCountdown(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Liên kết máy của con')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: _buildBody(theme, scheme),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(ThemeData theme, ColorScheme scheme) {
    if (_isCreating) {
      return const Column(
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Đang tạo mã liên kết…'),
        ],
      );
    }

    if (_error != null) {
      return ErrorCard(
        title: 'Không tạo được mã',
        message: _error!,
        onRetry: _createCode,
      );
    }

    if (_linkedDeviceName != null) {
      return Column(
        children: [
          Icon(Icons.check_circle_rounded, size: 80, color: scheme.primary),
          const SizedBox(height: 16),
          Text(
            'Liên kết thành công!',
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Máy $_linkedDeviceName đã được liên kết với hồ sơ của $_childName.',
            style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => context.pop(),
            child: const Text('Xong'),
          ),
        ],
      );
    }

    if (_isExpired || _activeCode == null) {
      return Column(
        children: [
          Icon(Icons.timer_off_rounded, size: 72, color: scheme.error),
          const SizedBox(height: 16),
          Text(
            'Mã đã hết hạn',
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Mỗi mã chỉ dùng được trong 10 phút để đảm bảo an toàn. Hãy tạo mã mới.',
            style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _createCode,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Tạo mã mới'),
          ),
        ],
      );
    }

    final code = _activeCode!;
    return Column(
      children: [
        Text(
          'Dùng máy của $_childName quét mã này',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: QrImageView(
            data: PairingCode.toQrContent(code),
            size: 220,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Hoặc nhập mã trên máy của con:',
          style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 8),
        SelectableText(
          PairingCode.format(code),
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: 3,
            color: scheme.primary,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Mã hết hạn sau ${_formatCountdown(_secondsLeft)}',
          style: theme.textTheme.bodyMedium?.copyWith(color: scheme.error),
        ),
        const SizedBox(height: 8),
        Text(
          'Đang chờ máy của con quét mã…',
          style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 24),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cách làm trên máy của con',
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                const Text('1. Cài và mở app Quản lý trẻ em, chọn chế độ “Trẻ em”.'),
                const SizedBox(height: 4),
                const Text('2. Bấm “Quét mã QR” và hướng camera vào mã phía trên.'),
                const SizedBox(height: 4),
                const Text('3. Kiểm tra đúng tên con rồi bấm “Đúng, liên kết”.'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
