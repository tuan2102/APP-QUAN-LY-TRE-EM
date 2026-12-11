import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/storage/preferences_provider.dart';
import '../domain/app_mode.dart';

part 'app_mode_repository.g.dart';

/// Nơi lưu chế độ đã chọn. Màn hình chỉ biết interface này (dễ thay bằng bản giả khi test).
abstract interface class AppModeRepository {
  /// Đọc đồng bộ (đã có sẵn trong bộ nhớ đệm) -> router quyết định ngay màn hình đầu tiên.
  AppMode? read();

  Future<void> save(AppMode mode);

  Future<void> clear();
}

/// Cài đặt bằng shared_preferences.
class PrefsAppModeRepository implements AppModeRepository {
  PrefsAppModeRepository(this._prefs);

  final SharedPreferencesWithCache _prefs;

  @override
  AppMode? read() => AppMode.fromName(_prefs.getString(PrefKeys.appMode));

  @override
  Future<void> save(AppMode mode) => _prefs.setString(PrefKeys.appMode, mode.name);

  @override
  Future<void> clear() => _prefs.remove(PrefKeys.appMode);
}

@Riverpod(keepAlive: true)
AppModeRepository appModeRepository(Ref ref) =>
    PrefsAppModeRepository(ref.watch(sharedPreferencesProvider));
