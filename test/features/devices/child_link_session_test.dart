import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quanlytreem/app.dart';
import 'package:quanlytreem/core/firebase/firebase_providers.dart';
import 'package:quanlytreem/core/storage/preferences_provider.dart';
import 'package:quanlytreem/features/app_mode/data/app_mode_repository.dart';
import 'package:quanlytreem/features/app_mode/domain/app_mode.dart';
import 'package:quanlytreem/features/auth/data/auth_repository.dart';
import 'package:quanlytreem/features/devices/data/device_link_repository.dart';
import 'package:quanlytreem/features/devices/domain/pairing_code.dart';
import 'package:quanlytreem/features/guard/data/child_guard_service.dart';
import 'package:quanlytreem/features/guard/presentation/guard_providers.dart';
import 'package:quanlytreem/features/protection/data/background_scheduler.dart';
import 'package:quanlytreem/features/protection/data/protection_native_source.dart';
import 'package:quanlytreem/features/usage/data/usage_native_source.dart';
import 'package:quanlytreem/features/usage/data/usage_repository.dart';
import 'package:quanlytreem/features/usage/domain/app_usage.dart';

import '../../helpers/guard_fakes.dart';
import '../../helpers/protection_fakes.dart';
import '../app_mode/mode_select_screen_test.dart' show FakeAppModeRepository, FakeAuthRepository;

/// Máy con giả: nhớ liên kết trong bộ nhớ, đếm số lần báo online.
class FakeDeviceLinkRepository implements DeviceLinkRepository {
  FakeDeviceLinkRepository(this._link);

  LinkedChild? _link;
  int reportCount = 0;
  final _linkController = StreamController<LinkedChild?>.broadcast();
  final activeController = StreamController<bool>.broadcast();

  @override
  LinkedChild? get currentLink => _link;

  @override
  Stream<LinkedChild?> watchLinkedChild() async* {
    yield _link;
    yield* _linkController.stream;
  }

  @override
  Future<PairingInfo> lookupPairingCode(String code) => throw UnimplementedError();

  @override
  Future<LinkedChild> linkThisDevice(PairingInfo info) => throw UnimplementedError();

  @override
  Future<void> reportOnline(LinkedChild link) async => reportCount++;

  @override
  Stream<bool> observeLinkActive(LinkedChild link) => activeController.stream;

  @override
  Future<bool?> checkLinkActive(LinkedChild link) async => _link != null;

  @override
  Future<void> clearLocalLink() async {
    _link = null;
    _linkController.add(null);
  }
}

/// Dịch vụ khóa app giả: widget test không mở drift (xem test riêng của guard), chỉ đếm số lần xóa luật.
class FakeChildGuardService implements ChildGuardService {
  int clearCount = 0;

  @override
  Future<void> clear() async => clearCount++;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Harness {
  _Harness({LinkedChild? link, bool granted = false})
    : linkRepository = FakeDeviceLinkRepository(link),
      native = FakeUsageNativeSource(granted: granted) {
    usage = FakeUsageRepository(native);
  }

  final FakeDeviceLinkRepository linkRepository;
  final FakeUsageNativeSource native;
  late final FakeUsageRepository usage;
  final protection = FakeProtectionNativeSource();
  final scheduler = FakeBackgroundScheduler();
  final guard = FakeChildGuardService();

  Future<void> pump(WidgetTester tester) async {
    final prefs = await testPreferences();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          firebaseReadyProvider.overrideWithValue(true),
          sharedPreferencesProvider.overrideWithValue(prefs),
          childGuardServiceProvider.overrideWithValue(guard),
          childGuardSessionProvider.overrideWithValue(null),
          childGuardStateProvider.overrideWith((ref) => Stream.value(GuardState.empty)),
          pendingActionsProvider.overrideWith((ref) => const Stream.empty()),
          appModeRepositoryProvider.overrideWithValue(FakeAppModeRepository(AppMode.child)),
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
          deviceLinkRepositoryProvider.overrideWithValue(linkRepository),
          usageNativeSourceProvider.overrideWithValue(native),
          usageRepositoryProvider.overrideWithValue(usage),
          protectionNativeSourceProvider.overrideWithValue(protection),
          backgroundSchedulerProvider.overrideWithValue(scheduler),
        ],
        child: const QuanLyTreEmApp(),
      ),
    );
    await tester.runAsync(GoogleFonts.pendingFonts);
    await tester.pumpAndSettle();
  }
}

void main() {
  const link = LinkedChild(childId: 'child-1', childName: 'Bin', deviceId: 'child-device-1');

  testWidgets('máy con đã liên kết: báo online khi mở và mỗi 5 phút', (tester) async {
    final harness = _Harness(link: link);
    await harness.pump(tester);

    expect(find.textContaining('hồ sơ của Bin'), findsOneWidget);
    expect(harness.linkRepository.reportCount, 1);

    await tester.pump(const Duration(minutes: 5));
    expect(harness.linkRepository.reportCount, 2);
  });

  testWidgets('chưa cấp quyền: nhắc thiết lập, mở được màn hướng dẫn bật quyền', (tester) async {
    final harness = _Harness(link: link);
    await harness.pump(tester);

    expect(find.text('Thiết lập ngay'), findsOneWidget);
    expect(harness.protection.serviceRunning, isFalse);

    await tester.tap(find.text('Thiết lập ngay'));
    await tester.pumpAndSettle();

    expect(find.text('Thiết lập bảo vệ'), findsOneWidget);
    expect(find.text('1. Xem thời gian dùng máy'), findsOneWidget);
    // Nút Xong nằm cuối danh sách: cuộn xuống mới thấy, chưa bật quyền thì chưa bấm được
    await tester.scrollUntilVisible(find.text('Bật mục 1 để tiếp tục'), 300);
    expect(find.text('Bật mục 1 để tiếp tục'), findsOneWidget);
  });

  testWidgets('đã cấp quyền: hiện đã dùng / còn lại, bật dịch vụ bảo vệ và tác vụ nền', (tester) async {
    final harness = _Harness(link: link, granted: true);
    harness.native.byDay[UsageDay.keyOf(DateTime.now())] = [
      appUsage('YouTube Kids', const Duration(minutes: 50), category: AppCategory.entertainment),
      appUsage('Học Toán', const Duration(minutes: 15), category: AppCategory.study),
    ];
    await harness.pump(tester);

    expect(find.text('Hôm nay của con'), findsOneWidget);
    expect(find.text('1 giờ 5 phút'), findsOneWidget);
    expect(find.text('Thoải mái'), findsOneWidget);
    expect(find.text('YouTube Kids'), findsOneWidget);
    expect(harness.protection.serviceRunning, isTrue);
    expect(harness.scheduler.enabled, isTrue);
  });

  testWidgets('bố mẹ gỡ liên kết: máy con tự gỡ, tắt chạy nền, hiện lại nút quét mã', (tester) async {
    final harness = _Harness(link: link, granted: true);
    await harness.pump(tester);
    expect(harness.protection.serviceRunning, isTrue);

    harness.linkRepository.activeController.add(false);
    await tester.pumpAndSettle();

    expect(harness.linkRepository.currentLink, isNull);
    expect(harness.protection.serviceRunning, isFalse);
    expect(harness.scheduler.enabled, isFalse);
    expect(harness.usage.days, isEmpty);
    // Luật khóa app trên máy cũng bị xóa (Bước 9)
    expect(harness.guard.clearCount, 1);
    expect(find.text('Quét mã QR liên kết'), findsOneWidget);
    expect(find.textContaining('Bố mẹ đã gỡ liên kết máy này'), findsOneWidget);
  });

  testWidgets('máy chưa liên kết: không báo online, không bật chạy nền', (tester) async {
    final harness = _Harness(granted: true);
    await harness.pump(tester);

    expect(find.text('Quét mã QR liên kết'), findsOneWidget);
    expect(harness.linkRepository.reportCount, 0);
    expect(harness.protection.serviceRunning, isFalse);
  });
}
