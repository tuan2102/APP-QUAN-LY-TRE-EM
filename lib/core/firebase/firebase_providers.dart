import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'firebase_providers.g.dart';

/// Project giả lập (tiền tố `demo-` -> chỉ chạy với Firebase Emulator, không cần tài khoản).
/// Khớp với `chay_firebase_gia_lap.bat`.
const _emulatorProjectId = 'demo-quanlytreem';

/// Máy ảo Android gọi về máy tính qua địa chỉ 10.0.2.2.
const _emulatorHost = '10.0.2.2';

/// Khởi tạo Firebase an toàn lúc mở app.
/// - Có `google-services.json` -> dùng Firebase thật.
/// - Chưa có, và đang chạy bản debug trên Android -> dùng Firebase giả lập trên máy tính
///   (chạy `chay_firebase_gia_lap.bat` trước).
/// - Các trường hợp còn lại trả về `false` để app vẫn mở được và hiện hướng dẫn cấu hình.
///
/// Gọi được nhiều lần và ở nhiều isolate (app đang mở + tác vụ nền của workmanager).
Future<bool> initFirebaseSafely() async {
  try {
    if (Firebase.apps.isEmpty) {
      try {
        await Firebase.initializeApp();
      } catch (e) {
        if (!kDebugMode || defaultTargetPlatform != TargetPlatform.android) rethrow;
        debugPrint('Chưa có google-services.json -> dùng Firebase giả lập trên máy tính');
        await Firebase.initializeApp(
          options: const FirebaseOptions(
            apiKey: 'demo-api-key',
            appId: '1:1234567890:android:0000000000000000',
            messagingSenderId: '1234567890',
            projectId: _emulatorProjectId,
            storageBucket: '$_emulatorProjectId.appspot.com',
          ),
        );
      }
    }

    // Isolate nền có thể nhận lại app [DEFAULT] đã khởi tạo bằng cấu hình giả lập
    // -> nhận biết theo projectId thay vì theo việc vừa khởi tạo xong.
    final useEmulator = Firebase.app().options.projectId == _emulatorProjectId;

    if (useEmulator) {
      await _ignoreAlreadyStarted(() => FirebaseAuth.instance.useAuthEmulator(_emulatorHost, 9099));
      // Dữ liệu giả lập có thể bị xóa khi tắt máy chủ giả lập -> không lưu cache trên máy
      FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: false);
      FirebaseFirestore.instance.useFirestoreEmulator(_emulatorHost, 8080);
      await _ignoreAlreadyStarted(() => FirebaseStorage.instance.useStorageEmulator(_emulatorHost, 9199));
    } else {
      FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: true);
    }

    await FirebaseAuth.instance.setLanguageCode('vi');
    FirebaseStorage.instance.setMaxUploadRetryTime(const Duration(seconds: 20));
    FirebaseStorage.instance.setMaxDownloadRetryTime(const Duration(seconds: 20));
    FirebaseStorage.instance.setMaxOperationRetryTime(const Duration(seconds: 20));
    return true;
  } catch (e) {
    debugPrint('Firebase chưa sẵn sàng: $e');
    return false;
  }
}

/// Lần gọi thứ 2 (ở isolate khác cùng tiến trình) có thể báo "đã khởi động" -> bỏ qua.
Future<void> _ignoreAlreadyStarted(Future<void> Function() action) async {
  try {
    await action();
  } catch (e) {
    debugPrint('Bỏ qua cấu hình giả lập lặp lại: $e');
  }
}

/// `true` khi Firebase đã khởi tạo thành công; được override trong `main()`.
@Riverpod(keepAlive: true)
bool firebaseReady(Ref ref) => false;

@Riverpod(keepAlive: true)
FirebaseAuth firebaseAuth(Ref ref) => FirebaseAuth.instance;

@Riverpod(keepAlive: true)
FirebaseFirestore firestore(Ref ref) => FirebaseFirestore.instance;

@Riverpod(keepAlive: true)
FirebaseStorage firebaseStorage(Ref ref) => FirebaseStorage.instance;
