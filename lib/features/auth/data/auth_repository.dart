import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../domain/auth_user.dart';
import 'user_repository.dart';

part 'auth_repository.g.dart';

abstract interface class AuthRepository {
  AuthUser? get currentUser;

  Stream<AuthUser?> watchAuthState();

  Future<AuthUser> signIn({required String email, required String password});

  Future<AuthUser> signUp({
    required String fullName,
    required String email,
    required String password,
  });

  Future<void> sendPasswordReset(String email);

  Future<AuthUser> signInAnonymously();

  Future<void> signOut();
}

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    required FirebaseAuth Function() auth,
    required this._userRepository,
    required this._firebaseReady,
  }) : _authOf = auth;

  // Chỉ lấy FirebaseAuth khi thật sự cần: chưa cấu hình Firebase mà lấy ngay sẽ lỗi
  // [core/no-app] và làm treo nút Đăng nhập thay vì hiện thông báo dễ hiểu.
  final FirebaseAuth Function() _authOf;
  late final FirebaseAuth _auth = _authOf();
  final UserRepository _userRepository;
  final bool _firebaseReady;

  void _ensureReady() {
    if (!_firebaseReady) {
      throw const AuthFailure(AuthErrorType.firebaseNotConfigured);
    }
  }

  @override
  AuthUser? get currentUser => _firebaseReady ? _auth.currentUser?.toAuthUser() : null;

  @override
  Stream<AuthUser?> watchAuthState() {
    if (!_firebaseReady) return Stream.value(null);
    return _auth.userChanges().map((user) => user?.toAuthUser());
  }

  @override
  Future<AuthUser> signIn({required String email, required String password}) async {
    _ensureReady();
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user ?? (throw const AuthFailure(AuthErrorType.unknown));
      final authUser = user.toAuthUser();
      await _userRepository.saveProfile(
        uid: authUser.uid,
        email: authUser.email,
        fullName: authUser.displayName,
        isNewAccount: false,
      );
      return authUser;
    } catch (e) {
      throw mapFirebaseAuthError(e);
    }
  }

  @override
  Future<AuthUser> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    _ensureReady();
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user ?? (throw const AuthFailure(AuthErrorType.unknown));
      final cleanName = fullName.trim();

      try {
        await user.updateDisplayName(cleanName);
      } catch (e) {
        debugPrint('Không cập nhật được displayName: $e');
      }

      await _userRepository.saveProfile(
        uid: user.uid,
        email: user.email ?? email.trim(),
        fullName: cleanName,
        isNewAccount: true,
      );

      return AuthUser(
        uid: user.uid,
        email: user.email ?? email.trim(),
        displayName: cleanName,
        isAnonymous: user.isAnonymous,
      );
    } catch (e) {
      throw mapFirebaseAuthError(e);
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    _ensureReady();
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } catch (e) {
      throw mapFirebaseAuthError(e);
    }
  }

  @override
  Future<AuthUser> signInAnonymously() async {
    _ensureReady();
    try {
      final current = _auth.currentUser;
      if (current != null && current.isAnonymous) {
        if (await _sessionStillValid(current)) return current.toAuthUser();
        // Tài khoản ẩn danh đã bị xóa trên máy chủ (Firebase tự dọn tài khoản ẩn danh cũ,
        // dữ liệu bị xóa...): phiên cũ không dùng được nữa -> đăng nhập ẩn danh mới.
        debugPrint('Phiên ẩn danh cũ không còn hợp lệ, đăng nhập ẩn danh lại');
        await _auth.signOut();
      } else if (current != null) {
        await _auth.signOut();
      }
      final credential = await _auth.signInAnonymously();
      final user = credential.user ?? (throw const AuthFailure(AuthErrorType.unknown));
      return user.toAuthUser();
    } catch (e) {
      throw mapFirebaseAuthError(e);
    }
  }

  /// Hỏi máy chủ xem tài khoản còn dùng được không. Mất mạng / quá lâu thì coi như còn,
  /// để máy trẻ offline vẫn giữ phiên cũ.
  Future<bool> _sessionStillValid(User user) async {
    try {
      await user.reload().timeout(const Duration(seconds: 10));
      return true;
    } on TimeoutException {
      return true;
    } on FirebaseException catch (e) {
      return !isDeadSessionError(e);
    }
  }

  @override
  Future<void> signOut() async {
    if (!_firebaseReady) return;
    await _auth.signOut();
  }
}

/// Lỗi cho biết phiên đăng nhập đã hỏng hẳn (tài khoản bị xóa / vô hiệu hóa, token bị thu hồi),
/// khác với lỗi mạng tạm thời.
bool isDeadSessionError(FirebaseException error) {
  const deadCodes = {'user-not-found', 'user-disabled', 'user-token-expired', 'invalid-user-token'};
  if (deadCodes.contains(error.code)) return true;
  final message = error.message ?? '';
  return message.contains('INVALID_REFRESH_TOKEN') ||
      message.contains('USER_NOT_FOUND') ||
      message.contains('TOKEN_EXPIRED') ||
      message.contains('USER_DISABLED');
}

extension on User {
  AuthUser toAuthUser() => AuthUser(
    uid: uid,
    email: email ?? '',
    displayName: (displayName?.trim().isNotEmpty ?? false) ? displayName!.trim() : null,
    isAnonymous: isAnonymous,
  );
}

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) {
  final ready = ref.watch(firebaseReadyProvider);
  return FirebaseAuthRepository(
    auth: () => FirebaseAuth.instance,
    userRepository: ref.watch(userRepositoryProvider),
    firebaseReady: ready,
  );
}
