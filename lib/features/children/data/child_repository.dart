import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../../../core/firebase/firestore_schema.dart';
import '../../auth/data/auth_repository.dart';
import '../domain/child_profile.dart';

part 'child_repository.g.dart';

class SaveChildResult {
  const SaveChildResult({
    required this.childId,
    required this.isSynced,
    this.photoError,
  });

  final String childId;
  final bool isSynced;
  final DataFailure? photoError;
}

abstract interface class ChildRepository {
  Stream<List<ChildProfile>> observeChildren();

  Stream<ChildProfile?> observeChild(String childId);

  Future<ChildProfile> getChild(String childId);

  Future<SaveChildResult> saveChild({
    ChildProfile? existing,
    required ChildProfileInput input,
    required PhotoChange photo,
  });

  Future<void> deleteChild(ChildProfile child);
}

class FirestoreChildRepository implements ChildRepository {
  FirestoreChildRepository({
    required FirebaseFirestore Function() firestore,
    required FirebaseStorage Function() storage,
    required this._authRepository,
    required this._firebaseReady,
  }) : _firestoreOf = firestore,
       _storageOf = storage;

  // Lấy Firestore/Storage khi cần, để app không lỗi lúc chưa cấu hình Firebase
  final FirebaseFirestore Function() _firestoreOf;
  final FirebaseStorage Function() _storageOf;
  late final FirebaseFirestore _firestore = _firestoreOf();
  late final FirebaseStorage _storage = _storageOf();
  final AuthRepository _authRepository;
  final bool _firebaseReady;

  static const _writeTimeout = Duration(seconds: 8);
  static const _deleteBatchSize = 200;

  CollectionReference<Map<String, dynamic>> get _childrenCol =>
      _firestore.collection(FirestoreSchema.children);

  void _ensureReady() {
    if (!_firebaseReady) {
      throw const DataFailure(DataErrorType.firebaseNotConfigured);
    }
  }

  String _requireUid() {
    final uid = _authRepository.currentUser?.uid;
    if (uid == null) throw const DataFailure(DataErrorType.permissionDenied);
    return uid;
  }

  @override
  Stream<List<ChildProfile>> observeChildren() {
    if (!_firebaseReady) return Stream.value(const []);
    return _authRepository.watchAuthState().asyncExpand((user) {
      if (user == null || user.isAnonymous) {
        return Stream.value(const <ChildProfile>[]);
      }
      final uid = user.uid;
      return _childrenCol
          .where(ChildFields.parentIds, arrayContains: uid)
          .snapshots()
          .map((snapshot) {
            final children = snapshot.docs
                .map(_fromDoc)
                .whereType<ChildProfile>()
                .toList()
              ..sort((a, b) {
                final byDate = a.birthDate.compareTo(b.birthDate);
                return byDate != 0 ? byDate : a.name.compareTo(b.name);
              });
            return children;
          })
          .handleError((Object error) {
            throw mapDataError(error);
          });
    });
  }

  @override
  Stream<ChildProfile?> observeChild(String childId) {
    if (!_firebaseReady) return Stream.value(null);
    return _childrenCol.doc(childId).snapshots().transform(
      StreamTransformer.fromHandlers(
        handleData: (snapshot, sink) => sink.add(_fromDoc(snapshot)),
        handleError: (error, stackTrace, sink) {
          final mapped = mapDataError(error);
          if (mapped.type == DataErrorType.permissionDenied ||
              mapped.type == DataErrorType.notFound) {
            sink.add(null);
            sink.close();
          } else {
            sink.addError(mapped, stackTrace);
          }
        },
      ),
    );
  }

  @override
  Future<ChildProfile> getChild(String childId) async {
    _ensureReady();
    try {
      final snapshot = await _childrenCol.doc(childId).get();
      final child = _fromDoc(snapshot);
      if (child == null) throw const DataFailure(DataErrorType.notFound);
      return child;
    } catch (e) {
      throw mapDataError(e);
    }
  }

  @override
  Future<SaveChildResult> saveChild({
    ChildProfile? existing,
    required ChildProfileInput input,
    required PhotoChange photo,
  }) async {
    _ensureReady();
    try {
      final uid = _requireUid();
      final docRef = existing == null ? _childrenCol.doc() : _childrenCol.doc(existing.id);

      final profileData = <String, Object?>{
        ChildFields.name: input.name,
        ChildFields.birthDate: formatIsoDate(input.birthDate),
        ChildFields.gender: input.gender.storageKey,
        ChildFields.updatedAt: FieldValue.serverTimestamp(),
      };
      const removePhotoData = <String, Object?>{
        ChildFields.photoUrl: null,
        ChildFields.photoPath: null,
      };

      bool isSynced;
      if (existing == null) {
        final newData = <String, Object?>{
          ...profileData,
          ...removePhotoData,
          ChildFields.ownerId: uid,
          ChildFields.parentIds: [uid],
          ChildFields.parentRoles: <String, String>{},
          ChildFields.parentNames: {
            uid: _authRepository.currentUser?.displayName ?? _authRepository.currentUser?.email ?? 'Phụ huynh',
          },
          ChildFields.createdAt: FieldValue.serverTimestamp(),
        };
        isSynced = await _awaitOrQueued(docRef.set(newData));
      } else {
        final updateData = photo is RemovePhoto ? {...profileData, ...removePhotoData} : profileData;
        isSynced = await _awaitOrQueued(docRef.update(updateData));
      }

      DataFailure? photoError;
      switch (photo) {
        case KeepPhoto():
          photoError = null;
        case RemovePhoto():
          if (existing?.photoPath != null) {
            _deleteFileInBackground(existing!.photoPath!);
          }
        case ReplacePhoto(:final bytes):
          if (isSynced) {
            photoError = await _uploadPhoto(docRef, bytes, oldPath: existing?.photoPath);
          } else {
            photoError = const DataFailure(DataErrorType.network);
          }
      }

      return SaveChildResult(childId: docRef.id, isSynced: isSynced, photoError: photoError);
    } catch (e) {
      throw mapDataError(e);
    }
  }

  Future<bool> _awaitOrQueued(Future<void> future) async {
    try {
      await future.timeout(_writeTimeout);
      return true;
    } on TimeoutException {
      return false;
    }
  }

  Future<DataFailure?> _uploadPhoto(
    DocumentReference<Map<String, dynamic>> docRef,
    Uint8List bytes, {
    String? oldPath,
  }) async {
    try {
      final path = FirestoreSchema.childAvatarPath(
        docRef.id,
        DateTime.now().millisecondsSinceEpoch,
      );
      final ref = _storage.ref().child(path);
      await ref.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
      final url = await ref.getDownloadURL();
      await _awaitOrQueued(
        docRef.update({
          ChildFields.photoUrl: url,
          ChildFields.photoPath: path,
          ChildFields.updatedAt: FieldValue.serverTimestamp(),
        }),
      );
      if (oldPath != null) _deleteFileInBackground(oldPath);
      return null;
    } catch (e) {
      debugPrint('Không tải được ảnh đại diện: $e');
      return mapDataError(e);
    }
  }

  void _deleteFileInBackground(String path) {
    _storage.ref().child(path).delete().catchError((Object e) {
      debugPrint('Không xóa được ảnh cũ $path: $e');
    });
  }

  @override
  Future<void> deleteChild(ChildProfile child) async {
    _ensureReady();
    try {
      if (!child.isOwnedBy(_requireUid())) {
        throw const DataFailure(DataErrorType.permissionDenied);
      }
      final docRef = _childrenCol.doc(child.id);
      for (final sub in FirestoreSchema.childSubcollections) {
        await _deleteCollection(docRef.collection(sub));
      }
      if (child.photoPath != null) {
        await _deleteFile(child.photoPath!);
      }
      await docRef.delete();
    } catch (e) {
      throw mapDataError(e);
    }
  }

  Future<void> _deleteCollection(CollectionReference<Map<String, dynamic>> col) async {
    while (true) {
      final snapshot = await col.limit(_deleteBatchSize).get(const GetOptions(source: Source.server));
      if (snapshot.docs.isEmpty) return;
      final batch = _firestore.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
      if (snapshot.docs.length < _deleteBatchSize) return;
    }
  }

  Future<void> _deleteFile(String path) async {
    try {
      await _storage.ref().child(path).delete();
    } on FirebaseException catch (e) {
      if (e.code != 'object-not-found') rethrow;
    }
  }

  ChildProfile? _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    if (!doc.exists) return null;
    final data = doc.data();
    if (data == null) return null;
    final name = data[ChildFields.name] as String?;
    final birthRaw = data[ChildFields.birthDate] as String?;
    if (name == null || birthRaw == null) return null;
    final birthDate = DateTime.tryParse(birthRaw);
    if (birthDate == null) return null;

    final rawParents = data[ChildFields.parentIds];
    final parentIds = rawParents is List ? rawParents.whereType<String>().toList() : <String>[];
    Map<String, String> stringMap(Object? raw) => {
      if (raw is Map)
        for (final e in raw.entries)
          if (e.key is String && e.value is String) e.key as String: e.value as String,
    };

    return ChildProfile(
      id: doc.id,
      name: name,
      birthDate: birthDate,
      gender: Gender.fromStorageKey(data[ChildFields.gender] as String?),
      photoUrl: data[ChildFields.photoUrl] as String?,
      photoPath: data[ChildFields.photoPath] as String?,
      ownerId: (data[ChildFields.ownerId] as String?) ?? '',
      parentIds: parentIds,
      parentRoles: stringMap(data[ChildFields.parentRoles]),
      parentNames: stringMap(data[ChildFields.parentNames]),
    );
  }
}

@Riverpod(keepAlive: true)
ChildRepository childRepository(Ref ref) => FirestoreChildRepository(
  firestore: () => ref.read(firestoreProvider),
  storage: () => ref.read(firebaseStorageProvider),
  authRepository: ref.watch(authRepositoryProvider),
  firebaseReady: ref.watch(firebaseReadyProvider),
);

@riverpod
Stream<List<ChildProfile>> childrenList(Ref ref) =>
    ref.watch(childRepositoryProvider).observeChildren();

@riverpod
Stream<ChildProfile?> childDetail(Ref ref, String childId) =>
    ref.watch(childRepositoryProvider).observeChild(childId);
