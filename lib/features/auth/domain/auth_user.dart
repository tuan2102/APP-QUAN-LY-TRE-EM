import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_user.freezed.dart';

/// Người dùng đã đăng nhập (bản rút gọn của FirebaseAuth User để tách UI khỏi Firebase).
@freezed
sealed class AuthUser with _$AuthUser {
  const factory AuthUser({
    required String uid,
    required String email,
    String? displayName,
    @Default(false) bool isAnonymous,
  }) = _AuthUser;
}
