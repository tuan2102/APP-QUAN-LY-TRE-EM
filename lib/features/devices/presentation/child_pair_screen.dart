import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/router/app_routes.dart';
import '../../../shared/widgets/error_card.dart';
import '../data/device_link_repository.dart';
import '../domain/pairing_code.dart';

/// Máy trẻ quét mã QR hoặc nhập mã 8 ký tự để liên kết với hồ sơ phụ huynh.
class ChildPairScreen extends ConsumerStatefulWidget {
  const ChildPairScreen({super.key});

  @override
  ConsumerState<ChildPairScreen> createState() => _ChildPairScreenState();
}

class _ChildPairScreenState extends ConsumerState<ChildPairScreen> {
  final _codeController = TextEditingController();
  MobileScannerController? _scannerController;

  bool _manualMode = false;
  bool _hasCameraPermission = false;
  bool _permissionPermanentlyDenied = false;
  bool _isBusy = false;
  String? _manualError;
  String? _errorMessage;
  String? _lastInvalidQr;
  String? _lastRejectedCode;
  DateTime? _lastRejectedAt;

  @override
  void initState() {
    super.initState();
    _checkCameraPermission();
  }

  @override
  void dispose() {
    _codeController.dispose();
    _scannerController?.dispose();
    super.dispose();
  }

  Future<void> _checkCameraPermission() async {
    final status = await Permission.camera.status;
    if (!mounted) return;
    if (status.isGranted) {
      _enableScanner();
    } else {
      final result = await Permission.camera.request();
      if (!mounted) return;
      if (result.isGranted) {
        _enableScanner();
      } else {
        setState(() {
          _hasCameraPermission = false;
          _permissionPermanentlyDenied = result.isPermanentlyDenied;
        });
      }
    }
  }

  void _enableScanner() {
    _scannerController ??= MobileScannerController();
    setState(() {
      _hasCameraPermission = true;
      _permissionPermanentlyDenied = false;
    });
  }

  void _onDetect(BarcodeCapture capture) {
    if (_isBusy || _manualMode) return;
    final raw = capture.barcodes.firstOrNull?.rawValue;
    if (raw == null || raw.isEmpty) return;

    final code = PairingCode.parse(raw);
    if (code == null) {
      if (raw != _lastInvalidQr) {
        _lastInvalidQr = raw;
        setState(() {
          _errorMessage = 'Mã QR này không phải mã liên kết. Hãy quét mã trên app của bố mẹ.';
        });
      }
      return;
    }

    if (code == _lastRejectedCode &&
        _lastRejectedAt != null &&
        DateTime.now().difference(_lastRejectedAt!) < const Duration(seconds: 5)) {
      return;
    }

    _lookupAndConfirm(code);
  }

  void _submitManual() {
    if (_isBusy) return;
    final code = PairingCode.parse(_codeController.text);
    if (code == null) {
      setState(() => _manualError = 'Mã gồm 8 chữ và số, ví dụ ABCD-2345');
      return;
    }
    _lookupAndConfirm(code);
  }

  Future<void> _lookupAndConfirm(String code) async {
    setState(() {
      _isBusy = true;
      _errorMessage = null;
      _manualError = null;
    });

    try {
      final info = await ref.read(deviceLinkRepositoryProvider).lookupPairingCode(code);
      if (!mounted) return;
      if (info.isUsed) {
        _reject(code, 'Mã này đã được dùng. Nhờ bố mẹ bấm “Tạo mã mới”.');
        return;
      }

      final confirmed = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: Text('Đây là máy của ${info.childName}?'),
          content: const Text(
            'Sau khi liên kết, bố mẹ sẽ xem được tên máy, mức pin, lần cuối máy hoạt động và thời gian con dùng từng ứng dụng.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Không phải'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Đúng, liên kết'),
            ),
          ],
        ),
      );

      if (confirmed != true) {
        _reject(code, null);
        return;
      }

      await ref.read(deviceLinkRepositoryProvider).linkThisDevice(info);
      if (!mounted) return;
      setState(() => _isBusy = false);

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(Icons.check_circle_rounded, size: 48),
          title: const Text('Liên kết thành công!'),
          content: Text('Máy này đã được liên kết với hồ sơ của ${info.childName}.'),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Bắt đầu'),
            ),
          ],
        ),
      );
      // Liên kết xong -> hướng dẫn bật quyền cho chế độ bảo vệ (Bước 5)
      if (mounted) context.pushReplacement(AppRoutes.childSetup);
    } on DataFailure catch (e) {
      if (!mounted) return;
      final message = switch (e.type) {
        DataErrorType.notFound => 'Mã không đúng. Hãy kiểm tra lại hoặc nhờ bố mẹ tạo mã mới.',
        DataErrorType.permissionDenied => 'Mã đã hết hạn hoặc đã được dùng. Nhờ bố mẹ bấm “Tạo mã mới”.',
        _ => e.message,
      };
      _reject(code, message);
    }
  }

  void _reject(String code, String? message) {
    _lastRejectedCode = code;
    _lastRejectedAt = DateTime.now();
    if (!mounted) return;
    setState(() {
      _isBusy = false;
      _errorMessage = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Liên kết với bố mẹ')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_errorMessage != null) ...[
                ErrorCard(message: _errorMessage!),
                const SizedBox(height: 12),
              ],
              Expanded(
                child: _manualMode
                    ? _buildManualInput(theme)
                    : _buildScannerView(theme, scheme),
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: _isBusy
                    ? null
                    : () => setState(() {
                          _manualMode = !_manualMode;
                          _errorMessage = null;
                          _manualError = null;
                        }),
                icon: Icon(
                  _manualMode ? Icons.qr_code_scanner_rounded : Icons.keyboard_rounded,
                ),
                label: Text(_manualMode ? 'Quét mã QR' : 'Nhập mã thay vì quét'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScannerView(ThemeData theme, ColorScheme scheme) {
    if (!_hasCameraPermission) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.camera_alt_outlined, size: 64, color: scheme.primary),
            const SizedBox(height: 16),
            Text(
              'Ứng dụng cần dùng camera để quét mã QR trên máy của bố mẹ.',
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _permissionPermanentlyDenied ? openAppSettings : _checkCameraPermission,
              child: Text(
                _permissionPermanentlyDenied
                    ? 'Mở Cài đặt để bật camera'
                    : 'Cho phép dùng camera',
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Text(
          'Hướng camera vào mã QR trên máy của bố mẹ',
          style: theme.textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (_scannerController != null)
                  MobileScanner(
                    controller: _scannerController!,
                    onDetect: _onDetect,
                  ),
                if (_isBusy)
                  Container(
                    color: Colors.black54,
                    child: const Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Camera chỉ dùng để đọc mã QR. Hình ảnh không được lưu lại và không gửi đi đâu.',
          style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildManualInput(ThemeData theme) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Nhập mã gồm 8 ký tự hiện trên máy của bố mẹ',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _codeController,
              textCapitalization: TextCapitalization.characters,
              textAlign: TextAlign.center,
              enabled: !_isBusy,
              onSubmitted: (_) => _submitManual(),
              onChanged: (_) {
                if (_manualError != null || _errorMessage != null) {
                  setState(() {
                    _manualError = null;
                    _errorMessage = null;
                  });
                }
              },
              decoration: InputDecoration(
                labelText: 'Mã liên kết',
                hintText: 'ABCD-2345',
                errorText: _manualError,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _isBusy ? null : _submitManual,
              child: _isBusy
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  : const Text('Xác nhận'),
            ),
          ],
        ),
      ),
    );
  }
}
