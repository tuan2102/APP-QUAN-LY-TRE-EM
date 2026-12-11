import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../../../core/firebase/firestore_schema.dart';
import '../../auth/data/auth_repository.dart';
import '../domain/child_rules.dart';

part 'rules_repository.g.dart';

/// Bộ luật của trẻ: `children/{childId}/rules/current`.
abstract interface class RulesRepository {
  /// Cập nhật realtime (phụ huynh và máy trẻ). Chưa có document = chưa đặt luật.
  Stream<ChildRules> watchRules(String childId);

  /// Đọc 1 lần từ server (tác vụ nền trên máy trẻ); null nếu không đọc được.
  Future<ChildRules?> fetchRules(String childId);

  /// Phụ huynh (chủ hồ sơ hoặc "Được sửa luật") lưu luật.
  Future<void> saveRules(String childId, ChildRules rules);
}

class FirestoreRulesRepository implements RulesRepository {
  FirestoreRulesRepository({
    required FirebaseFirestore Function() firestore,
    required this._auth,
    required this._firebaseReady,
  }) : _firestoreOf = firestore;

  final FirebaseFirestore Function() _firestoreOf;
  final AuthRepository _auth;
  final bool _firebaseReady;

  static const _timeout = Duration(seconds: 15);

  DocumentReference<Map<String, dynamic>> _doc(String childId) => _firestoreOf()
      .collection(FirestoreSchema.children)
      .doc(childId)
      .collection(FirestoreSchema.rules)
      .doc(FirestoreSchema.currentRules);

  @override
  Stream<ChildRules> watchRules(String childId) {
    if (!_firebaseReady) return Stream.value(ChildRules.empty);
    return _doc(childId)
        .snapshots()
        .map((snapshot) => ChildRules.fromMap(snapshot.data()))
        .handleError((Object e) => throw mapDataError(e));
  }

  @override
  Future<ChildRules?> fetchRules(String childId) async {
    if (!_firebaseReady) return null;
    try {
      final snapshot = await _doc(childId).get(const GetOptions(source: Source.server)).timeout(_timeout);
      return ChildRules.fromMap(snapshot.data());
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveRules(String childId, ChildRules rules) async {
    if (!_firebaseReady) throw const DataFailure(DataErrorType.firebaseNotConfigured);
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const DataFailure(DataErrorType.permissionDenied);
    try {
      await _doc(childId)
          .set({
            ...rules.toMap(),
            RulesFields.updatedAt: FieldValue.serverTimestamp(),
            RulesFields.updatedBy: uid,
          })
          .timeout(_timeout);
    } on TimeoutException {
      // Firestore vẫn giữ thay đổi trong hàng đợi và tự gửi khi có mạng
      return;
    } catch (e) {
      throw mapDataError(e);
    }
  }
}

@Riverpod(keepAlive: true)
RulesRepository rulesRepository(Ref ref) => FirestoreRulesRepository(
  firestore: () => ref.read(firestoreProvider),
  auth: ref.watch(authRepositoryProvider),
  firebaseReady: ref.watch(firebaseReadyProvider),
);

/// Luật hiện tại của một trẻ (phía phụ huynh).
@riverpod
Stream<ChildRules> childRules(Ref ref, String childId) =>
    ref.watch(rulesRepositoryProvider).watchRules(childId);
