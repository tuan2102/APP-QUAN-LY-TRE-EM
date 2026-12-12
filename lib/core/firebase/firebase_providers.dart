import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'firebase_providers.g.dart';

/// Project giả lập (tiền tố `demo-` -> chỉ chạy với Firebase Emulator, không cần tài khoản).
/// Khớp với `chay_firebase_gia_lap.bat`.
const _emulatorProjectId = 'demo-quanlytreem';

/// Địa chỉ máy tính đang chạy Firebase giả lập, tự đặt khi chạy:
/// `flutter run --dart-define=FIREBASE_EMULATOR_HOST=192.168.1.5` (điện thoại thật dùng Wi-Fi).
const _hostOverride = String.fromEnvironment('FIREBASE_EMULATOR_HOST');

String? _cachedHost;

/// Chọn địa chỉ gọi về máy tính:
/// - Có [_hostOverride] -> dùng địa chỉ đó.
/// - Máy ảo Android -> 10.0.2.2 (địa chỉ đặc biệt trỏ về máy tính).
/// - Điện thoại thật cắm cáp USB -> 127.0.0.1, cần chạy `ket_noi_dien_thoai.bat`
///   (lệnh `adb reverse`) để nối cổng của điện thoại về máy tính.
Future<String> _emulatorHost() async {
  if (_hostOverride.isNotEmpty) return _hostOverride;
  if (_cachedHost != null) return _cachedHost!;
  var physical = false;
  try {
    physical = (await DeviceInfoPlugin().androidInfo).isPhysicalDevice;
  } catch (e) {
    debugPrint('Không đọc được loại thiết bị, coi như máy ảo: $e');
  }
  return _cachedHost = physical ? '127.0.0.1' : '10.0.2.2';
}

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
      final host = await _emulatorHost();
      debugPrint('Firebase giả lập tại $host');
      // automaticHostMapping: false -> FlutterFire mặc định đổi 127.0.0.1 thành 10.0.2.2 trên mọi máy
      // Android (tưởng là máy ảo), làm điện thoại thật không kết nối được. Địa chỉ đã chọn đúng ở trên.
      await _ignoreAlreadyStarted(
        () => FirebaseAuth.instance.useAuthEmulator(host, 9099, automaticHostMapping: false),
      );
      // Dữ liệu giả lập có thể bị xóa khi tắt máy chủ giả lập -> không lưu cache trên máy
      FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: false);
      FirebaseFirestore.instance.useFirestoreEmulator(host, 8080, automaticHostMapping: false);
      await _ignoreAlreadyStarted(
        () => FirebaseStorage.instance.useStorageEmulator(host, 9199, automaticHostMapping: false),
      );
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
