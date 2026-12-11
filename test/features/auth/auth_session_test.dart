import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quanlytreem/features/auth/data/auth_repository.dart';

void main() {
  group('isDeadSessionError', () {
    test('tài khoản ẩn danh đã bị xóa / vô hiệu hóa -> phải đăng nhập lại', () {
      for (final code in ['user-not-found', 'user-disabled', 'user-token-expired', 'invalid-user-token']) {
        expect(isDeadSessionError(FirebaseAuthException(code: code)), isTrue, reason: code);
      }
    });

    test('refresh token bị thu hồi (lỗi nội bộ kèm mã máy chủ) -> phải đăng nhập lại', () {
      final error = FirebaseAuthException(
        code: 'internal-error',
        message: 'An internal error has occurred. [ INVALID_REFRESH_TOKEN ]',
      );
      expect(isDeadSessionError(error), isTrue);
    });

    test('mất mạng hoặc lỗi khác -> giữ phiên cũ', () {
      expect(isDeadSessionError(FirebaseAuthException(code: 'network-request-failed')), isFalse);
      expect(isDeadSessionError(FirebaseAuthException(code: 'too-many-requests')), isFalse);
      expect(isDeadSessionError(FirebaseAuthException(code: 'internal-error', message: 'timeout')), isFalse);
    });
  });
}
