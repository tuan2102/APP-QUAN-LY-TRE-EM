import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../../../core/firebase/firestore_schema.dart';
import '../../devices/domain/pairing_code.dart';
import '../domain/child_alert.dart';

part 'alerts_repository.g.dart';

/// Cảnh báo gửi bố mẹ: `children/{childId}/alerts/{id}`.
abstract interface class AlertsRepository {
  /// Máy trẻ gửi nhiều cảnh báo cùng lúc (1 batch).
  Future<void> addAll(LinkedChild link, List<NewAlert> alerts);

  /// Phụ huynh: 50 cảnh báo mới nhất.
  Stream<List<ChildAlert>> watchAlerts(String childId);

  /// Phụ huynh: cảnh báo chưa đọc.
  Stream<List<ChildAlert>> watchUnread(String childId);

  /// Tác vụ nền máy phụ huynh: đọc 1 lần từ server; null nếu không đọc được.
  Future<List<ChildAlert>?> fetchUnread(String childId);

  Future<void> markRead(String childId, Iterable<String> alertIds);
}

class NewAlert {
  const NewAlert({required this.type, required this.title, required this.message, this.packageName});

  final AlertType type;
  final String title;
  final String message;
  final String? packageName;
}

class FirestoreAlertsRepository implements AlertsRepository {
  FirestoreAlertsRepository({required FirebaseFirestore Function() firestore, required this._firebaseReady})
    : _firestoreOf = firestore;

  final FirebaseFirestore Function() _firestoreOf;
  final bool _firebaseReady;

  static const _timeout = Duration(seconds: 15);

  CollectionReference<Map<String, dynamic>> _col(String childId) => _firestoreOf()
      .collection(FirestoreSchema.children)
      .doc(childId)
      .collection(FirestoreSchema.alerts);

  static List<ChildAlert> _parse(QuerySnapshot<Map<String, dynamic>> snapshot) =>
      snapshot.docs.map((d) => ChildAlert.fromMap(d.id, d.data())).nonNulls.toList()
        ..sort((a, b) => (b.createdAt ?? DateTime(9999)).compareTo(a.createdAt ?? DateTime(9999)));

  @override
  Future<void> addAll(LinkedChild link, List<NewAlert> alerts) async {
    if (!_firebaseReady || alerts.isEmpty) return;
    final batch = _firestoreOf().batch();
    for (final alert in alerts.take(400)) {
      batch.set(_col(link.childId).doc(), {
        AlertFields.type: alert.type.key,
        AlertFields.title: alert.title,
        AlertFields.message: alert.message,
        AlertFields.packageName: alert.packageName,
        AlertFields.deviceId: link.deviceId,
        AlertFields.createdAt: FieldValue.serverTimestamp(),
        AlertFields.isRead: false,
      });
    }
    await batch.commit().timeout(_timeout);
  }

  @override
  Stream<List<ChildAlert>> watchAlerts(String childId) {
    if (!_firebaseReady) return Stream.value(const []);
    return _col(childId)
        .orderBy(AlertFields.createdAt, descending: true)
        .limit(50)
        .snapshots()
        .map(_parse)
        .handleError((Object e) => throw mapDataError(e));
  }

  @override
  Stream<List<ChildAlert>> watchUnread(String childId) {
    if (!_firebaseReady) return Stream.value(const []);
    return _col(childId)
        .where(AlertFields.isRead, isEqualTo: false)
        .snapshots()
        .map(_parse)
        .handleError((Object e) => throw mapDataError(e));
  }

  @override
  Future<List<ChildAlert>?> fetchUnread(String childId) async {
    if (!_firebaseReady) return null;
    try {
      final snapshot = await _col(childId)
          .where(AlertFields.isRead, isEqualTo: false)
          .get(const GetOptions(source: Source.server))
          .timeout(_timeout);
      return _parse(snapshot);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> markRead(String childId, Iterable<String> alertIds) async {
    if (!_firebaseReady) return;
    final ids = alertIds.toList();
    if (ids.isEmpty) return;
    final batch = _firestoreOf().batch();
    for (final id in ids.take(400)) {
      batch.update(_col(childId).doc(id), {AlertFields.isRead: true});
    }
    try {
      await batch.commit().timeout(_timeout);
    } on TimeoutException {
      return;
    } catch (e) {
      throw mapDataError(e);
    }
  }
}

@Riverpod(keepAlive: true)
AlertsRepository alertsRepository(Ref ref) => FirestoreAlertsRepository(
  firestore: () => ref.read(firestoreProvider),
  firebaseReady: ref.watch(firebaseReadyProvider),
);

@riverpod
Stream<List<ChildAlert>> childAlerts(Ref ref, String childId) =>
    ref.watch(alertsRepositoryProvider).watchAlerts(childId);

@riverpod
Stream<List<ChildAlert>> unreadAlerts(Ref ref, String childId) =>
    ref.watch(alertsRepositoryProvider).watchUnread(childId);
