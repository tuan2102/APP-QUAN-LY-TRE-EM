import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:quanlytreem/features/alerts/data/parent_notifier.dart';
import 'package:quanlytreem/features/alerts/domain/child_alert.dart';
import 'package:quanlytreem/features/apps/domain/managed_app.dart';
import 'package:quanlytreem/features/children/domain/child_profile.dart';
import 'package:quanlytreem/features/eye_care/domain/eye_guard_logic.dart';
import 'package:quanlytreem/features/family/data/family_repository.dart';
import 'package:quanlytreem/features/family/data/profile_repository.dart';
import 'package:quanlytreem/features/guard/domain/guard_snapshot.dart';
import 'package:quanlytreem/features/rules/domain/child_rules.dart';
import 'package:quanlytreem/features/rules/domain/extra_time_request.dart';
import 'package:quanlytreem/features/usage/domain/app_usage.dart';
import 'package:quanlytreem/shared/formatters/date_text.dart';

ExtraTimeRequest _request(
  String id,
  int minutes, {
  RequestStatus status = RequestStatus.approved,
  String date = '2026-12-11',
  String? packageName,
}) => ExtraTimeRequest(
  id: id,
  deviceId: 'd1',
  minutes: minutes,
  reason: '',
  date: date,
  status: status,
  packageName: packageName,
);

void main() {
  // Thứ Sáu 11/12/2026
  final friday = DateTime(2026, 12, 11, 20, 30);

  group('ScheduleWindow (Bước 11)', () {
    const sleep = ScheduleWindow(
      type: ScheduleType.sleep,
      days: [1, 2, 3, 4, 5],
      startMinute: 21 * 60,
      endMinute: 6 * 60 + 30,
    );

    test('khung giờ qua nửa đêm: tính cả sáng hôm sau', () {
      expect(sleep.crossesMidnight, isTrue);
      expect(sleep.contains(DateTime(2026, 12, 11, 21, 0)), isTrue); // T6 21:00
      expect(sleep.contains(DateTime(2026, 12, 12, 6, 0)), isTrue); // T7 06:00, bắt đầu từ tối T6
      expect(sleep.contains(DateTime(2026, 12, 12, 21, 0)), isFalse); // T7 không chọn
      expect(sleep.contains(DateTime(2026, 12, 14, 6, 0)), isFalse); // T2 sáng: tối CN không chọn
      expect(sleep.contains(DateTime(2026, 12, 11, 20, 59)), isFalse);
    });

    test('giờ kết thúc và lần bắt đầu kế tiếp', () {
      expect(sleep.endAfter(DateTime(2026, 12, 11, 22, 0)), DateTime(2026, 12, 12, 6, 30));
      expect(sleep.endAfter(DateTime(2026, 12, 12, 5, 0)), DateTime(2026, 12, 12, 6, 30));
      // T6 22:00 -> lần sau là T2 21:00
      expect(sleep.nextStart(DateTime(2026, 12, 11, 22, 0)), DateTime(2026, 12, 14, 21, 0));
    });

    test('lưu/đọc Firestore giữ nguyên, bỏ dữ liệu hỏng', () {
      expect(ScheduleWindow.fromMap(sleep.toMap()), sleep);
      expect(ScheduleWindow.fromMap({'type': 'study', 'days': [9, 1, 1], 'start': 1140, 'end': 1230})!.days, [1]);
      expect(ScheduleWindow.fromMap({'start': 'x'}), isNull);
    });
  });

  group('ChildRules (Bước 7, 11)', () {
    final rules = ChildRules(
      weekdayLimitMinutes: 90,
      weekendLimitMinutes: 180,
      schedules: const [
        ScheduleWindow(type: ScheduleType.study, days: [5], startMinute: 20 * 60, endMinute: 21 * 60 + 30),
        ScheduleWindow(type: ScheduleType.sleep, days: [5], startMinute: 21 * 60, endMinute: 6 * 60),
      ],
    );

    test('giới hạn theo ngày thường / cuối tuần', () {
      expect(rules.limitFor(friday), 90);
      expect(rules.limitFor(DateTime(2026, 12, 12)), 180);
    });

    test('giờ ngủ được ưu tiên khi trùng giờ học', () {
      expect(rules.activeWindow(friday)!.type, ScheduleType.study);
      expect(rules.activeWindow(DateTime(2026, 12, 11, 21, 15))!.type, ScheduleType.sleep);
      expect(rules.nextBedtime(friday), DateTime(2026, 12, 11, 21, 0));
    });

    test('toMap -> fromMap giữ nguyên luật', () {
      final restored = ChildRules.fromMap(rules.toMap());
      expect(restored.copyWith(updatedAt: null), rules);
      expect(ChildRules.fromMap(null), ChildRules.empty);
    });
  });

  group('Xin thêm giờ (Bước 7)', () {
    test('chỉ cộng yêu cầu đã đồng ý trong đúng ngày; tách theo app', () {
      final extra = approvedExtraMinutes([
        _request('1', 30),
        _request('2', 15, packageName: 'com.roblox.client'),
        _request('3', 60, status: RequestStatus.denied),
        _request('4', 60, status: RequestStatus.pending),
        _request('5', 15, date: '2026-12-10'),
        _request('6', 15),
      ], '2026-12-11');
      expect(extra.total, 45);
      expect(extra.perApp, {'com.roblox.client': 15});
    });

    test('TodayAllowance: giới hạn hôm nay đã cộng giờ được thêm', () {
      final allowance = TodayAllowance.compute(
        const ChildRules(weekdayLimitMinutes: 60),
        [_request('1', 30)],
        DateTime(2026, 12, 11, 10),
      );
      expect(allowance.limitMinutes, 90);
      expect(allowance.extraMinutes, 30);
      expect(TodayAllowance.compute(ChildRules.empty, const [], friday).limit, isNull);
    });
  });

  test('Bộ luật gửi Kotlin: đúng tên trường GuardRules.kt đọc, bỏ app đã gỡ', () {
    final json = jsonDecode(
      compileGuardSnapshot(
        childName: 'Bin',
        rules: const ChildRules(
          weekdayLimitMinutes: 60,
          breakRule: BreakRule(enabled: true, afterMinutes: 30, breakMinutes: 5),
          lockNewApps: true,
        ),
        apps: const [
          ManagedApp(
            packageName: 'com.roblox.client',
            appName: 'Roblox',
            autoCategory: AppCategory.game,
            status: AppStatus.blocked,
          ),
          ManagedApp(
            packageName: 'com.duolingo',
            appName: 'Duolingo',
            autoCategory: AppCategory.study,
            alwaysAllowed: true,
            dailyLimitMinutes: 40,
          ),
          ManagedApp(packageName: 'old.app', appName: 'Cũ', autoCategory: AppCategory.other, uninstalled: true),
        ],
        requests: [_request('1', 15)],
        now: DateTime(2026, 12, 11, 9),
      ),
    ) as Map<String, dynamic>;

    expect(json['weekdayLimit'], 60);
    expect(json['weekendLimit'], 0); // 0 = không giới hạn
    expect(json['breakEnabled'], isTrue);
    expect(json['breakAfter'], 30);
    expect(json['breakMinutes'], 5);
    expect(json['lockNewApps'], isTrue);
    expect(json['apps'], {
      'com.roblox.client': {'s': 'blocked', 'a': false, 'l': 0, 'n': 'Roblox'},
      'com.duolingo': {'s': 'allowed', 'a': true, 'l': 40, 'n': 'Duolingo'},
    });
    expect(json['grants'], {'date': '2026-12-11', 'total': 15, 'perApp': <String, int>{}});
  });

  group('Bảo vệ mắt (Bước 12)', () {
    test('ước lượng khoảng cách theo mốc 30 cm', () {
      expect(estimateDistanceCm(calibrationRatio: 0.4, widthRatio: 0.4), 30);
      expect(estimateDistanceCm(calibrationRatio: 0.4, widthRatio: 0.6), closeTo(20, 0.001));
      expect(estimateDistanceCm(calibrationRatio: 0.4, widthRatio: 0), double.infinity);
    });

    test('quá gần liên tục 10 giây mới nhắc; ngồi xa ra thì đếm lại', () {
      final tracker = EyeGuardTracker(calibrationRatio: 0.4);
      final t0 = DateTime(2026, 12, 11, 15);
      const close = FaceSample(widthRatio: 0.6); // ~20 cm
      expect(tracker.add(close, t0), EyeGuardVerdict.checkCloser);
      expect(tracker.add(close, t0.add(const Duration(seconds: 4))), EyeGuardVerdict.checkCloser);
      expect(tracker.add(const FaceSample(widthRatio: 0.4), t0.add(const Duration(seconds: 6))), EyeGuardVerdict.ok);
      expect(tracker.add(close, t0.add(const Duration(seconds: 8))), EyeGuardVerdict.checkCloser);
      expect(tracker.add(close, t0.add(const Duration(seconds: 18))), EyeGuardVerdict.remindTooClose);
      expect(tracker.add(null, t0.add(const Duration(seconds: 20))), EyeGuardVerdict.ok);
    });

    test('lim dim 3 lần sau 21h -> nhắc đi ngủ (cả sau nửa đêm); ban ngày thì không', () {
      const sleepy = FaceSample(widthRatio: 0.4, leftEyeOpen: 0.1, rightEyeOpen: 0.2);
      final day = EyeGuardTracker(calibrationRatio: 0.4);
      final noon = DateTime(2026, 12, 11, 12);
      for (var i = 0; i < 5; i++) {
        expect(day.add(sleepy, noon.add(Duration(minutes: i))), EyeGuardVerdict.ok);
      }

      for (final start in [DateTime(2026, 12, 11, 21, 30), DateTime(2026, 12, 12, 0, 30)]) {
        final night = EyeGuardTracker(calibrationRatio: 0.4);
        expect(night.add(sleepy, start), EyeGuardVerdict.ok);
        expect(night.add(sleepy, start.add(const Duration(minutes: 1))), EyeGuardVerdict.ok);
        expect(night.add(sleepy, start.add(const Duration(minutes: 2))), EyeGuardVerdict.remindSleepy);
        // Không nhắc lại ngay trong 15 phút
        for (var i = 3; i < 8; i++) {
          expect(night.add(sleepy, start.add(Duration(minutes: i))), EyeGuardVerdict.ok);
        }
      }
    });
  });

  group('Phân quyền & hồ sơ (Bước 8)', () {
    final child = ChildProfile(
      id: 'c1',
      name: 'Bin',
      birthDate: DateTime(2018),
      gender: Gender.male,
      ownerId: 'mom',
      parentIds: const ['mom', 'dad', 'grandpa'],
      parentRoles: const {'dad': 'editor', 'grandpa': 'viewer'},
    );

    test('vai trò và quyền sửa luật', () {
      expect(child.roleOf('mom'), ParentRole.owner);
      expect(child.roleOf('dad'), ParentRole.editor);
      expect(child.roleOf('grandpa'), ParentRole.viewer);
      expect(child.roleOf('stranger'), isNull);
      expect(child.canEditRules('mom'), isTrue);
      expect(child.canEditRules('dad'), isTrue);
      expect(child.canEditRules('grandpa'), isFalse);
    });

    test('mã mời: nhận cả gõ tay và nội dung QR', () {
      expect(InviteCode.parse('abcd-2345'), 'ABCD2345');
      expect(InviteCode.parse(InviteCode.toQrContent('ABCD2345')), 'ABCD2345');
      expect(InviteCode.parse('ABCD1234'), isNull); // có số 1 dễ nhầm
      expect(InviteCode.parse('quanlytreem://pair?code=ABCD2345'), isNull);
      expect(InviteCode.generate(), matches(RegExp(r'^[A-HJ-NP-Z2-9]{8}$')));
    });

    test('kiểm tra tên, SĐT, mật khẩu mới', () {
      expect(ProfileValidator.validateName('  '), isNotNull);
      expect(ProfileValidator.validateName('Mẹ Bin'), isNull);
      expect(ProfileValidator.validatePhone(''), isNull);
      expect(ProfileValidator.validatePhone('0912 345 678'), isNull);
      expect(ProfileValidator.validatePhone('+84912345678'), isNull);
      expect(ProfileValidator.validatePhone('12345'), isNotNull);
      expect(ProfileValidator.validateNewPassword('abc', 'abc'), isNotNull);
      expect(ProfileValidator.validateNewPassword('matkhau1', 'matkhau2'), isNotNull);
      expect(ProfileValidator.validateNewPassword('matkhau1', 'matkhau1'), isNull);
    });
  });

  test('Thông báo phụ huynh: chỉ yêu cầu hôm nay đang chờ, cảnh báo chưa đọc trong 24 giờ, chưa báo', () {
    final now = DateTime(2026, 12, 11, 20);
    final fresh = selectParentNotifications(
      childId: 'c1',
      pending: [
        _request('r1', 30, status: RequestStatus.pending),
        _request('r2', 30, status: RequestStatus.pending, date: '2026-12-10'),
        _request('r3', 30, status: RequestStatus.pending),
      ],
      unread: [
        ChildAlert(id: 'a1', type: AlertType.blockedApp, title: 'x', message: '', createdAt: now),
        ChildAlert(
          id: 'a2',
          type: AlertType.newApp,
          title: 'y',
          message: '',
          createdAt: now.subtract(const Duration(days: 2)),
        ),
        const ChildAlert(id: 'a3', type: AlertType.newApp, title: 'z', message: '', isRead: true),
      ],
      notifiedKeys: {ParentNotifier.requestKey('c1', 'r3')},
      now: now,
    );
    expect(fresh.requests.map((r) => r.id), ['r1']);
    expect(fresh.alerts.map((a) => a.id), ['a1']);
  });

  test('Hiển thị ngày trong tuần gọn', () {
    expect(weekdaysText([1, 2, 3, 4, 5, 6, 7]), 'Hằng ngày');
    expect(weekdaysText([5, 1, 2, 3, 4]), 'T2 - T6');
    expect(weekdaysText([6, 7]), 'T7, CN');
    expect(weekdaysText([1, 3, 5]), 'T2, T4, T6');
    expect(weekdaysText(const []), 'Chưa chọn ngày');
  });
}
