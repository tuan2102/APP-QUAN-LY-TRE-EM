import 'package:flutter_test/flutter_test.dart';
import 'package:quanlytreem/features/auth/domain/auth_validator.dart';

void main() {
  group('AuthValidator', () {
    test('validateFullName kiểm tra rỗng và độ dài 2..50', () {
      expect(AuthValidator.validateFullName('  '), isNotNull);
      expect(AuthValidator.validateFullName('A'), isNotNull);
      expect(AuthValidator.validateFullName('An'), isNull);
      expect(AuthValidator.validateFullName('Nguyễn Văn A'), isNull);
    });

    test('validateEmail kiểm tra định dạng', () {
      expect(AuthValidator.validateEmail(''), isNotNull);
      expect(AuthValidator.validateEmail('abc'), isNotNull);
      expect(AuthValidator.validateEmail('parent@gmail.com'), isNull);
    });

    test('validateNewPassword yêu cầu >= 8 ký tự gồm chữ và số', () {
      expect(AuthValidator.validateNewPassword(''), isNotNull);
      expect(AuthValidator.validateNewPassword('abc1234'), isNotNull);
      expect(AuthValidator.validateNewPassword('abcdefgh'), isNotNull);
      expect(AuthValidator.validateNewPassword('12345678'), isNotNull);
      expect(AuthValidator.validateNewPassword('Matkhau1'), isNull);
    });

    test('validateConfirmPassword kiểm tra khớp mật khẩu', () {
      expect(AuthValidator.validateConfirmPassword('Matkhau1', ''), isNotNull);
      expect(AuthValidator.validateConfirmPassword('Matkhau1', 'Matkhau2'), isNotNull);
      expect(AuthValidator.validateConfirmPassword('Matkhau1', 'Matkhau1'), isNull);
    });
  });
}
