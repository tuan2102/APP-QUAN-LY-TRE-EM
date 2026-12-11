import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quanlytreem/app.dart';
import 'package:quanlytreem/core/firebase/firebase_providers.dart';
import 'package:quanlytreem/core/storage/preferences_provider.dart';
import 'package:quanlytreem/features/alerts/data/alerts_repository.dart';
import 'package:quanlytreem/features/alerts/domain/child_alert.dart';
import 'package:quanlytreem/features/app_mode/data/app_mode_repository.dart';
import 'package:quanlytreem/features/app_mode/domain/app_mode.dart';
import 'package:quanlytreem/features/apps/data/managed_apps_repository.dart';
import 'package:quanlytreem/features/apps/domain/managed_app.dart';
import 'package:quanlytreem/features/auth/data/auth_repository.dart';
import 'package:quanlytreem/features/auth/domain/auth_user.dart';
import 'package:quanlytreem/features/children/data/child_repository.dart';
import 'package:quanlytreem/features/children/domain/child_profile.dart';
import 'package:quanlytreem/features/family/data/profile_repository.dart';
import 'package:quanlytreem/features/protection/data/background_scheduler.dart';
import 'package:quanlytreem/features/rules/data/extra_time_repository.dart';
import 'package:quanlytreem/features/rules/data/rules_repository.dart';
import 'package:quanlytreem/features/rules/domain/extra_time_request.dart';
import 'package:quanlytreem/features/usage/data/usage_stats_repository.dart';
import 'package:quanlytreem/features/usage/domain/app_usage.dart';

import '../../features/app_mode/mode_select_screen_test.dart'
    show FakeAppModeRepository, FakeAuthRepository;
import '../../helpers/guard_fakes.dart';
import '../../helpers/protection_fakes.dart';
import '../../helpers/usage_stats_fakes.dart';

class FakeChildRepository implements ChildRepository {
  FakeChildRepository([ChildProfile? child])
    : child = child ??
          ChildProfile(
            id: 'child-1',
            name: 'Bin',
            birthDate: DateTime(2018, 1, 1),
            gender: Gender.male,
            ownerId: 'parent-1',
            parentIds: const ['parent-1'],
            parentNames: const {'parent-1': 'Bố Bin'},
          );

  final ChildProfile child;

  @override
  Stream<List<ChildProfile>> observeChildren() => Stream.value([child]);

  @override
  Stream<ChildProfile?> observeChild(String childId) => Stream.value(child);

  @override
  Future<ChildProfile> getChild(String childId) async => child;

  @override
  Future<SaveChildResult> saveChild({
    ChildProfile? existing,
    required ChildProfileInput input,
    required PhotoChange photo,
  }) async => SaveChildResult(childId: child.id, isSynced: true);

  @override
  Future<void> deleteChild(ChildProfile child) async {}
}

class FakeProfileRepository implements ProfileRepository {
  @override
  Stream<ParentProfile?> watchProfile(String uid) =>
      Stream.value(ParentProfile(uid: uid, email: 'bo.bin@gmail.com', fullName: 'Bố Bin', phone: '0912345678'));

  @override
  Future<void> saveProfile({
    required ParentProfile current,
    required String fullName,
    required String phone,
    required PhotoChange photo,
  }) async {}

  @override
  Future<void> changePassword({required String currentPassword, required String newPassword}) async {}
}

const _parent = AuthUser(uid: 'parent-1', email: 'bo.bin@gmail.com', displayName: 'Bố Bin');

class _Fakes {
  _Fakes({
    ChildProfile? child,
    List<ExtraTimeRequest> requests = const [],
    List<ManagedApp> apps = const [],
    List<ChildAlert> alerts = const [],
  }) : children = FakeChildRepository(child),
       requests = FakeExtraTimeRepository(requests),
       apps = FakeManagedAppsRepository(apps),
       alerts = FakeAlertsRepository(alerts);

  final FakeChildRepository children;
  final rules = FakeRulesRepository();
  final FakeExtraTimeRepository requests;
  final FakeManagedAppsRepository apps;
  final FakeAlertsRepository alerts;
  final scheduler = FakeBackgroundScheduler();
}

Future<_Fakes> _pumpApp(
  WidgetTester tester, {
  required AppMode mode,
  bool firebaseReady = true,
  AuthUser? user,
  bool useRealAuth = false,
  _Fakes? fakes,
}) async {
  final f = fakes ?? _Fakes();
  final prefs = await testPreferences();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        firebaseReadyProvider.overrideWithValue(firebaseReady),
        sharedPreferencesProvider.overrideWithValue(prefs),
        appModeRepositoryProvider.overrideWithValue(FakeAppModeRepository(mode)),
        if (!useRealAuth) authRepositoryProvider.overrideWithValue(FakeAuthRepository(user)),
        childRepositoryProvider.overrideWithValue(f.children),
        usageStatsRepositoryProvider.overrideWithValue(
          FakeUsageStatsRepository([
            usageRecord(DateTime.now(), {'com.google.android.youtube': 45, 'com.duolingo': 20}),
          ]),
        ),
        rulesRepositoryProvider.overrideWithValue(f.rules),
        extraTimeRepositoryProvider.overrideWithValue(f.requests),
        managedAppsRepositoryProvider.overrideWithValue(f.apps),
        alertsRepositoryProvider.overrideWithValue(f.alerts),
        profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
        backgroundSchedulerProvider.overrideWithValue(f.scheduler),
      ],
      child: const QuanLyTreEmApp(),
    ),
  );
  await tester.runAsync(GoogleFonts.pendingFonts);
  await tester.pumpAndSettle();
  return f;
}

/// Cuộn tới (nếu đang ở ngoài màn hình) rồi bấm.
Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _openChild(WidgetTester tester) async {
  await tester.tap(find.text('Bin'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('chưa cấu hình Firebase: bấm Đăng nhập báo lỗi rõ ràng, không quay mãi', (tester) async {
    await _pumpApp(tester, mode: AppMode.parent, firebaseReady: false, useRealAuth: true);

    await tester.enterText(find.byType(TextField).at(0), 'bo.bin@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'matkhau123');
    await tester.tap(find.widgetWithText(FilledButton, 'Đăng nhập'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.textContaining('Chưa cấu hình Firebase cho ứng dụng'), findsOneWidget);
  });

  testWidgets('Phụ huynh: "Thêm hồ sơ" mở màn hình tạo hồ sơ', (tester) async {
    final f = await _pumpApp(tester, mode: AppMode.parent, user: _parent);

    await tester.tap(find.text('Thêm hồ sơ').first);
    await tester.pumpAndSettle();

    expect(find.text('Thêm hồ sơ trẻ'), findsOneWidget);
    expect(find.text('Page Not Found'), findsNothing);
    // Phụ huynh đăng nhập -> bật kiểm tra nền (thông báo yêu cầu / cảnh báo khi app đóng)
    expect(f.scheduler.parentCheckEnabled, isTrue);
  });

  testWidgets('Phụ huynh: bấm hồ sơ con mở chi tiết, từ đó mở được Sửa và Thống kê', (tester) async {
    await _pumpApp(tester, mode: AppMode.parent, user: _parent);

    await _openChild(tester);
    expect(find.text('Theo dõi & quản lý'), findsOneWidget);
    expect(find.text('Bạn: Phụ huynh chính'), findsOneWidget);

    await tester.tap(find.byTooltip('Sửa hồ sơ'));
    await tester.pumpAndSettle();
    expect(find.text('Sửa hồ sơ'), findsWidgets);
    expect(find.text('Lưu thay đổi'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Thống kê sử dụng'));
    expect(find.text('Sắp ra mắt'), findsNothing);
    expect(find.text('Tổng thời gian'), findsOneWidget);
    expect(find.text('1 giờ 5 phút'), findsWidgets);
    // Top ứng dụng nằm cuối danh sách (ListView dựng lười) -> cuộn tới
    await tester.scrollUntilVisible(
      find.text('1. YouTube'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('2. Duolingo'), findsOneWidget);
  });

  testWidgets('Bước 7: đặt giới hạn ngày thường rồi lưu', (tester) async {
    final f = await _pumpApp(tester, mode: AppMode.parent, user: _parent);
    await _openChild(tester);
    await _tap(tester, find.text('Giới hạn & lịch'));

    expect(find.text('Không giới hạn'), findsNWidgets(2));
    await _tap(tester, find.widgetWithText(SwitchListTile, 'Ngày thường (T2 - T6)'));
    expect(find.text('Tối đa 2 giờ mỗi ngày'), findsOneWidget);

    await _tap(tester, find.text('Lưu thay đổi'));
    expect(f.rules.saved.single.weekdayLimitMinutes, 120);
    expect(f.rules.saved.single.weekendLimitMinutes, isNull);
    expect(find.text('Đã lưu'), findsOneWidget);
  });

  testWidgets('Bước 7: phụ huynh đồng ý yêu cầu xin thêm giờ', (tester) async {
    final f = await _pumpApp(
      tester,
      mode: AppMode.parent,
      user: _parent,
      fakes: _Fakes(
        requests: [
          ExtraTimeRequest(
            id: 'r1',
            deviceId: 'd1',
            minutes: 30,
            reason: 'Con làm bài tập',
            date: UsageDay.keyOf(DateTime.now()),
            status: RequestStatus.pending,
            createdAt: DateTime.now(),
          ),
        ],
      ),
    );
    await _openChild(tester);
    await _tap(tester, find.text('Xin thêm thời gian'));

    expect(find.text('Xin thêm 30 phút'), findsOneWidget);
    expect(find.text('Lý do: Con làm bài tập'), findsOneWidget);
    await _tap(tester, find.text('Đồng ý +30 phút'));

    expect(f.requests.responses.single, ('r1', true));
    expect(find.text('Đã đồng ý'), findsOneWidget);
  });

  testWidgets('Bước 10: duyệt app mới cài và chặn app', (tester) async {
    final f = await _pumpApp(
      tester,
      mode: AppMode.parent,
      user: _parent,
      fakes: _Fakes(
        apps: const [
          ManagedApp(
            packageName: 'com.roblox.client',
            appName: 'Roblox',
            autoCategory: AppCategory.game,
            status: AppStatus.pending,
          ),
          ManagedApp(packageName: 'com.duolingo', appName: 'Duolingo', autoCategory: AppCategory.study),
        ],
      ),
    );
    await _openChild(tester);
    await _tap(tester, find.text('Ứng dụng'));

    expect(find.text('1 ứng dụng mới chờ duyệt'), findsOneWidget);
    await _tap(tester, find.byTooltip('Cho phép'));
    expect(f.apps.updates.last, ('com.roblox.client', AppStatus.allowed));
    expect(find.text('1 ứng dụng mới chờ duyệt'), findsNothing);

    // Tắt công tắc của Duolingo = chặn
    await _tap(tester, find.descendant(of: find.widgetWithText(ListTile, 'Duolingo'), matching: find.byType(Switch)));
    expect(f.apps.updates.last, ('com.duolingo', AppStatus.blocked));
  });

  testWidgets('Bước 9: cảnh báo cố mở app bị chặn, mở ra là đã đọc', (tester) async {
    final f = await _pumpApp(
      tester,
      mode: AppMode.parent,
      user: _parent,
      fakes: _Fakes(
        alerts: [
          ChildAlert(
            id: 'a1',
            type: AlertType.blockedApp,
            title: 'Bin cố mở TikTok',
            message: 'Hết giờ hôm nay · lúc 20:15',
            createdAt: DateTime.now(),
          ),
        ],
      ),
    );
    await _openChild(tester);
    await _tap(tester, find.text('Cảnh báo'));

    expect(find.text('Bin cố mở TikTok'), findsOneWidget);
    expect(f.alerts.alerts.single.isRead, isTrue);
  });

  testWidgets('Bước 8: phụ huynh "Chỉ xem" không sửa được luật, không có nút Sửa hồ sơ', (tester) async {
    await _pumpApp(
      tester,
      mode: AppMode.parent,
      user: _parent,
      fakes: _Fakes(
        child: ChildProfile(
          id: 'child-1',
          name: 'Bin',
          birthDate: DateTime(2018, 1, 1),
          gender: Gender.male,
          ownerId: 'mom',
          parentIds: const ['mom', 'parent-1'],
          parentRoles: const {'parent-1': 'viewer'},
          parentNames: const {'mom': 'Mẹ Bin', 'parent-1': 'Bố Bin'},
        ),
      ),
    );
    expect(find.text('Cùng quản lý · Chỉ xem'), findsOneWidget);
    await _openChild(tester);
    expect(find.byTooltip('Sửa hồ sơ'), findsNothing);
    expect(find.text('Bạn: Chỉ xem'), findsOneWidget);

    await _tap(tester, find.text('Giới hạn & lịch'));
    expect(find.textContaining('Bạn có quyền “Chỉ xem”'), findsOneWidget);
    expect(find.text('Lưu thay đổi'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await _tap(tester, find.text('Phụ huynh'));
    expect(find.text('Mẹ Bin'), findsOneWidget);
    expect(find.text('Bố Bin (bạn)'), findsOneWidget);
    expect(find.text('Mời phụ huynh'), findsNothing);
    expect(find.text('Rời khỏi hồ sơ này'), findsOneWidget);
  });

  testWidgets('Bước 8: phụ huynh chính mở danh sách phụ huynh, hồ sơ cá nhân', (tester) async {
    await _pumpApp(tester, mode: AppMode.parent, user: _parent);
    await _openChild(tester);
    await _tap(tester, find.text('Phụ huynh'));
    expect(find.text('Bố Bin (bạn)'), findsOneWidget);
    expect(find.text('Mời phụ huynh'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Hồ sơ của tôi'));
    await tester.pumpAndSettle();
    expect(find.text('Hồ sơ của tôi'), findsOneWidget);
    expect(find.text('0912345678'), findsOneWidget);
    expect(find.text('Đổi mật khẩu'), findsOneWidget);
    expect(find.text('Nhập mã mời phụ huynh'), findsOneWidget);
  });

  testWidgets('Trẻ em: trang chính có nút mở màn quét mã liên kết', (tester) async {
    await _pumpApp(tester, mode: AppMode.child);

    expect(find.text('Quét mã QR liên kết'), findsOneWidget);
  });
}

