import 'dart:async';
import 'dart:io' show Platform;

import 'package:battery_plus/battery_plus.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../../../core/firebase/firestore_schema.dart';
import '../../../core/storage/preferences_provider.dart';
import '../../auth/data/auth_repository.dart';
import '../domain/pairing_code.dart';

part 'device_link_repository.g.dart';

abstract interface class DeviceLinkRepository {
  LinkedChild? get currentLink;

  Stream<LinkedChild?> watchLinkedChild();

  Future<PairingInfo> lookupPairingCode(String code);

  Future<LinkedChild> linkThisDevice(PairingInfo info);

  Future<void> reportOnline(LinkedChild link);

  Stream<bool> observeLinkActive(LinkedChild link);

  /// Hỏi server 1 lần (dùng trong tác vụ nền): `true` còn liên kết, `false` bố mẹ đã gỡ,
  /// `null` chưa biết (mất mạng, lỗi).
  Future<bool?> checkLinkActive(LinkedChild link);

  Future<void> clearLocalLink();
}

class FirestoreDeviceLinkRepository implements DeviceLinkRepository {
  FirestoreDeviceLinkRepository({
    required FirebaseFirestore Function() firestore,
    required this._authRepository,
    required this._prefs,
    required this._firebaseReady,
  }) : _firestoreOf = firestore;

  // Lấy Firestore khi cần, để app không lỗi lúc chưa cấu hình Firebase
  final FirebaseFirestore Function() _firestoreOf;
  late final FirebaseFirestore _firestore = _firestoreOf();
  final AuthRepository _authRepository;
  final SharedPreferencesWithCache _prefs;
  final bool _firebaseReady;

  final _linkController = StreamController<LinkedChild?>.broadcast();
  final _battery = Battery();
  final _deviceInfo = DeviceInfoPlugin();

  @override
  LinkedChild? get currentLink {
    final childId = _prefs.getString(PrefKeys.linkedChildId);
    final deviceId = _prefs.getString(PrefKeys.linkedDeviceId);
    if (childId == null || deviceId == null) return null;
    return LinkedChild(
      childId: childId,
      childName: _prefs.getString(PrefKeys.linkedChildName) ?? '',
      deviceId: deviceId,
    );
  }

  @override
  Stream<LinkedChild?> watchLinkedChild() async* {
    yield currentLink;
    yield* _linkController.stream;
  }

  void _ensureReady() {
    if (!_firebaseReady) throw const DataFailure(DataErrorType.firebaseNotConfigured);
  }

  DocumentReference<Map<String, dynamic>> _deviceRef(String childId, String deviceId) =>
      _firestore
          .collection(FirestoreSchema.children)
          .doc(childId)
          .collection(FirestoreSchema.devices)
          .doc(deviceId);

  @override
  Future<PairingInfo> lookupPairingCode(String code) async {
    _ensureReady();
    try {
      await _authRepository.signInAnonymously();
      final snapshot = await _firestore
          .collection(FirestoreSchema.pairingCodes)
          .doc(code)
          .get(const GetOptions(source: Source.server));
      if (!snapshot.exists) throw const DataFailure(DataErrorType.notFound);
      final data = snapshot.data()!;
      final childId = data[PairingFields.childId] as String?;
      if (childId == null) throw const DataFailure(DataErrorType.notFound);
      return PairingInfo(
        code: code,
        childId: childId,
        childName: (data[PairingFields.childName] as String?) ?? '',
        isUsed: data[PairingFields.usedBy] != null,
      );
    } catch (e) {
      throw mapDataError(e);
    }
  }

  @override
  Future<LinkedChild> linkThisDevice(PairingInfo info) async {
    _ensureReady();
    try {
      final user = await _authRepository.signInAnonymously();
      final uid = user.uid;
      final meta = await _readDeviceMeta();
      final battery = await _readBatteryPercent();

      final deviceRef = _deviceRef(info.childId, uid);
      final codeRef = _firestore.collection(FirestoreSchema.pairingCodes).doc(info.code);

      final batch = _firestore.batch()
        ..set(deviceRef, {
          DeviceFields.name: meta.defaultName,
          DeviceFields.manufacturer: meta.manufacturer,
          DeviceFields.model: meta.model,
          DeviceFields.androidVersion: meta.androidVersion,
          DeviceFields.sdkInt: meta.sdkInt,
          DeviceFields.batteryPercent: battery,
          DeviceFields.lastOnlineAt: FieldValue.serverTimestamp(),
          DeviceFields.linkedAt: FieldValue.serverTimestamp(),
          DeviceFields.pairingCode: info.code,
        })
        ..update(codeRef, {
          PairingFields.usedBy: uid,
          PairingFields.usedAt: FieldValue.serverTimestamp(),
        });

      try {
        await batch.commit().timeout(const Duration(seconds: 15));
      } on TimeoutException {
        // Mạng chập chờn: lưu liên kết trước, nếu server từ chối observeLinkActive sẽ tự gỡ
      }

      final link = LinkedChild(
        childId: info.childId,
        childName: info.childName,
        deviceId: uid,
      );
      await _prefs.setString(PrefKeys.linkedChildId, link.childId);
      await _prefs.setString(PrefKeys.linkedChildName, link.childName);
      await _prefs.setString(PrefKeys.linkedDeviceId, link.deviceId);
      _linkController.add(link);
      return link;
    } catch (e) {
      throw mapDataError(e);
    }
  }

  @override
  Future<void> reportOnline(LinkedChild link) async {
    if (!_firebaseReady) return;
    try {
      final battery = await _readBatteryPercent();
      await _deviceRef(link.childId, link.deviceId).update({
        DeviceFields.batteryPercent: battery,
        DeviceFields.lastOnlineAt: FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Không cập nhật được trạng thái online của máy trẻ: $e');
    }
  }

  @override
  Stream<bool> observeLinkActive(LinkedChild link) {
    if (!_firebaseReady) return const Stream.empty();
    return _deviceRef(link.childId, link.deviceId)
        .snapshots(includeMetadataChanges: true)
        .transform(
          StreamTransformer<DocumentSnapshot<Map<String, dynamic>>, bool>.fromHandlers(
            handleData: (snapshot, sink) {
              if (snapshot.exists || !snapshot.metadata.isFromCache) {
                sink.add(snapshot.exists);
              }
            },
            handleError: (error, _, sink) {
              debugPrint('Lỗi theo dõi trạng thái liên kết: $error');
            },
          ),
        )
        .distinct();
  }

  @override
  Future<bool?> checkLinkActive(LinkedChild link) async {
    if (!_firebaseReady) return null;
    try {
      final snapshot = await _deviceRef(link.childId, link.deviceId)
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 15));
      return snapshot.exists;
    } catch (e) {
      debugPrint('Không kiểm tra được trạng thái liên kết: $e');
      return null;
    }
  }

  @override
  Future<void> clearLocalLink() async {
    await _prefs.remove(PrefKeys.linkedChildId);
    await _prefs.remove(PrefKeys.linkedChildName);
    await _prefs.remove(PrefKeys.linkedDeviceId);
    _linkController.add(null);
  }

  Future<int?> _readBatteryPercent() async {
    try {
      final level = await _battery.batteryLevel;
      return (level >= 0 && level <= 100) ? level : null;
    } catch (_) {
      return null;
    }
  }

  Future<_DeviceMeta> _readDeviceMeta() async {
    if (!kIsWeb && Platform.isAndroid) {
      final android = await _deviceInfo.androidInfo;
      final manufacturer = android.manufacturer.isNotEmpty
          ? '${android.manufacturer[0].toUpperCase()}${android.manufacturer.substring(1)}'
          : 'Android';
      final model = android.model;
      final combined = model.toLowerCase().startsWith(manufacturer.toLowerCase())
          ? model
          : '$manufacturer $model';
      return _DeviceMeta(
        defaultName: combined.length > 40 ? combined.substring(0, 40) : combined,
        manufacturer: manufacturer,
        model: model,
        androidVersion: android.version.release,
        sdkInt: android.version.sdkInt,
      );
    }
    return const _DeviceMeta(
      defaultName: 'Thiết bị của con',
      manufacturer: 'Unknown',
      model: 'Unknown',
      androidVersion: '0',
      sdkInt: 0,
    );
  }
}

class _DeviceMeta {
  const _DeviceMeta({
    required this.defaultName,
    required this.manufacturer,
    required this.model,
    required this.androidVersion,
    required this.sdkInt,
  });

  final String defaultName;
  final String manufacturer;
  final String model;
  final String androidVersion;
  final int sdkInt;
}

@Riverpod(keepAlive: true)
DeviceLinkRepository deviceLinkRepository(Ref ref) => FirestoreDeviceLinkRepository(
  firestore: () => ref.read(firestoreProvider),
  authRepository: ref.watch(authRepositoryProvider),
  prefs: ref.watch(sharedPreferencesProvider),
  firebaseReady: ref.watch(firebaseReadyProvider),
);

@riverpod
Stream<LinkedChild?> linkedChild(Ref ref) =>
    ref.watch(deviceLinkRepositoryProvider).watchLinkedChild();
