import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../../core/firebase/firestore_schema.dart';

part 'user_repository.g.dart';

abstract interface class UserRepository {
  Future<void> saveProfile({
    required String uid,
    required String email,
    String? fullName,
    required bool isNewAccount,
  });
}

class FirestoreUserRepository implements UserRepository {
  FirestoreUserRepository(this._firestoreOf);

  // Lấy Firestore khi cần, để app không lỗi lúc chưa cấu hình Firebase
  final FirebaseFirestore Function() _firestoreOf;
  late final FirebaseFirestore _firestore = _firestoreOf();

  @override
  Future<void> saveProfile({
    required String uid,
    required String email,
    String? fullName,
    required bool isNewAccount,
  }) async {
    final trimmedName = fullName?.trim();
    final data = <String, Object?>{
      UserFields.email: email,
      if (trimmedName != null && trimmedName.isNotEmpty) UserFields.fullName: trimmedName,
      UserFields.updatedAt: FieldValue.serverTimestamp(),
      if (isNewAccount) UserFields.createdAt: FieldValue.serverTimestamp(),
    };

    try {
      await _firestore
          .collection(FirestoreSchema.users)
          .doc(uid)
          .set(data, SetOptions(merge: true));
    } catch (e) {
      // Không làm hỏng luồng đăng nhập/đăng ký nếu ghi hồ sơ phụ trợ tạm thời lỗi mạng
      debugPrint('Không lưu được hồ sơ phụ huynh users/$uid: $e');
    }
  }
}

@Riverpod(keepAlive: true)
UserRepository userRepository(Ref ref) =>
    FirestoreUserRepository(() => ref.read(firestoreProvider));
