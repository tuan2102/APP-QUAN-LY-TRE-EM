import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'firebase_providers.g.dart';

/// Khởi tạo Firebase an toàn lúc mở app.
/// Nếu chưa chạy `flutterfire configure` hoặc chưa có `google-services.json`,
/// hàm trả về `false` để app vẫn mở được và hiện hướng dẫn cấu hình thay vì crash.
Future<bool> initFirebaseSafely() async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
    await FirebaseAuth.instance.setLanguageCode('vi');
    FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: true);
    FirebaseStorage.instance.setMaxUploadRetryTime(const Duration(seconds: 20));
    FirebaseStorage.instance.setMaxDownloadRetryTime(const Duration(seconds: 20));
    FirebaseStorage.instance.setMaxOperationRetryTime(const Duration(seconds: 20));
    return true;
  } catch (e) {
    debugPrint('Firebase chưa sẵn sàng: $e');
    return false;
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
