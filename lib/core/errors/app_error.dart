import 'package:firebase_auth/firebase_auth.dart';

/// Các loại lỗi xác thực đã quy đổi sang thông điệp tiếng Việt.
enum AuthErrorType {
  invalidEmail,
  invalidCredentials,
  userDisabled,
  emailAlreadyInUse,
  weakPassword,
  network,
  tooManyRequests,
  operationNotAllowed,
  firebaseNotConfigured,
  unknown,
}

class AuthFailure implements Exception {
  const AuthFailure(this.type, [this.cause]);

  final AuthErrorType type;
  final Object? cause;

  String get message => switch (type) {
    AuthErrorType.invalidEmail => 'Email không hợp lệ.',
    AuthErrorType.invalidCredentials => 'Email hoặc mật khẩu không đúng.',
    AuthErrorType.userDisabled => 'Tài khoản này đã bị vô hiệu hóa.',
    AuthErrorType.emailAlreadyInUse =>
      'Email này đã được đăng ký. Hãy đăng nhập hoặc dùng email khác.',
    AuthErrorType.weakPassword => 'Mật khẩu quá yếu, hãy chọn mật khẩu mạnh hơn.',
    AuthErrorType.network =>
      'Không có kết nối mạng. Vui lòng kiểm tra Wi-Fi hoặc dữ liệu di động.',
    AuthErrorType.tooManyRequests =>
      'Bạn đã thử quá nhiều lần. Vui lòng đợi vài phút rồi thử lại.',
    AuthErrorType.operationNotAllowed =>
      'Chưa bật đăng nhập Email/Mật khẩu trong Firebase Console (Authentication → Sign-in method).',
    AuthErrorType.firebaseNotConfigured =>
      'Chưa cấu hình Firebase cho ứng dụng (chạy flutterfire configure hoặc thêm google-services.json).',
    AuthErrorType.unknown => 'Đã xảy ra lỗi, vui lòng thử lại.',
  };

  @override
  String toString() => 'AuthFailure(${type.name}): $message';
}

/// Các loại lỗi đọc/ghi Firestore và Firebase Storage.
enum DataErrorType {
  network,
  permissionDenied,
  notFound,
  storageNotReady,
  authNotEnabled,
  invalidImage,
  firebaseNotConfigured,
  unknown,
}

class DataFailure implements Exception {
  const DataFailure(this.type, [this.cause]);

  final DataErrorType type;
  final Object? cause;

  String get message => switch (type) {
    DataErrorType.network =>
      'Không có kết nối mạng. Vui lòng kiểm tra Wi-Fi hoặc dữ liệu di động rồi thử lại.',
    DataErrorType.permissionDenied =>
      'Bạn không có quyền thực hiện thao tác này. Kiểm tra đã publish Security Rules trong Firebase Console chưa.',
    DataErrorType.notFound =>
      'Không tìm thấy dữ liệu. Kiểm tra đã tạo Firestore Database chưa.',
    DataErrorType.storageNotReady =>
      'Chưa dùng được Firebase Storage. Hãy bật Storage trong Firebase Console.',
    DataErrorType.authNotEnabled =>
      'Chưa bật đăng nhập Ẩn danh (Anonymous) trong Firebase Console (Authentication → Sign-in method).',
    DataErrorType.invalidImage => 'Không đọc được ảnh này, vui lòng chọn ảnh khác.',
    DataErrorType.firebaseNotConfigured =>
      'Chưa cấu hình Firebase cho ứng dụng (chạy flutterfire configure hoặc thêm google-services.json).',
    DataErrorType.unknown => 'Đã xảy ra lỗi, vui lòng thử lại.',
  };

  @override
  String toString() => 'DataFailure(${type.name}): $message';
}

/// Quy đổi lỗi từ FirebaseAuthException sang [AuthFailure].
AuthFailure mapFirebaseAuthError(Object error) {
  if (error is AuthFailure) return error;
  if (error is FirebaseAuthException) {
    final type = switch (error.code) {
      'invalid-email' => AuthErrorType.invalidEmail,
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' =>
        AuthErrorType.invalidCredentials,
      'user-disabled' => AuthErrorType.userDisabled,
      'email-already-in-use' => AuthErrorType.emailAlreadyInUse,
      'weak-password' => AuthErrorType.weakPassword,
      'network-request-failed' => AuthErrorType.network,
      'too-many-requests' => AuthErrorType.tooManyRequests,
      'operation-not-allowed' => AuthErrorType.operationNotAllowed,
      _ => AuthErrorType.unknown,
    };
    return AuthFailure(type, error);
  }
  if (error is FirebaseException && error.code == 'no-app') {
    return AuthFailure(AuthErrorType.firebaseNotConfigured, error);
  }
  return AuthFailure(AuthErrorType.unknown, error);
}

/// Quy đổi lỗi từ Firestore / Storage / Auth sang [DataFailure].
DataFailure mapDataError(Object error) {
  if (error is DataFailure) return error;
  if (error is AuthFailure) {
    final type = switch (error.type) {
      AuthErrorType.network => DataErrorType.network,
      AuthErrorType.operationNotAllowed => DataErrorType.authNotEnabled,
      AuthErrorType.firebaseNotConfigured => DataErrorType.firebaseNotConfigured,
      _ => DataErrorType.unknown,
    };
    return DataFailure(type, error);
  }
  if (error is FirebaseException) {
    if (error.plugin == 'firebase_storage') {
      final type = switch (error.code) {
        'unauthorized' || 'unauthenticated' => DataErrorType.permissionDenied,
        'retry-limit-exceeded' => DataErrorType.network,
        'bucket-not-found' || 'project-not-found' => DataErrorType.storageNotReady,
        'object-not-found' => DataErrorType.notFound,
        _ => DataErrorType.unknown,
      };
      return DataFailure(type, error);
    }
    final type = switch (error.code) {
      'permission-denied' || 'unauthenticated' => DataErrorType.permissionDenied,
      'unavailable' || 'deadline-exceeded' => DataErrorType.network,
      'not-found' => DataErrorType.notFound,
      'no-app' => DataErrorType.firebaseNotConfigured,
      _ => DataErrorType.unknown,
    };
    return DataFailure(type, error);
  }
  return DataFailure(DataErrorType.unknown, error);
}
