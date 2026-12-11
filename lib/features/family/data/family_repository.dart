import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../../../core/firebase/firestore_schema.dart';
import '../../auth/data/auth_repository.dart';
import '../../children/domain/child_profile.dart';
import '../../devices/domain/pairing_code.dart';

part 'family_repository.g.dart';

/// Mã mời phụ huynh phụ: 8 ký tự (cùng bảng chữ với mã liên kết), hiệu lực 24 giờ, dùng 1 lần.
abstract final class InviteCode {
  static const validHours = 24;
  static const _qrPrefix = 'quanlytreem://invite?code=';

  static String generate() => PairingCode.generate();

  static String toQrContent(String code) => '$_qrPrefix$code';

  /// Nhận mã gõ tay ("ABCD-2345", chữ thường, có khoảng trắng) hoặc nội dung QR.
  static String? parse(String input) {
    final trimmed = input.trim();
    final lower = trimmed.toLowerCase();
    if (lower.startsWith(_qrPrefix)) return PairingCode.parse(trimmed.substring(_qrPrefix.length));
    // QR khác của app (ví dụ mã liên kết máy trẻ) không phải mã mời
    if (lower.contains('://')) return null;
    return PairingCode.parse(trimmed);
  }
}

/// Thông tin đọc được từ mã mời.
class InviteInfo {
  const InviteInfo({
    required this.code,
    required this.childId,
    required this.childName,
    required this.role,
    required this.createdByName,
    required this.isUsed,
    required this.isExpired,
  });

  final String code;
  final String childId;
  final String childName;
  final ParentRole role;
  final String createdByName;
  final bool isUsed;
  final bool isExpired;
}

enum InviteError { notFound, used, expired, alreadyMember }

class InviteFailure implements Exception {
  const InviteFailure(this.type);

  final InviteError type;

  String get message => switch (type) {
    InviteError.notFound => 'Không tìm thấy mã mời. Kiểm tra lại 8 ký tự.',
    InviteError.used => 'Mã mời này đã được dùng. Nhờ phụ huynh chính tạo mã mới.',
    InviteError.expired => 'Mã mời đã hết hạn (24 giờ). Nhờ phụ huynh chính tạo mã mới.',
    InviteError.alreadyMember => 'Bạn đã là phụ huynh của bé này rồi.',
  };
}

/// Bước 8: phụ huynh chính mời phụ huynh phụ, phân quyền Chỉ xem / Được sửa luật.
abstract interface class FamilyRepository {
  /// Phụ huynh chính tạo mã mời cho [child] với quyền [role] (editor / viewer).
  Future<String> createInvite(ChildProfile child, ParentRole role);

  Future<InviteInfo> lookupInvite(String code);

  /// Phụ huynh phụ nhận lời mời -> được thêm vào hồ sơ trẻ.
  Future<void> acceptInvite(InviteInfo invite);

  /// Phụ huynh chính đổi quyền của phụ huynh phụ.
  Future<void> changeRole(String childId, String uid, ParentRole role);

  /// Phụ huynh chính xóa phụ huynh phụ, hoặc phụ huynh phụ tự rời ([uid] = chính mình).
  Future<void> removeParent(String childId, String uid);
}

class FirestoreFamilyRepository implements FamilyRepository {
  FirestoreFamilyRepository({
    required FirebaseFirestore Function() firestore,
    required this._auth,
    required this._firebaseReady,
  }) : _firestoreOf = firestore;

  final FirebaseFirestore Function() _firestoreOf;
  final AuthRepository _auth;
  final bool _firebaseReady;

  static const _timeout = Duration(seconds: 15);

  FirebaseFirestore get _db => _firestoreOf();

  ({String uid, String name}) _me() {
    if (!_firebaseReady) throw const DataFailure(DataErrorType.firebaseNotConfigured);
    final user = _auth.currentUser;
    if (user == null || user.isAnonymous) throw const DataFailure(DataErrorType.permissionDenied);
    final name = (user.displayName?.trim().isNotEmpty ?? false) ? user.displayName!.trim() : user.email;
    return (uid: user.uid, name: name);
  }

  DocumentReference<Map<String, dynamic>> _child(String childId) =>
      _db.collection(FirestoreSchema.children).doc(childId);

  @override
  Future<String> createInvite(ChildProfile child, ParentRole role) async {
    final me = _me();
    if (role == ParentRole.owner) throw ArgumentError('Không mời thêm phụ huynh chính');
    for (var attempt = 0; attempt < 5; attempt++) {
      final code = InviteCode.generate();
      final batch = _db.batch()
        ..set(_db.collection(FirestoreSchema.parentInvites).doc(code), {
          InviteFields.childId: child.id,
          InviteFields.childName: child.name,
          InviteFields.role: role.key,
          InviteFields.createdBy: me.uid,
          InviteFields.createdByName: me.name,
          InviteFields.createdAt: FieldValue.serverTimestamp(),
          InviteFields.usedBy: null,
          InviteFields.usedAt: null,
        })
        // Lưu tên phụ huynh chính để phụ huynh phụ thấy "ai đang quản lý cùng"
        ..update(_child(child.id), {'${ChildFields.parentNames}.${me.uid}': me.name});
      try {
        await batch.commit().timeout(_timeout);
        return code;
      } on TimeoutException {
        throw const DataFailure(DataErrorType.network);
      } on FirebaseException catch (e) {
        // Trùng mã (đã có người tạo) -> Rules từ chối, thử mã khác
        if (e.code != 'permission-denied' || attempt == 4) throw mapDataError(e);
      }
    }
    throw const DataFailure(DataErrorType.unknown);
  }

  @override
  Future<InviteInfo> lookupInvite(String code) async {
    _me();
    final DocumentSnapshot<Map<String, dynamic>> snapshot;
    try {
      snapshot = await _db
          .collection(FirestoreSchema.parentInvites)
          .doc(code)
          .get(const GetOptions(source: Source.server))
          .timeout(_timeout);
    } on TimeoutException {
      throw const DataFailure(DataErrorType.network);
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') throw const InviteFailure(InviteError.expired);
      throw mapDataError(e);
    }
    final data = snapshot.data();
    if (!snapshot.exists || data == null) throw const InviteFailure(InviteError.notFound);
    final createdAt = (data[InviteFields.createdAt] as Timestamp?)?.toDate();
    return InviteInfo(
      code: code,
      childId: data[InviteFields.childId] as String,
      childName: (data[InviteFields.childName] as String?) ?? '',
      role: ParentRole.fromKey(data[InviteFields.role] as String?),
      createdByName: (data[InviteFields.createdByName] as String?) ?? 'Phụ huynh',
      isUsed: data[InviteFields.usedBy] != null,
      isExpired: createdAt != null &&
          DateTime.now().difference(createdAt) > const Duration(hours: InviteCode.validHours),
    );
  }

  @override
  Future<void> acceptInvite(InviteInfo invite) async {
    final me = _me();
    if (invite.isUsed) throw const InviteFailure(InviteError.used);
    if (invite.isExpired) throw const InviteFailure(InviteError.expired);
    // Hai thao tác trong 1 batch: Security Rules kiểm tra chéo (mã mời <-> hồ sơ trẻ)
    final batch = _db.batch()
      ..update(_child(invite.childId), {
        ChildFields.parentIds: FieldValue.arrayUnion([me.uid]),
        '${ChildFields.parentRoles}.${me.uid}': invite.role.key,
        '${ChildFields.parentNames}.${me.uid}': me.name,
        ChildFields.joinInvite: invite.code,
      })
      ..update(_db.collection(FirestoreSchema.parentInvites).doc(invite.code), {
        InviteFields.usedBy: me.uid,
        InviteFields.usedAt: FieldValue.serverTimestamp(),
      });
    try {
      await batch.commit().timeout(_timeout);
    } on TimeoutException {
      throw const DataFailure(DataErrorType.network);
    } catch (e) {
      throw mapDataError(e);
    }
  }

  @override
  Future<void> changeRole(String childId, String uid, ParentRole role) async {
    _me();
    try {
      await _child(childId).update({'${ChildFields.parentRoles}.$uid': role.key}).timeout(_timeout);
    } on TimeoutException {
      return;
    } catch (e) {
      throw mapDataError(e);
    }
  }

  @override
  Future<void> removeParent(String childId, String uid) async {
    _me();
    try {
      await _child(childId).update({
        ChildFields.parentIds: FieldValue.arrayRemove([uid]),
        '${ChildFields.parentRoles}.$uid': FieldValue.delete(),
        '${ChildFields.parentNames}.$uid': FieldValue.delete(),
      }).timeout(_timeout);
    } on TimeoutException {
      return;
    } catch (e) {
      throw mapDataError(e);
    }
  }
}

@Riverpod(keepAlive: true)
FamilyRepository familyRepository(Ref ref) => FirestoreFamilyRepository(
  firestore: () => ref.read(firestoreProvider),
  auth: ref.watch(authRepositoryProvider),
  firebaseReady: ref.watch(firebaseReadyProvider),
);
