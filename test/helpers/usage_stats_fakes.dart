import 'dart:async';

import 'package:quanlytreem/features/usage/data/usage_stats_repository.dart';
import 'package:quanlytreem/features/usage/domain/app_usage.dart';
import 'package:quanlytreem/features/usage/domain/usage_stats.dart';

/// Firestore giả cho màn thống kê: trả các bản ghi nằm trong khoảng được hỏi,
/// có thể thêm bản ghi giữa chừng để thử cập nhật realtime.
class FakeUsageStatsRepository implements UsageStatsRepository {
  FakeUsageStatsRepository([List<UsageRecord>? records]) : records = [...?records];

  final List<UsageRecord> records;
  final _changes = StreamController<void>.broadcast();

  void add(UsageRecord record) {
    records.add(record);
    _changes.add(null);
  }

  @override
  Stream<List<UsageRecord>> watchRecords(String childId, DayRange range) async* {
    List<UsageRecord> inRange() => [
      for (final r in records)
        if (r.date.compareTo(range.firstKey) >= 0 && r.date.compareTo(range.lastKey) <= 0) r,
    ];
    yield inRange();
    await for (final _ in _changes.stream) {
      yield inRange();
    }
  }
}

UsageRecord usageRecord(DateTime day, Map<String, int> appMinutes, {String deviceId = 'device-1'}) {
  final apps = [
    for (final e in appMinutes.entries)
      AppMinutes(
        packageName: e.key,
        appName: _names[e.key] ?? e.key,
        category: _categories[e.key] ?? AppCategory.other,
        minutes: e.value,
      ),
  ];
  return UsageRecord(
    date: UsageDay.keyOf(day),
    deviceId: deviceId,
    totalMinutes: apps.fold(0, (sum, a) => sum + a.minutes),
    apps: apps,
  );
}

const _names = {
  'com.google.android.youtube': 'YouTube',
  'com.duolingo': 'Duolingo',
  'com.roblox.client': 'Roblox',
  'com.zing.zalo': 'Zalo',
};

const _categories = {
  'com.google.android.youtube': AppCategory.entertainment,
  'com.duolingo': AppCategory.study,
  'com.roblox.client': AppCategory.game,
  'com.zing.zalo': AppCategory.social,
};
