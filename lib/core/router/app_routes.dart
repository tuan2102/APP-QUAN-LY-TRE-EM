import '../../features/app_mode/domain/app_mode.dart';

/// Đường dẫn các màn hình. Màn hình Phụ huynh bắt đầu bằng /parent, Trẻ em bằng /child.
abstract final class AppRoutes {
  static const modeSelect = '/mode';

  static const parentHome = '/parent';
  static const login = '/parent/login';
  static const register = '/parent/register';
  static const forgotPassword = '/parent/forgot-password';
  static const childAdd = '/parent/children/add';

  /// Bước 8: hồ sơ cá nhân phụ huynh, nhập mã mời.
  static const profile = '/parent/profile';
  static const joinFamily = '/parent/join';

  static String childDetailPath(String childId) => '/parent/children/$childId';
  static String childEditPath(String childId) => '/parent/children/$childId/edit';
  static String parentPairingPath(String childId) => '/parent/children/$childId/pair';
  static String childStatsPath(String childId) => '/parent/children/$childId/stats';
  static String childRulesPath(String childId) => '/parent/children/$childId/rules';
  static String childAppsPath(String childId) => '/parent/children/$childId/apps';
  static String childRequestsPath(String childId) => '/parent/children/$childId/requests';
  static String childAlertsPath(String childId) => '/parent/children/$childId/alerts';
  static String childParentsPath(String childId) => '/parent/children/$childId/parents';

  static const childHome = '/child';
  static const childPair = '/child/pair';
  static const childSetup = '/child/setup';
  static const childEyeRest = '/child/eye-rest';
  static const childEyeGuard = '/child/eye-guard';

  static const authRoutes = {login, register, forgotPassword};
}

/// Quyết định chuyển hướng (redirect) của go_router. Hàm thuần nên viết unit test được.
String? appRedirect({
  required AppMode? mode,
  required bool isParentSignedIn,
  required String location,
}) {
  if (mode == null) {
    return location == AppRoutes.modeSelect ? null : AppRoutes.modeSelect;
  }

  if (mode == AppMode.child) {
    return _isUnder(location, AppRoutes.childHome) ? null : AppRoutes.childHome;
  }

  // Chế độ Phụ huynh
  if (!isParentSignedIn) {
    return AppRoutes.authRoutes.contains(location) ? null : AppRoutes.login;
  }

  if (!_isUnder(location, AppRoutes.parentHome) || AppRoutes.authRoutes.contains(location)) {
    return AppRoutes.parentHome;
  }

  return null;
}

/// "/parent" và "/parent/abc" thuộc "/parent"; "/parentx" thì không.
bool _isUnder(String location, String root) => location == root || location.startsWith('$root/');
