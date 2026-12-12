import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'preferences_provider.g.dart';

/// Tên các khóa lưu trong shared_preferences, viết tập trung 1 chỗ để không gõ sai.
abstract final class PrefKeys {
  /// Chế độ đã chọn ở lần mở đầu tiên: "parent" | "child".
  static const appMode = 'app_mode';

  /// Thông tin liên kết lưu trên máy trẻ.
  static const linkedChildId = 'linked_child_id';
  static const linkedChildName = 'linked_child_name';
  static const linkedDeviceId = 'linked_device_id';

  /// Bước 10: hồ sơ trẻ đã đồng bộ danh sách app lần đầu (app cài sau đó mới tính là "app mới").
  static const appsSyncedChildId = 'apps_synced_child_id';

  /// Bước 7: id các yêu cầu xin thêm giờ đã báo kết quả cho trẻ.
  static const notifiedRequestResults = 'notified_request_results';

  /// Bước 7, 10: id yêu cầu/cảnh báo đã báo cho phụ huynh (tránh báo trùng).
  static const parentNotifiedIds = 'parent_notified_ids';

  /// Bước 12: tỉ lệ bề rộng khuôn mặt / bề rộng ảnh khi trẻ cầm máy cách 30 cm.
  static const faceCalibrationRatio = 'face_calibration_ratio';

  /// Bước 12: tỉ lệ khoảng cách 2 mắt / cạnh ngắn của ảnh ở mốc 30 cm (chính xác hơn bề rộng mặt).
  static const faceCalibrationEyeRatio = 'face_calibration_eye_ratio';

  /// Bước 12: trẻ đã đọc giải thích camera dùng để làm gì.
  static const faceConsentSeen = 'face_consent_seen';

  /// Danh sách khóa app được phép đọc/ghi (SharedPreferencesWithCache yêu cầu khai báo trước).
  static const all = {
    appMode,
    linkedChildId,
    linkedChildName,
    linkedDeviceId,
    appsSyncedChildId,
    notifiedRequestResults,
    parentNotifiedIds,
    faceCalibrationRatio,
    faceCalibrationEyeRatio,
    faceConsentSeen,
  };
}

/// Mở shared_preferences 1 lần lúc khởi động (trong main), sau đó đọc đồng bộ từ bộ nhớ đệm.
Future<SharedPreferencesWithCache> openPreferences() => SharedPreferencesWithCache.create(
  cacheOptions: const SharedPreferencesWithCacheOptions(allowList: PrefKeys.all),
);

/// Provider cho shared_preferences. Giá trị thật được gán trong main() bằng overrideWithValue.
@Riverpod(keepAlive: true)
SharedPreferencesWithCache sharedPreferences(Ref ref) =>
    throw UnimplementedError('sharedPreferencesProvider phải được override trong main()');
