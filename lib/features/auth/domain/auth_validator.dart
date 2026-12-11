/// Kiểm tra dữ liệu xác thực trước khi gọi Firebase.
/// Hàm thuần Dart để viết unit test nhanh và tái sử dụng giữa các màn hình.
abstract final class AuthValidator {
  static const nameMinLength = 2;
  static const nameMaxLength = 50;
  static const passwordMinLength = 8;

  static final _emailRegex = RegExp(r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$');
  static final _letterRegex = RegExp(r'[A-Za-zÀ-ỹ]');
  static final _digitRegex = RegExp(r'[0-9]');

  static String? validateFullName(String fullName) {
    final name = fullName.trim();
    if (name.isEmpty) return 'Vui lòng nhập họ và tên';
    if (name.length < nameMinLength || name.length > nameMaxLength) {
      return 'Họ tên phải từ $nameMinLength đến $nameMaxLength ký tự';
    }
    return null;
  }

  static String? validateEmail(String email) {
    final trimmed = email.trim();
    if (trimmed.isEmpty) return 'Vui lòng nhập email';
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Email không đúng định dạng (ví dụ: ten@gmail.com)';
    }
    return null;
  }

  /// Khi đăng nhập chỉ cần kiểm tra không để trống.
  static String? validateLoginPassword(String password) {
    if (password.isEmpty) return 'Vui lòng nhập mật khẩu';
    return null;
  }

  /// Mật khẩu mới: tối thiểu 8 ký tự, có cả chữ và số.
  static String? validateNewPassword(String password) {
    if (password.isEmpty) return 'Vui lòng nhập mật khẩu';
    if (password.length < passwordMinLength) {
      return 'Mật khẩu cần ít nhất $passwordMinLength ký tự';
    }
    if (!_letterRegex.hasMatch(password) || !_digitRegex.hasMatch(password)) {
      return 'Mật khẩu cần có cả chữ và số';
    }
    return null;
  }

  static String? validateConfirmPassword(String password, String confirmPassword) {
    if (confirmPassword.isEmpty) return 'Vui lòng nhập lại mật khẩu';
    if (password != confirmPassword) return 'Mật khẩu nhập lại không khớp';
    return null;
  }
}
