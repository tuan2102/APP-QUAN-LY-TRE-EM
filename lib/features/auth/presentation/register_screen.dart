import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../shared/widgets/error_card.dart';
import '../data/auth_repository.dart';
import '../domain/auth_validator.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _consentAccepted = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmError;
  String? _consentError;
  String? _generalError;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isLoading) return;
    final fullName = _nameController.text;
    final email = _emailController.text;
    final password = _passwordController.text;
    final confirm = _confirmController.text;

    final nameErr = AuthValidator.validateFullName(fullName);
    final emailErr = AuthValidator.validateEmail(email);
    final passErr = AuthValidator.validateNewPassword(password);
    final confirmErr = AuthValidator.validateConfirmPassword(password, confirm);
    final consentErr = _consentAccepted ? null : 'Bạn cần đồng ý để tạo tài khoản';

    if (nameErr != null ||
        emailErr != null ||
        passErr != null ||
        confirmErr != null ||
        consentErr != null) {
      setState(() {
        _nameError = nameErr;
        _emailError = emailErr;
        _passwordError = passErr;
        _confirmError = confirmErr;
        _consentError = consentErr;
        _generalError = null;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _nameError = null;
      _emailError = null;
      _passwordError = null;
      _confirmError = null;
      _consentError = null;
      _generalError = null;
    });

    try {
      await ref.read(authRepositoryProvider).signUp(
        fullName: fullName,
        email: email,
        password: password,
      );
    } on AuthFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        switch (e.type) {
          case AuthErrorType.invalidEmail:
          case AuthErrorType.emailAlreadyInUse:
            _emailError = e.message;
          case AuthErrorType.weakPassword:
            _passwordError = e.message;
          default:
            _generalError = e.message;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Tạo tài khoản phụ huynh')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_generalError != null) ...[
                    ErrorCard(message: _generalError!),
                    const SizedBox(height: 16),
                  ],
                  TextField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    enabled: !_isLoading,
                    onChanged: (_) {
                      if (_nameError != null || _generalError != null) {
                        setState(() {
                          _nameError = null;
                          _generalError = null;
                        });
                      }
                    },
                    decoration: InputDecoration(
                      labelText: 'Họ và tên',
                      prefixIcon: const Icon(Icons.person_outline_rounded),
                      errorText: _nameError,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    enabled: !_isLoading,
                    onChanged: (_) {
                      if (_emailError != null || _generalError != null) {
                        setState(() {
                          _emailError = null;
                          _generalError = null;
                        });
                      }
                    },
                    decoration: InputDecoration(
                      labelText: 'Email',
                      prefixIcon: const Icon(Icons.email_outlined),
                      errorText: _emailError,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.next,
                    enabled: !_isLoading,
                    onChanged: (_) {
                      if (_passwordError != null || _generalError != null) {
                        setState(() {
                          _passwordError = null;
                          _generalError = null;
                        });
                      }
                    },
                    decoration: InputDecoration(
                      labelText: 'Mật khẩu',
                      helperText: 'Ít nhất 8 ký tự, gồm cả chữ và số',
                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                      errorText: _passwordError,
                      suffixIcon: IconButton(
                        tooltip: _obscurePassword ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
                        onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _confirmController,
                    obscureText: _obscureConfirm,
                    textInputAction: TextInputAction.done,
                    enabled: !_isLoading,
                    onSubmitted: (_) => _submit(),
                    onChanged: (_) {
                      if (_confirmError != null || _generalError != null) {
                        setState(() {
                          _confirmError = null;
                          _generalError = null;
                        });
                      }
                    },
                    decoration: InputDecoration(
                      labelText: 'Nhập lại mật khẩu',
                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                      errorText: _confirmError,
                      suffixIcon: IconButton(
                        tooltip: _obscureConfirm ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
                        onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                        icon: Icon(
                          _obscureConfirm
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  CheckboxListTile(
                    value: _consentAccepted,
                    enabled: !_isLoading,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    onChanged: (value) {
                      setState(() {
                        _consentAccepted = value ?? false;
                        _consentError = null;
                      });
                    },
                    title: Text(
                      'Tôi đồng ý để ứng dụng xử lý dữ liệu cá nhân của tôi và của con nhằm mục đích quản lý thiết bị, theo Nghị định 13/2023/NĐ-CP về bảo vệ dữ liệu cá nhân.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  if (_consentError != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 12, bottom: 8),
                      child: Text(
                        _consentError!,
                        style: theme.textTheme.bodySmall?.copyWith(color: scheme.error),
                      ),
                    ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _isLoading ? null : _submit,
                    child: _isLoading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          )
                        : const Text('Đăng ký'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Đã có tài khoản?'),
                      TextButton(
                        onPressed: _isLoading ? null : () => context.pop(),
                        child: const Text('Đăng nhập'),
                      ),
                    ],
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
