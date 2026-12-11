import 'dart:async';

import 'package:quanlytreem/features/devices/domain/pairing_code.dart';
import 'package:quanlytreem/features/protection/data/background_scheduler.dart';
import 'package:quanlytreem/features/protection/data/protection_native_source.dart';
import 'package:quanlytreem/features/usage/data/usage_native_source.dart';
import 'package:quanlytreem/features/usage/data/usage_repository.dart';
import 'package:quanlytreem/features/usage/domain/app_usage.dart';

/// Kênh native "quanlytreem/usage" giả: trả số liệu cố định, có thể đổi giữa chừng.
class FakeUsageNativeSource extends UsageNativeSource {
  FakeUsageNativeSource({this.granted = true, Map<String, List<AppUsage>>? byDay})
    : byDay = byDay ?? {};

  bool granted;

  /// Số liệu theo ngày `yyyy-MM-dd` (ngày của mốc bắt đầu truy vấn).
  final Map<String, List<AppUsage>> byDay;

  final queries = <(DateTime, DateTime)>[];

  @override
  bool get isSupported => true;

  @override
  Future<bool> hasPermission() async => granted;

  @override
  Future<void> openSettings() async {}

  @override
  Future<List<AppUsage>> query(DateTime start, DateTime end) async {
    queries.add((start, end));
    return byDay[UsageDay.keyOf(start)] ?? const [];
  }
}

/// Kênh native "quanlytreem/protection" giả: ghi lại dịch vụ bảo vệ đang bật hay tắt.
class FakeProtectionNativeSource implements ProtectionNativeSource {
  bool serviceRunning = false;

  @override
  bool get isSupported => true;

  @override
  Future<bool> hasNotificationPermission() async => true;

  @override
  Future<bool> isIgnoringBatteryOptimizations() async => false;

  @override
  Future<bool> isProtectionActive() async => serviceRunning;

  @override
  Future<void> openBatteryOptimizationSettings() async {}

  @override
  Future<void> openNotificationSettings() async {}

  @override
  Future<void> startService({String? summary}) async => serviceRunning = true;

  @override
  Future<void> stopService() async => serviceRunning = false;
}

/// workmanager giả: chỉ nhớ tác vụ nền đang bật hay tắt.
class FakeBackgroundScheduler implements BackgroundScheduler {
  bool enabled = false;

  @override
  bool get isSupported => true;

  @override
  Future<void> enableUsageSync() async => enabled = true;

  @override
  Future<void> disableUsageSync() async => enabled = false;

  bool parentCheckEnabled = false;

  @override
  Future<void> enableParentCheck() async => parentCheckEnabled = true;

  @override
  Future<void> disableParentCheck() async => parentCheckEnabled = false;
}

/// Kho thời gian sử dụng giả trong bộ nhớ (thay drift trong widget test).
/// Bản drift thật được kiểm tra riêng ở test/features/usage/usage_repository_test.dart.
class FakeUsageRepository implements UsageRepository {
  FakeUsageRepository(this.native);

  final FakeUsageNativeSource native;
  final days = <String, DailyUsage>{};
  final _changes = StreamController<void>.broadcast();
  int syncCount = 0;

  @override
  Future<void> collectRecent() async {
    final now = DateTime.now();
    final apps = await native.query(UsageDay.startOf(now), now);
    final date = UsageDay.keyOf(now);
    days[date] = DailyUsage(date: date, apps: [...apps]..sort((a, b) => b.usage.compareTo(a.usage)), updatedAt: now);
    _changes.add(null);
  }

  @override
  Stream<DailyUsage?> watchDay(String date) async* {
    yield days[date];
    await for (final _ in _changes.stream) {
      yield days[date];
    }
  }

  @override
  Future<int> syncPending(LinkedChild link) async => ++syncCount;

  @override
  Future<void> clearLocalData() async {
    days.clear();
    _changes.add(null);
  }

  int eyeTooClose = 0;
  int eyeSleepy = 0;

  @override
  Future<void> recordEyeWarning({required bool tooClose}) async {
    if (tooClose) {
      eyeTooClose++;
    } else {
      eyeSleepy++;
    }
  }
}

AppUsage appUsage(String name, Duration usage, {AppCategory category = AppCategory.other}) => AppUsage(
  packageName: 'com.example.${name.toLowerCase().replaceAll(' ', '')}',
  appName: name,
  category: category,
  usage: usage,
);
