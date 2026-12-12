import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/database/app_database.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../../../core/firebase/firestore_schema.dart';
import '../../devices/domain/pairing_code.dart';
import '../../guard/data/guard_native_source.dart';
import '../../eye_care/domain/eye_guard_logic.dart' show EyeReminderKind;
import '../domain/app_usage.dart';
import '../domain/eye_care_counts.dart';
import 'usage_native_source.dart';

part 'usage_repository.g.dart';

/// Thu thập thời gian dùng máy trên máy trẻ:
/// Android (UsageStatsManager) -> drift (chạy cả khi mất mạng) -> Firestore
/// `children/{childId}/usage/{yyyy-MM-dd}_{deviceId}`.
abstract interface class UsageRepository {
  /// Đọc số liệu hôm qua (nếu chưa chốt) và hôm nay từ Android rồi lưu vào drift.
  Future<void> collectRecent();

  /// Số liệu của một ngày trong drift, tự cập nhật khi có số liệu mới.
  Stream<DailyUsage?> watchDay(String date);

  /// Đẩy các ngày có thay đổi lên Firestore. Trả về số ngày đã đồng bộ.
  Future<int> syncPending(LinkedChild link);

  /// Xóa dữ liệu sử dụng lưu trên máy (khi bố mẹ gỡ liên kết).
  Future<void> clearLocalData();

  /// Bước 12 + Nhóm 1: đếm 1 lần nhắc bảo vệ mắt / tư thế hôm nay (chỉ là con số).
  Future<void> recordEyeWarning(EyeReminderKind kind);
}

class DriftUsageRepository implements UsageRepository {
  DriftUsageRepository({
    required this._native,
    required AppDatabase database,
    required FirebaseFirestore Function() firestore,
    required this._firebaseReady,
    this._guardNative,
    DateTime Function()? clock,
  }) : _db = database,
       _firestoreOf = firestore,
       _clock = clock ?? DateTime.now;

  final UsageNativeSource _native;

  /// Đọc số lần mở app theo giờ (Bước 10); null trong unit test.
  final GuardNativeSource? _guardNative;
  final AppDatabase _db;
  final FirebaseFirestore Function() _firestoreOf;
  final bool _firebaseReady;
  final DateTime Function() _clock;

  /// Giữ số liệu trên máy 35 ngày (đủ cho thống kê tháng), cũ hơn thì xóa.
  static const keepDays = 35;

  /// Firestore giới hạn 1 MB/tài liệu -> chỉ gửi tối đa 100 app dùng nhiều nhất trong ngày.
  static const maxAppsPerDay = 100;

  /// Tối đa số dòng "app x giờ" của lịch sử mở app gửi lên mỗi ngày.
  static const maxOpenEntries = 400;

  static const _writeTimeout = Duration(seconds: 15);

  /// Tránh 2 lần thu thập/đồng bộ chồng lên nhau (hẹn giờ + mở lại app cùng lúc).
  Future<void>? _collecting;
  Future<int>? _syncing;

  @override
  Future<void> collectRecent() => _collecting ??= _collectRecent().whenComplete(() => _collecting = null);

  Future<void> _collectRecent() async {
    // Mất quyền thì Android trả danh sách rỗng -> không đọc, tránh ghi đè số liệu đã có thành 0
    if (!await _native.hasPermission()) return;
    final now = _clock();
    final today = UsageDay.startOf(now);
    final yesterday = DateTime(today.year, today.month, today.day - 1);

    // Hôm qua chỉ cần đọc lại nếu lần đọc cuối còn trước 0 giờ hôm nay (chưa chốt số liệu)
    final yesterdayRow = await _dayRow(UsageDay.keyOf(yesterday));
    if (yesterdayRow == null || yesterdayRow.checkedAt.isBefore(today)) {
      await _collectDay(yesterday, now);
    }
    await _collectDay(today, now);
    await _pruneOldDays(today);
  }

  Future<void> _collectDay(DateTime day, DateTime now) async {
    final start = UsageDay.startOf(day);
    final dayEnd = UsageDay.endOf(day);
    final end = now.isBefore(dayEnd) ? now : dayEnd;
    final apps = await _native.query(start, end);
    final opens = await _guardNative?.appOpens(start, end) ?? const <AppOpenCount>[];
    await _saveDay(UsageDay.keyOf(day), apps, now, opens: opens);
  }

  static int _openTotal(String? json) {
    if (json == null) return 0;
    try {
      final list = jsonDecode(json) as List;
      return list.fold<int>(0, (total, e) => total + ((e as Map)['n'] as num).toInt());
    } catch (_) {
      return 0;
    }
  }

  static String _encodeOpens(List<AppOpenCount> opens) => jsonEncode([
    for (final o in [...opens]..sort((a, b) => a.hour != b.hour ? a.hour.compareTo(b.hour) : b.count.compareTo(a.count)))
      {'p': o.packageName, 'h': o.hour, 'n': o.count},
  ]);

  Future<void> _saveDay(String date, List<AppUsage> apps, DateTime now, {List<AppOpenCount> opens = const []}) async {
    final totalMs = apps.fold<int>(0, (total, app) => total + app.usage.inMilliseconds);
    final openTotal = opens.fold<int>(0, (total, o) => total + o.count);

    await _db.transaction(() async {
      final existing = await _dayRow(date);
      final moreOpens = openTotal > _openTotal(existing?.opensJson);
      // Thời gian dùng trong 1 ngày chỉ tăng: số liệu không đổi (hoặc nhỏ hơn do Android trả thiếu)
      // thì giữ nguyên, chỉ ghi nhận đã đọc lúc này, không cần đồng bộ lại
      if (existing != null && totalMs <= existing.totalMs) {
        await (_db.update(_db.usageDays)..where((t) => t.day.equals(date))).write(
          moreOpens
              ? UsageDaysCompanion(checkedAt: Value(now), updatedAt: Value(now), opensJson: Value(_encodeOpens(opens)))
              : UsageDaysCompanion(checkedAt: Value(now)),
        );
        return;
      }

      await _db.into(_db.usageDays).insertOnConflictUpdate(
        UsageDaysCompanion.insert(
          day: date,
          totalMs: totalMs,
          updatedAt: now,
          checkedAt: now,
          syncedAt: Value(existing?.syncedAt),
          opensJson: Value(moreOpens || existing == null ? _encodeOpens(opens) : existing.opensJson),
          // Giữ nguyên số lần nhắc bảo vệ mắt đã đếm
          eyeTooClose: Value(existing?.eyeTooClose ?? 0),
          eyeSleepy: Value(existing?.eyeSleepy ?? 0),
          eyeFewBlinks: Value(existing?.eyeFewBlinks ?? 0),
          eyeHeadDown: Value(existing?.eyeHeadDown ?? 0),
          eyeLyingDown: Value(existing?.eyeLyingDown ?? 0),
          eyeTooDark: Value(existing?.eyeTooDark ?? 0),
        ),
      );
      await (_db.delete(_db.usageApps)..where((t) => t.day.equals(date))).go();
      await _db.batch((batch) {
        batch.insertAll(_db.usageApps, [
          for (final app in apps)
            UsageAppsCompanion.insert(
              day: date,
              packageName: app.packageName,
              appName: app.appName,
              category: app.category.key,
              totalMs: app.usage.inMilliseconds,
            ),
        ]);
      });
    });
  }

  Future<UsageDayRow?> _dayRow(String date) =>
      (_db.select(_db.usageDays)..where((t) => t.day.equals(date))).getSingleOrNull();

  Future<void> _pruneOldDays(DateTime today) async {
    final oldest = UsageDay.keyOf(DateTime(today.year, today.month, today.day - keepDays));
    await (_db.delete(_db.usageDays)..where((t) => t.day.isSmallerThanValue(oldest))).go();
  }

  @override
  Stream<DailyUsage?> watchDay(String date) {
    final query = _db.select(_db.usageDays).join([
      leftOuterJoin(_db.usageApps, _db.usageApps.day.equalsExp(_db.usageDays.day)),
    ])..where(_db.usageDays.day.equals(date));

    return query.watch().map((rows) {
      if (rows.isEmpty) return null;
      final dayRow = rows.first.readTable(_db.usageDays);
      final apps = [
        for (final row in rows)
          if (row.readTableOrNull(_db.usageApps) case final UsageAppRow app)
            AppUsage(
              packageName: app.packageName,
              appName: app.appName,
              category: AppCategory.fromKey(app.category),
              usage: Duration(milliseconds: app.totalMs),
            ),
      ]..sort((a, b) => b.usage.compareTo(a.usage));
      return DailyUsage(date: date, apps: apps, updatedAt: dayRow.updatedAt);
    });
  }

  @override
  Future<int> syncPending(LinkedChild link) =>
      _syncing ??= _syncPending(link).whenComplete(() => _syncing = null);

  Future<int> _syncPending(LinkedChild link) async {
    if (!_firebaseReady) return 0;

    // Ngày chưa từng đồng bộ, hoặc có số liệu mới hơn lần đồng bộ trước
    final pending = await (_db.select(_db.usageDays)
          ..where((t) => t.syncedAt.isNull() | t.syncedAt.isSmallerThan(t.updatedAt))
          ..orderBy([(t) => OrderingTerm.asc(t.day)]))
        .get();

    var synced = 0;
    for (final day in pending) {
      final apps = await (_db.select(_db.usageApps)
            ..where((t) => t.day.equals(day.day))
            ..orderBy([(t) => OrderingTerm.desc(t.totalMs)])
            ..limit(maxAppsPerDay))
          .get();

      try {
        await _firestoreOf()
            .collection(FirestoreSchema.children)
            .doc(link.childId)
            .collection(FirestoreSchema.usage)
            .doc(FirestoreSchema.usageDocId(day.day, link.deviceId))
            .set(_toFirestore(day, apps, link.deviceId))
            .timeout(_writeTimeout);
      } catch (e) {
        // Mất mạng / chưa đăng nhập: giữ trong drift, lần sau đồng bộ tiếp
        debugPrint('Chưa đồng bộ được thời gian sử dụng ngày ${day.day}: $e');
        break;
      }

      // Đánh dấu đúng mốc đã gửi: nếu trong lúc gửi có số liệu mới thì lần sau gửi tiếp
      await (_db.update(_db.usageDays)..where((t) => t.day.equals(day.day))).write(
        UsageDaysCompanion(syncedAt: Value(day.updatedAt)),
      );
      synced++;
    }
    return synced;
  }

  static Map<String, Object?> _toFirestore(UsageDayRow day, List<UsageAppRow> apps, String deviceId) {
    int minutesOf(int ms) => (ms / 60000).round();
    List<Object?> opens = const [];
    try {
      opens = (jsonDecode(day.opensJson ?? '[]') as List).take(maxOpenEntries).toList();
    } catch (_) {}
    return {
      UsageFields.date: day.day,
      UsageFields.deviceId: deviceId,
      UsageFields.totalMinutes: minutesOf(day.totalMs),
      UsageFields.apps: [
        for (final app in apps)
          if (minutesOf(app.totalMs) > 0)
            {
              UsageFields.appPackage: app.packageName,
              UsageFields.appName: app.appName,
              UsageFields.appCategory: app.category,
              UsageFields.appMinutes: minutesOf(app.totalMs),
            },
      ],
      UsageFields.opens: opens,
      ...eyeCountsOf(day).toFirestore(),
      UsageFields.updatedAt: FieldValue.serverTimestamp(),
    };
  }

  /// Số lần nhắc bảo vệ mắt lưu trong một ngày.
  static EyeCareCounts eyeCountsOf(UsageDayRow day) => EyeCareCounts({
    EyeReminderKind.tooClose: day.eyeTooClose,
    EyeReminderKind.sleepy: day.eyeSleepy,
    EyeReminderKind.fewBlinks: day.eyeFewBlinks,
    EyeReminderKind.headDown: day.eyeHeadDown,
    EyeReminderKind.lyingDown: day.eyeLyingDown,
    EyeReminderKind.tooDark: day.eyeTooDark,
  });

  static UsageDaysCompanion _eyeColumns(EyeCareCounts counts) => UsageDaysCompanion(
    eyeTooClose: Value(counts[EyeReminderKind.tooClose]),
    eyeSleepy: Value(counts[EyeReminderKind.sleepy]),
    eyeFewBlinks: Value(counts[EyeReminderKind.fewBlinks]),
    eyeHeadDown: Value(counts[EyeReminderKind.headDown]),
    eyeLyingDown: Value(counts[EyeReminderKind.lyingDown]),
    eyeTooDark: Value(counts[EyeReminderKind.tooDark]),
  );

  @override
  Future<void> recordEyeWarning(EyeReminderKind kind) async {
    final now = _clock();
    final date = UsageDay.keyOf(now);
    await _db.transaction(() async {
      final existing = await _dayRow(date);
      final counts = (existing == null ? EyeCareCounts.empty : eyeCountsOf(existing)).increment(kind);
      final eye = _eyeColumns(counts);
      if (existing == null) {
        await _db.into(_db.usageDays).insert(
          UsageDaysCompanion.insert(
            day: date,
            totalMs: 0,
            updatedAt: now,
            checkedAt: DateTime.fromMillisecondsSinceEpoch(0),
            eyeTooClose: eye.eyeTooClose,
            eyeSleepy: eye.eyeSleepy,
            eyeFewBlinks: eye.eyeFewBlinks,
            eyeHeadDown: eye.eyeHeadDown,
            eyeLyingDown: eye.eyeLyingDown,
            eyeTooDark: eye.eyeTooDark,
          ),
        );
        return;
      }
      await (_db.update(_db.usageDays)..where((t) => t.day.equals(date))).write(
        eye.copyWith(updatedAt: Value(now)),
      );
    });
  }

  @override
  Future<void> clearLocalData() async {
    await _db.transaction(() async {
      await _db.delete(_db.usageApps).go();
      await _db.delete(_db.usageDays).go();
    });
  }
}

@Riverpod(keepAlive: true)
UsageRepository usageRepository(Ref ref) => DriftUsageRepository(
  native: ref.watch(usageNativeSourceProvider),
  database: ref.watch(appDatabaseProvider),
  firestore: () => ref.read(firestoreProvider),
  firebaseReady: ref.watch(firebaseReadyProvider),
  guardNative: ref.watch(guardNativeSourceProvider),
);
