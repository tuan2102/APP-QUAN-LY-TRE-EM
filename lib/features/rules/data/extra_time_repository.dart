import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../../../core/firebase/firestore_schema.dart';
import '../../auth/data/auth_repository.dart';
import '../../devices/domain/pairing_code.dart';
import '../../usage/domain/app_usage.dart';
import '../domain/extra_time_request.dart';

part 'extra_time_repository.g.dart';

/// "Xin thêm thời gian": `children/{childId}/requests/{id}`.
abstract interface class ExtraTimeRepository {
  /// Máy trẻ gửi yêu cầu (áp dụng cho hôm nay).
  Future<void> create(
    LinkedChild link, {
    required int minutes,
    required String reason,
    String? packageName,
    String? appName,
  });

  /// Các yêu cầu của một ngày (máy trẻ theo dõi kết quả).
  Stream<List<ExtraTimeRequest>> watchDay(String childId, String date);

  Future<List<ExtraTimeRequest>?> fetchDay(String childId, String date);

  /// Phụ huynh: 30 yêu cầu gần nhất (đang chờ lên đầu).
  Stream<List<ExtraTimeRequest>> watchRecent(String childId);

  /// Phụ huynh: các yêu cầu đang chờ.
  Stream<List<ExtraTimeRequest>> watchPending(String childId);

  /// Phụ huynh: Đồng ý / Từ chối.
  Future<void> respond(String childId, String requestId, {required bool approve, String? responderName});
}

class FirestoreExtraTimeRepository implements ExtraTimeRepository {
  FirestoreExtraTimeRepository({
    required FirebaseFirestore Function() firestore,
    required this._auth,
    required this._firebaseReady,
    DateTime Function()? clock,
  }) : _firestoreOf = firestore,
       _clock = clock ?? DateTime.now;

  final FirebaseFirestore Function() _firestoreOf;
  final AuthRepository _auth;
  final bool _firebaseReady;
  final DateTime Function() _clock;

  static const _timeout = Duration(seconds: 15);

  CollectionReference<Map<String, dynamic>> _col(String childId) => _firestoreOf()
      .collection(FirestoreSchema.children)
      .doc(childId)
      .collection(FirestoreSchema.requests);

  void _ensureReady() {
    if (!_firebaseReady) throw const DataFailure(DataErrorType.firebaseNotConfigured);
  }

  static List<ExtraTimeRequest> _parse(QuerySnapshot<Map<String, dynamic>> snapshot) {
    final list = snapshot.docs.map((d) => ExtraTimeRequest.fromMap(d.id, d.data())).nonNulls.toList()
      ..sort((a, b) {
        // Đang chờ lên đầu, sau đó mới nhất trước
        if (a.isPending != b.isPending) return a.isPending ? -1 : 1;
        return (b.createdAt ?? DateTime(9999)).compareTo(a.createdAt ?? DateTime(9999));
      });
    return list;
  }

  @override
  Future<void> create(
    LinkedChild link, {
    required int minutes,
    required String reason,
    String? packageName,
    String? appName,
  }) async {
    _ensureReady();
    final trimmed = reason.trim();
    final data = {
      RequestFields.deviceId: link.deviceId,
      RequestFields.minutes: minutes,
      RequestFields.reason: trimmed.length > extraTimeReasonMaxLength
          ? trimmed.substring(0, extraTimeReasonMaxLength)
          : trimmed,
      RequestFields.date: UsageDay.keyOf(_clock()),
      RequestFields.status: RequestStatus.pending.key,
      RequestFields.packageName: packageName,
      RequestFields.appName: appName,
      RequestFields.createdAt: FieldValue.serverTimestamp(),
      RequestFields.respondedBy: null,
      RequestFields.respondedByName: null,
      RequestFields.respondedAt: null,
    };
    try {
      await _col(link.childId).add(data).timeout(_timeout);
    } on TimeoutException {
      // Đã nằm trong hàng đợi của Firestore, tự gửi khi có mạng
      return;
    } catch (e) {
      throw mapDataError(e);
    }
  }

  @override
  Stream<List<ExtraTimeRequest>> watchDay(String childId, String date) {
    if (!_firebaseReady) return Stream.value(const []);
    // Lọc 1 trường bằng nhau -> không cần tạo chỉ mục riêng
    return _col(childId)
        .where(RequestFields.date, isEqualTo: date)
        .snapshots()
        .map(_parse)
        .handleError((Object e) => throw mapDataError(e));
  }

  @override
  Future<List<ExtraTimeRequest>?> fetchDay(String childId, String date) async {
    if (!_firebaseReady) return null;
    try {
      final snapshot = await _col(childId)
          .where(RequestFields.date, isEqualTo: date)
          .get(const GetOptions(source: Source.server))
          .timeout(_timeout);
      return _parse(snapshot);
    } catch (_) {
      return null;
    }
  }

  @override
  Stream<List<ExtraTimeRequest>> watchRecent(String childId) {
    if (!_firebaseReady) return Stream.value(const []);
    return _col(childId)
        .orderBy(RequestFields.createdAt, descending: true)
        .limit(30)
        .snapshots()
        .map(_parse)
        .handleError((Object e) => throw mapDataError(e));
  }

  @override
  Stream<List<ExtraTimeRequest>> watchPending(String childId) {
    if (!_firebaseReady) return Stream.value(const []);
    return _col(childId)
        .where(RequestFields.status, isEqualTo: RequestStatus.pending.key)
        .snapshots()
        .map(_parse)
        .handleError((Object e) => throw mapDataError(e));
  }

  @override
  Future<void> respond(String childId, String requestId, {required bool approve, String? responderName}) async {
    _ensureReady();
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const DataFailure(DataErrorType.permissionDenied);
    try {
      await _col(childId)
          .doc(requestId)
          .update({
            RequestFields.status: (approve ? RequestStatus.approved : RequestStatus.denied).key,
            RequestFields.respondedBy: uid,
            RequestFields.respondedByName: responderName,
            RequestFields.respondedAt: FieldValue.serverTimestamp(),
          })
          .timeout(_timeout);
    } on TimeoutException {
      return;
    } catch (e) {
      throw mapDataError(e);
    }
  }
}

@Riverpod(keepAlive: true)
ExtraTimeRepository extraTimeRepository(Ref ref) => FirestoreExtraTimeRepository(
  firestore: () => ref.read(firestoreProvider),
  auth: ref.watch(authRepositoryProvider),
  firebaseReady: ref.watch(firebaseReadyProvider),
);

/// Phụ huynh: yêu cầu gần đây của một trẻ.
@riverpod
Stream<List<ExtraTimeRequest>> recentRequests(Ref ref, String childId) =>
    ref.watch(extraTimeRepositoryProvider).watchRecent(childId);

/// Phụ huynh: số yêu cầu đang chờ của một trẻ (hiện huy hiệu).
@riverpod
Stream<List<ExtraTimeRequest>> pendingRequests(Ref ref, String childId) =>
    ref.watch(extraTimeRepositoryProvider).watchPending(childId);
