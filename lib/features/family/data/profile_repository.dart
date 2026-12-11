import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../../../core/firebase/firestore_schema.dart';
import '../../children/domain/child_profile.dart';

part 'profile_repository.g.dart';

/// Hồ sơ cá nhân phụ huynh - document `users/{uid}`.
class ParentProfile {
  const ParentProfile({
    required this.uid,
    required this.email,
    this.fullName,
    this.phone,
    this.photoUrl,
    this.photoPath,
  });

  final String uid;
  final String email;
  final String? fullName;
  final String? phone;
  final String? photoUrl;
  final String? photoPath;

  String get displayName => (fullName?.isNotEmpty ?? false) ? fullName! : email;
}

/// Kiểm tra dữ liệu nhập ở màn hình hồ sơ cá nhân (hàm thuần để viết unit test).
abstract final class ProfileValidator {
  static const nameMaxLength = 50;
  static const passwordMinLength = 6;

  static String normalizePhone(String input) => input.replaceAll(RegExp(r'[\s.\-()]'), '');

  static String? validateName(String input) {
    final name = input.trim();
    if (name.isEmpty) return 'Nhập họ tên của bạn';
    if (name.length > nameMaxLength) return 'Tối đa $nameMaxLength ký tự';
    return null;
  }

  /// SĐT không bắt buộc; nếu có: 10 số bắt đầu bằng 0, hoặc +84 và 9 số.
  static String? validatePhone(String input) {
    final phone = normalizePhone(input);
    if (phone.isEmpty) return null;
    if (!RegExp(r'^(0\d{9}|\+84\d{9})$').hasMatch(phone)) {
      return 'Số điện thoại gồm 10 số, ví dụ 0912345678';
    }
    return null;
  }

  static String? validateNewPassword(String password, String confirm) {
    if (password.length < passwordMinLength) return 'Mật khẩu mới cần ít nhất $passwordMinLength ký tự';
    if (password != confirm) return 'Hai lần nhập mật khẩu mới chưa khớp';
    return null;
  }
}

abstract interface class ProfileRepository {
  Stream<ParentProfile?> watchProfile(String uid);

  /// Lưu tên, SĐT và ảnh; đồng thời cập nhật tên hiển thị trong các hồ sơ trẻ đang quản lý.
  Future<void> saveProfile({
    required ParentProfile current,
    required String fullName,
    required String phone,
    required PhotoChange photo,
  });

  /// Đổi mật khẩu: bắt buộc nhập lại mật khẩu cũ (Firebase yêu cầu đăng nhập gần đây).
  Future<void> changePassword({required String currentPassword, required String newPassword});
}

class FirebaseProfileRepository implements ProfileRepository {
  FirebaseProfileRepository({
    required FirebaseFirestore Function() firestore,
    required FirebaseStorage Function() storage,
    required FirebaseAuth Function() auth,
    required this._firebaseReady,
  }) : _firestoreOf = firestore,
       _storageOf = storage,
       _authOf = auth;

  final FirebaseFirestore Function() _firestoreOf;
  final FirebaseStorage Function() _storageOf;
  final FirebaseAuth Function() _authOf;
  final bool _firebaseReady;

  static const _timeout = Duration(seconds: 20);

  User _user() {
    if (!_firebaseReady) throw const DataFailure(DataErrorType.firebaseNotConfigured);
    final user = _authOf().currentUser;
    if (user == null || user.isAnonymous) throw const DataFailure(DataErrorType.permissionDenied);
    return user;
  }

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _firestoreOf().collection(FirestoreSchema.users).doc(uid);

  @override
  Stream<ParentProfile?> watchProfile(String uid) {
    if (!_firebaseReady) return Stream.value(null);
    final user = _authOf().currentUser;
    return _doc(uid).snapshots().map((doc) {
      final data = doc.data() ?? const <String, dynamic>{};
      String? text(String key) {
        final value = data[key];
        return value is String && value.trim().isNotEmpty ? value.trim() : null;
      }

      return ParentProfile(
        uid: uid,
        email: text(UserFields.email) ?? user?.email ?? '',
        fullName: text(UserFields.fullName) ?? user?.displayName,
        phone: text(UserFields.phone),
        photoUrl: text(UserFields.photoUrl),
        photoPath: text(UserFields.photoPath),
      );
    }).handleError((Object e) => throw mapDataError(e));
  }

  @override
  Future<void> saveProfile({
    required ParentProfile current,
    required String fullName,
    required String phone,
    required PhotoChange photo,
  }) async {
    final user = _user();
    final name = fullName.trim();
    final cleanPhone = ProfileValidator.normalizePhone(phone);
    final storage = _storageOf();

    String? photoUrl = current.photoUrl;
    String? photoPath = current.photoPath;
    String? oldPathToDelete;
    try {
      switch (photo) {
        case KeepPhoto():
          break;
        case RemovePhoto():
          oldPathToDelete = current.photoPath;
          photoUrl = null;
          photoPath = null;
        case ReplacePhoto(:final bytes):
          final path = FirestoreSchema.userAvatarPath(user.uid, DateTime.now().millisecondsSinceEpoch);
          final ref = storage.ref().child(path);
          await ref.putData(bytes, SettableMetadata(contentType: 'image/jpeg')).timeout(_timeout);
          photoUrl = await ref.getDownloadURL().timeout(_timeout);
          oldPathToDelete = current.photoPath;
          photoPath = path;
      }

      await _doc(user.uid).set({
        UserFields.email: user.email ?? current.email,
        UserFields.fullName: name,
        UserFields.phone: cleanPhone.isEmpty ? null : cleanPhone,
        UserFields.photoUrl: photoUrl,
        UserFields.photoPath: photoPath,
        UserFields.updatedAt: FieldValue.serverTimestamp(),
      }, SetOptions(merge: true)).timeout(_timeout);

      try {
        await user.updateDisplayName(name);
        await user.updatePhotoURL(photoUrl);
      } catch (e) {
        debugPrint('Không cập nhật được displayName/photoURL: $e');
      }

      await _updateNameInChildren(user.uid, name);
    } on TimeoutException {
      throw const DataFailure(DataErrorType.network);
    } catch (e) {
      throw mapDataError(e);
    }

    if (oldPathToDelete != null) {
      storage.ref().child(oldPathToDelete).delete().catchError((Object e) {
        debugPrint('Không xóa được ảnh cũ $oldPathToDelete: $e');
      });
    }
  }

  /// Tên phụ huynh hiển thị trong "Phụ huynh của con" (children/{id}.parentNames.{uid}).
  Future<void> _updateNameInChildren(String uid, String name) async {
    final db = _firestoreOf();
    try {
      final snapshot = await db
          .collection(FirestoreSchema.children)
          .where(ChildFields.parentIds, arrayContains: uid)
          .get()
          .timeout(_timeout);
      if (snapshot.docs.isEmpty) return;
      final batch = db.batch();
      for (final doc in snapshot.docs) {
        batch.update(doc.reference, {'${ChildFields.parentNames}.$uid': name});
      }
      await batch.commit().timeout(_timeout);
    } catch (e) {
      // Không chặn việc lưu hồ sơ nếu chỉ phần đồng bộ tên lỗi
      debugPrint('Không cập nhật được tên trong hồ sơ trẻ: $e');
    }
  }

  @override
  Future<void> changePassword({required String currentPassword, required String newPassword}) async {
    final user = _user();
    final email = user.email;
    if (email == null) throw const AuthFailure(AuthErrorType.unknown);
    try {
      final credential = EmailAuthProvider.credential(email: email, password: currentPassword);
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
    } catch (e) {
      throw mapFirebaseAuthError(e);
    }
  }
}

@Riverpod(keepAlive: true)
ProfileRepository profileRepository(Ref ref) => FirebaseProfileRepository(
  firestore: () => ref.read(firestoreProvider),
  storage: () => ref.read(firebaseStorageProvider),
  auth: () => FirebaseAuth.instance,
  firebaseReady: ref.watch(firebaseReadyProvider),
);

@riverpod
Stream<ParentProfile?> parentProfile(Ref ref, String uid) =>
    ref.watch(profileRepositoryProvider).watchProfile(uid);
