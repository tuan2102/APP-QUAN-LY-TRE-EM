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

  /// Danh sách khóa app được phép đọc/ghi (SharedPreferencesWithCache yêu cầu khai báo trước).
  static const all = {
    appMode,
    linkedChildId,
    linkedChildName,
    linkedDeviceId,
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
