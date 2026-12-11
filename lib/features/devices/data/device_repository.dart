import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../../../core/firebase/firestore_schema.dart';
import '../../auth/data/auth_repository.dart';
import '../../children/domain/child_profile.dart';
import '../domain/pairing_code.dart';

part 'device_repository.g.dart';

abstract interface class DeviceRepository {
  Future<String> createPairingCode(ChildProfile child);

  Stream<PairingCodeStatus> observePairingCode(String code);

  Future<void> deletePairingCode(String code);

  Stream<List<ChildDevice>> observeDevices(String childId);

  Future<ChildDevice> getDevice(String childId, String deviceId);

  Future<void> renameDevice({
    required String childId,
    required String deviceId,
    required String newName,
  });

  Future<void> unlinkDevice({required String childId, required String deviceId});
}

class FirestoreDeviceRepository implements DeviceRepository {
  FirestoreDeviceRepository({
    required FirebaseFirestore Function() firestore,
    required this._authRepository,
    required this._firebaseReady,
  }) : _firestoreOf = firestore;

  // Lấy Firestore khi cần, để app không lỗi lúc chưa cấu hình Firebase
  final FirebaseFirestore Function() _firestoreOf;
  late final FirebaseFirestore _firestore = _firestoreOf();
  final AuthRepository _authRepository;
  final bool _firebaseReady;

  static const _maxCodeAttempts = 3;
  static const _writeTimeout = Duration(seconds: 8);

  CollectionReference<Map<String, dynamic>> get _pairingCodes =>
      _firestore.collection(FirestoreSchema.pairingCodes);

  CollectionReference<Map<String, dynamic>> _devicesOf(String childId) =>
      _firestore.collection(FirestoreSchema.children).doc(childId).collection(FirestoreSchema.devices);

  void _ensureReady() {
    if (!_firebaseReady) throw const DataFailure(DataErrorType.firebaseNotConfigured);
  }

  @override
  Future<String> createPairingCode(ChildProfile child) async {
    _ensureReady();
    final uid = _authRepository.currentUser?.uid;
    if (uid == null) throw const DataFailure(DataErrorType.permissionDenied);

    Object? lastError;
    for (var attempt = 0; attempt < _maxCodeAttempts; attempt++) {
      final code = PairingCode.generate();
      final ref = _pairingCodes.doc(code);
      try {
        await ref.set({
          PairingFields.childId: child.id,
          PairingFields.childName: child.name,
          PairingFields.createdBy: uid,
          PairingFields.createdAt: FieldValue.serverTimestamp(),
          PairingFields.usedBy: null,
          PairingFields.usedAt: null,
        }).timeout(_writeTimeout);
        return code;
      } on TimeoutException {
        unawaited(ref.delete().catchError((_) {}));
        throw const DataFailure(DataErrorType.network);
      } on FirebaseException catch (e) {
        if (e.code != 'permission-denied') throw mapDataError(e);
        lastError = e;
      }
    }
    throw mapDataError(lastError ?? const DataFailure(DataErrorType.unknown));
  }

  @override
  Stream<PairingCodeStatus> observePairingCode(String code) {
    if (!_firebaseReady) return const Stream.empty();
    return _pairingCodes.doc(code).snapshots().map((snapshot) {
      if (!snapshot.exists) return const PairingGone();
      final usedBy = snapshot.data()?[PairingFields.usedBy] as String?;
      if (usedBy != null) return PairingUsed(usedBy);
      return const PairingWaiting();
    }).handleError((Object e) => throw mapDataError(e));
  }

  @override
  Future<void> deletePairingCode(String code) async {
    if (!_firebaseReady) return;
    try {
      await _pairingCodes.doc(code).delete();
    } catch (e) {
      debugPrint('Không xóa được mã liên kết $code: $e');
    }
  }

  @override
  Stream<List<ChildDevice>> observeDevices(String childId) {
    if (!_firebaseReady) return Stream.value(const []);
    return _devicesOf(childId).snapshots().map((snapshot) {
      final devices = snapshot.docs.map(_fromDoc).whereType<ChildDevice>().toList()
        ..sort((a, b) {
          final ta = a.linkedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final tb = b.linkedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          return ta.compareTo(tb);
        });
      return devices;
    }).handleError((Object e) => throw mapDataError(e));
  }

  @override
  Future<ChildDevice> getDevice(String childId, String deviceId) async {
    _ensureReady();
    try {
      final snapshot = await _devicesOf(childId).doc(deviceId).get();
      final device = _fromDoc(snapshot);
      if (device == null) throw const DataFailure(DataErrorType.notFound);
      return device;
    } catch (e) {
      throw mapDataError(e);
    }
  }

  @override
  Future<void> renameDevice({
    required String childId,
    required String deviceId,
    required String newName,
  }) async {
    _ensureReady();
    try {
      await _devicesOf(childId)
          .doc(deviceId)
          .update({DeviceFields.name: newName.trim()})
          .timeout(_writeTimeout);
    } on TimeoutException {
      // Firestore vẫn tự đồng bộ khi có mạng
    } catch (e) {
      throw mapDataError(e);
    }
  }

  @override
  Future<void> unlinkDevice({required String childId, required String deviceId}) async {
    _ensureReady();
    try {
      await _devicesOf(childId).doc(deviceId).delete().timeout(_writeTimeout);
    } on TimeoutException {
      // Firestore vẫn tự đồng bộ khi có mạng
    } catch (e) {
      throw mapDataError(e);
    }
  }

  ChildDevice? _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    if (!doc.exists) return null;
    final data = doc.data();
    if (data == null) return null;
    final name = data[DeviceFields.name] as String?;
    if (name == null) return null;

    DateTime? parseTs(String key) {
      final value = data[key];
      return value is Timestamp ? value.toDate() : null;
    }

    return ChildDevice(
      id: doc.id,
      name: name,
      manufacturer: (data[DeviceFields.manufacturer] as String?) ?? '',
      model: (data[DeviceFields.model] as String?) ?? '',
      androidVersion: (data[DeviceFields.androidVersion] as String?) ?? '',
      sdkInt: (data[DeviceFields.sdkInt] as num?)?.toInt() ?? 0,
      batteryPercent: (data[DeviceFields.batteryPercent] as num?)?.toInt(),
      lastOnlineAt: parseTs(DeviceFields.lastOnlineAt),
      linkedAt: parseTs(DeviceFields.linkedAt),
    );
  }
}

@Riverpod(keepAlive: true)
DeviceRepository deviceRepository(Ref ref) => FirestoreDeviceRepository(
  firestore: () => ref.read(firestoreProvider),
  authRepository: ref.watch(authRepositoryProvider),
  firebaseReady: ref.watch(firebaseReadyProvider),
);

@riverpod
Stream<List<ChildDevice>> childDevices(Ref ref, String childId) =>
    ref.watch(deviceRepositoryProvider).observeDevices(childId);
