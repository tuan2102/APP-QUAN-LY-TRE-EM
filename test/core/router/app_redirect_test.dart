import 'package:flutter_test/flutter_test.dart';
import 'package:quanlytreem/core/router/app_routes.dart';
import 'package:quanlytreem/features/app_mode/domain/app_mode.dart';

void main() {
  group('appRedirect', () {
    test('chưa chọn chế độ -> luôn về màn chọn chế độ', () {
      expect(
        appRedirect(mode: null, isParentSignedIn: false, location: AppRoutes.modeSelect),
        isNull,
      );
      expect(
        appRedirect(mode: null, isParentSignedIn: false, location: AppRoutes.parentHome),
        AppRoutes.modeSelect,
      );
      expect(
        appRedirect(mode: null, isParentSignedIn: false, location: AppRoutes.childHome),
        AppRoutes.modeSelect,
      );
    });

    test('đã chọn Phụ huynh nhưng chưa đăng nhập -> về /parent/login, cho phép vào auth routes', () {
      expect(
        appRedirect(mode: AppMode.parent, isParentSignedIn: false, location: AppRoutes.modeSelect),
        AppRoutes.login,
      );
      expect(
        appRedirect(mode: AppMode.parent, isParentSignedIn: false, location: AppRoutes.parentHome),
        AppRoutes.login,
      );
      expect(
        appRedirect(mode: AppMode.parent, isParentSignedIn: false, location: AppRoutes.login),
        isNull,
      );
      expect(
        appRedirect(mode: AppMode.parent, isParentSignedIn: false, location: AppRoutes.register),
        isNull,
      );
      expect(
        appRedirect(
          mode: AppMode.parent,
          isParentSignedIn: false,
          location: AppRoutes.forgotPassword,
        ),
        isNull,
      );
    });

    test('đã chọn Phụ huynh và đã đăng nhập -> không vào auth routes, không vào /child', () {
      expect(
        appRedirect(mode: AppMode.parent, isParentSignedIn: true, location: AppRoutes.modeSelect),
        AppRoutes.parentHome,
      );
      expect(
        appRedirect(mode: AppMode.parent, isParentSignedIn: true, location: AppRoutes.login),
        AppRoutes.parentHome,
      );
      expect(
        appRedirect(mode: AppMode.parent, isParentSignedIn: true, location: AppRoutes.childHome),
        AppRoutes.parentHome,
      );
      expect(
        appRedirect(mode: AppMode.parent, isParentSignedIn: true, location: AppRoutes.parentHome),
        isNull,
      );
      expect(
        appRedirect(
          mode: AppMode.parent,
          isParentSignedIn: true,
          location: '${AppRoutes.parentHome}/children',
        ),
        isNull,
      );
    });

    test('đã chọn Trẻ em -> không mở được màn hình Phụ huynh', () {
      expect(
        appRedirect(mode: AppMode.child, isParentSignedIn: false, location: AppRoutes.modeSelect),
        AppRoutes.childHome,
      );
      expect(
        appRedirect(mode: AppMode.child, isParentSignedIn: true, location: AppRoutes.parentHome),
        AppRoutes.childHome,
      );
      expect(
        appRedirect(
          mode: AppMode.child,
          isParentSignedIn: false,
          location: '${AppRoutes.parentHome}x',
        ),
        AppRoutes.childHome,
      );
      expect(
        appRedirect(mode: AppMode.child, isParentSignedIn: false, location: AppRoutes.childHome),
        isNull,
      );
    });
  });

  test('AppMode.fromName đọc chuỗi đã lưu, chuỗi lạ -> null', () {
    expect(AppMode.fromName('parent'), AppMode.parent);
    expect(AppMode.fromName('child'), AppMode.child);
    expect(AppMode.fromName('abc'), isNull);
    expect(AppMode.fromName(null), isNull);
  });
}
