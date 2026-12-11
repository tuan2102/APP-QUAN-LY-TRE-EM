import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quanlytreem/app.dart';
import 'package:quanlytreem/core/firebase/firebase_providers.dart';
import 'package:quanlytreem/features/app_mode/data/app_mode_repository.dart';
import 'package:quanlytreem/features/app_mode/domain/app_mode.dart';
import 'package:quanlytreem/features/auth/data/auth_repository.dart';
import 'package:quanlytreem/features/auth/domain/auth_user.dart';

/// Kho lưu giả trong bộ nhớ, thay cho shared_preferences khi test.
class FakeAppModeRepository implements AppModeRepository {
  FakeAppModeRepository([this.saved]);

  AppMode? saved;

  @override
  AppMode? read() => saved;

  @override
  Future<void> save(AppMode mode) async => saved = mode;

  @override
  Future<void> clear() async => saved = null;
}

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository([this._user]);

  AuthUser? _user;
  final _controller = StreamController<AuthUser?>.broadcast();

  @override
  AuthUser? get currentUser => _user;

  @override
  Stream<AuthUser?> watchAuthState() => _controller.stream;

  @override
  Future<AuthUser> signIn({required String email, required String password}) async {
    _user = AuthUser(uid: 'parent-1', email: email, displayName: 'Bố Bin');
    _controller.add(_user);
    return _user!;
  }

  @override
  Future<AuthUser> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    _user = AuthUser(uid: 'parent-1', email: email, displayName: fullName);
    _controller.add(_user);
    return _user!;
  }

  @override
  Future<void> sendPasswordReset(String email) async {}

  @override
  Future<AuthUser> signInAnonymously() async {
    _user = const AuthUser(uid: 'child-device-1', email: '', isAnonymous: true);
    _controller.add(_user);
    return _user!;
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _controller.add(null);
  }
}

Future<FakeAppModeRepository> pumpApp(
  WidgetTester tester, {
  AppMode? initialMode,
  AuthUser? initialUser,
}) async {
  final repository = FakeAppModeRepository(initialMode);
  final authRepository = FakeAuthRepository(initialUser);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        firebaseReadyProvider.overrideWithValue(true),
        appModeRepositoryProvider.overrideWithValue(repository),
        authRepositoryProvider.overrideWithValue(authRepository),
      ],
      child: const QuanLyTreEmApp(),
    ),
  );
  // Chờ google_fonts đọc xong file font trong assets (đọc file thật nên phải chạy trong runAsync)
  await tester.runAsync(GoogleFonts.pendingFonts);
  await tester.pumpAndSettle();
  return repository;
}

void main() {
  testWidgets('lần đầu mở app hiện 2 lựa chọn Phụ huynh / Trẻ em', (tester) async {
    await pumpApp(tester);

    expect(find.text('Máy này sẽ được dùng bởi ai?'), findsOneWidget);
    expect(find.text('Phụ huynh'), findsOneWidget);
    expect(find.text('Trẻ em'), findsOneWidget);
  });

  testWidgets('chọn Phụ huynh khi chưa đăng nhập -> chuyển sang màn Đăng nhập', (tester) async {
    final repository = await pumpApp(tester);

    await tester.tap(find.text('Phụ huynh'));
    await tester.pumpAndSettle();

    expect(repository.saved, AppMode.parent);
    expect(find.text('Dành cho phụ huynh quản lý thiết bị của con'), findsOneWidget);
  });

  testWidgets('chọn Trẻ em phải xác nhận; bấm Quay lại thì không đổi gì', (tester) async {
    final repository = await pumpApp(tester);

    await tester.tap(find.text('Trẻ em'));
    await tester.pumpAndSettle();
    expect(find.text('Đây là máy của con?'), findsOneWidget);

    await tester.tap(find.text('Quay lại'));
    await tester.pumpAndSettle();
    expect(repository.saved, isNull);
    expect(find.text('Máy này sẽ được dùng bởi ai?'), findsOneWidget);

    await tester.tap(find.text('Trẻ em'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đúng, máy của con'));
    await tester.pumpAndSettle();
    expect(repository.saved, AppMode.child);
    expect(find.text('Xin chào!'), findsOneWidget);
  });

  testWidgets('đã chọn chế độ từ trước -> mở thẳng màn hình chính, Đổi chế độ quay về màn chọn', (tester) async {
    final repository = await pumpApp(tester, initialMode: AppMode.child);
    expect(find.text('Xin chào!'), findsOneWidget);

    await tester.tap(find.text('Đổi chế độ (tạm thời)'));
    await tester.pumpAndSettle();
    expect(repository.saved, isNull);
    expect(find.text('Máy này sẽ được dùng bởi ai?'), findsOneWidget);
  });
}
