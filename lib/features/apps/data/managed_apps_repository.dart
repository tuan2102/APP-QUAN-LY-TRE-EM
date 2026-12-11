import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../../../core/firebase/firestore_schema.dart';
import '../../alerts/domain/child_alert.dart';
import '../../auth/data/auth_repository.dart';
import '../../devices/domain/pairing_code.dart';
import '../../usage/domain/app_usage.dart';
import '../domain/managed_app.dart';

part 'managed_apps_repository.g.dart';

/// Kết quả đồng bộ danh sách app từ máy trẻ.
class AppsSyncResult {
  const AppsSyncResult({required this.added, required this.updated, required this.newApps});

  final int added;
  final int updated;

  /// App mới cài sau lần đồng bộ đầu tiên (đã báo bố mẹ).
  final List<InstalledApp> newApps;
}

/// App trên máy trẻ: `children/{childId}/apps/{packageName}`.
abstract interface class ManagedAppsRepository {
  Stream<List<ManagedApp>> watchApps(String childId);

  Future<List<ManagedApp>?> fetchApps(String childId);

  /// Phụ huynh đổi trạng thái / luôn được phép / giới hạn riêng / nhóm.
  Future<void> updateApp(
    String childId,
    String packageName, {
    AppStatus? status,
    bool? alwaysAllowed,
    int? dailyLimitMinutes,
    bool clearLimit = false,
    AppCategory? category,
  });

  /// Máy trẻ đẩy danh sách app đã cài lên. App mới (sau lần đầu) -> cảnh báo bố mẹ,
  /// và chờ duyệt nếu [lockNewApps].
  Future<AppsSyncResult> syncInstalled(
    LinkedChild link,
    List<InstalledApp> installed, {
    required bool lockNewApps,
    required bool isFirstSync,
  });
}

class FirestoreManagedAppsRepository implements ManagedAppsRepository {
  FirestoreManagedAppsRepository({
    required FirebaseFirestore Function() firestore,
    required this._auth,
    required this._firebaseReady,
  }) : _firestoreOf = firestore;

  final FirebaseFirestore Function() _firestoreOf;
  final AuthRepository _auth;
  final bool _firebaseReady;

  static const _timeout = Duration(seconds: 20);

  /// Firestore giới hạn 500 thao tác / batch.
  static const _batchLimit = 400;

  CollectionReference<Map<String, dynamic>> _col(String childId) => _firestoreOf()
      .collection(FirestoreSchema.children)
      .doc(childId)
      .collection(FirestoreSchema.apps);

  static List<ManagedApp> _parse(QuerySnapshot<Map<String, dynamic>> snapshot) =>
      snapshot.docs.map((d) => ManagedApp.fromMap(d.id, d.data())).nonNulls.toList()
        ..sort((a, b) => a.appName.toLowerCase().compareTo(b.appName.toLowerCase()));

  @override
  Stream<List<ManagedApp>> watchApps(String childId) {
    if (!_firebaseReady) return Stream.value(const []);
    return _col(childId).snapshots().map(_parse).handleError((Object e) => throw mapDataError(e));
  }

  @override
  Future<List<ManagedApp>?> fetchApps(String childId) async {
    if (!_firebaseReady) return null;
    try {
      return _parse(await _col(childId).get(const GetOptions(source: Source.server)).timeout(_timeout));
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> updateApp(
    String childId,
    String packageName, {
    AppStatus? status,
    bool? alwaysAllowed,
    int? dailyLimitMinutes,
    bool clearLimit = false,
    AppCategory? category,
  }) async {
    if (!_firebaseReady) throw const DataFailure(DataErrorType.firebaseNotConfigured);
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const DataFailure(DataErrorType.permissionDenied);
    final changes = <String, Object?>{
      AppFields.status: ?status?.key,
      AppFields.alwaysAllowed: ?alwaysAllowed,
      if (dailyLimitMinutes != null || clearLimit) AppFields.dailyLimitMinutes: clearLimit ? null : dailyLimitMinutes,
      AppFields.categoryOverride: ?category?.key,
      AppFields.updatedAt: FieldValue.serverTimestamp(),
      AppFields.updatedBy: uid,
    };
    try {
      await _col(childId).doc(packageName).update(changes).timeout(_timeout);
    } on TimeoutException {
      return;
    } catch (e) {
      throw mapDataError(e);
    }
  }

  @override
  Future<AppsSyncResult> syncInstalled(
    LinkedChild link,
    List<InstalledApp> installed, {
    required bool lockNewApps,
    required bool isFirstSync,
  }) async {
    if (!_firebaseReady) return const AppsSyncResult(added: 0, updated: 0, newApps: []);
    final col = _col(link.childId);
    final existingSnapshot = await col.get(const GetOptions(source: Source.server)).timeout(_timeout);
    final existing = {for (final d in existingSnapshot.docs) d.id: d.data()};
    final installedIds = installed.map((a) => a.packageName).toSet();

    final writes = <void Function(WriteBatch)>[];
    final newApps = <InstalledApp>[];
    var updated = 0;

    for (final app in installed) {
      final current = existing[app.packageName];
      if (current == null) {
        final isNew = !isFirstSync;
        if (isNew) newApps.add(app);
        writes.add(
          (batch) => batch.set(col.doc(app.packageName), {
            AppFields.appName: app.appName,
            AppFields.autoCategory: app.category.key,
            AppFields.icon: app.icon == null ? null : Blob(app.icon!),
            AppFields.installedAt: app.installedAt.millisecondsSinceEpoch,
            AppFields.firstSeenAt: FieldValue.serverTimestamp(),
            AppFields.uninstalled: false,
            AppFields.deviceId: link.deviceId,
            AppFields.status: (isNew && lockNewApps ? AppStatus.pending : AppStatus.allowed).key,
            AppFields.alwaysAllowed: false,
          }),
        );
        continue;
      }
      // Chỉ ghi khi thông tin trên máy thay đổi (đổi tên, cài lại sau khi gỡ, thiếu icon)
      final changed = current[AppFields.appName] != app.appName ||
          current[AppFields.autoCategory] != app.category.key ||
          current[AppFields.uninstalled] == true ||
          (current[AppFields.icon] == null && app.icon != null);
      if (changed) {
        updated++;
        writes.add(
          (batch) => batch.update(col.doc(app.packageName), {
            AppFields.appName: app.appName,
            AppFields.autoCategory: app.category.key,
            AppFields.icon: app.icon == null ? null : Blob(app.icon!),
            AppFields.installedAt: app.installedAt.millisecondsSinceEpoch,
            AppFields.uninstalled: false,
          }),
        );
      }
    }

    // App đã gỡ: đánh dấu (giữ lại luật bố mẹ đặt nếu trẻ cài lại)
    for (final entry in existing.entries) {
      if (!installedIds.contains(entry.key) && entry.value[AppFields.uninstalled] != true) {
        updated++;
        writes.add((batch) => batch.update(col.doc(entry.key), {AppFields.uninstalled: true}));
      }
    }

    // Báo bố mẹ có app mới
    final alerts = _firestoreOf()
        .collection(FirestoreSchema.children)
        .doc(link.childId)
        .collection(FirestoreSchema.alerts);
    for (final app in newApps) {
      writes.add(
        (batch) => batch.set(alerts.doc(), {
          AlertFields.type: AlertType.newApp.key,
          AlertFields.title: 'Máy của ${link.childName.isEmpty ? 'con' : link.childName} vừa cài app mới',
          AlertFields.message: lockNewApps
              ? '${app.appName} đang bị khóa, chờ bố mẹ duyệt trong mục Ứng dụng.'
              : '${app.appName} (${app.category.label}). Bố mẹ có thể chặn hoặc đặt giới hạn trong mục Ứng dụng.',
          AlertFields.packageName: app.packageName,
          AlertFields.deviceId: link.deviceId,
          AlertFields.createdAt: FieldValue.serverTimestamp(),
          AlertFields.isRead: false,
        }),
      );
    }

    for (var i = 0; i < writes.length; i += _batchLimit) {
      final batch = _firestoreOf().batch();
      for (final write in writes.skip(i).take(_batchLimit)) {
        write(batch);
      }
      await batch.commit().timeout(_timeout);
    }
    if (writes.isNotEmpty) {
      debugPrint('Đồng bộ app: thêm ${installed.length - (existing.length - updated).clamp(0, installed.length)}, '
          'cập nhật $updated, app mới ${newApps.length}');
    }
    return AppsSyncResult(
      added: installed.where((a) => !existing.containsKey(a.packageName)).length,
      updated: updated,
      newApps: newApps,
    );
  }
}

@Riverpod(keepAlive: true)
ManagedAppsRepository managedAppsRepository(Ref ref) => FirestoreManagedAppsRepository(
  firestore: () => ref.read(firestoreProvider),
  auth: ref.watch(authRepositoryProvider),
  firebaseReady: ref.watch(firebaseReadyProvider),
);

/// Danh sách app của một trẻ (phía phụ huynh).
@riverpod
Stream<List<ManagedApp>> managedApps(Ref ref, String childId) =>
    ref.watch(managedAppsRepositoryProvider).watchApps(childId);
