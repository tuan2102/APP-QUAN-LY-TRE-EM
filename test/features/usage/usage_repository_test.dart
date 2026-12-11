import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quanlytreem/core/database/app_database.dart';
import 'package:quanlytreem/core/firebase/firestore_schema.dart';
import 'package:quanlytreem/features/devices/domain/pairing_code.dart';
import 'package:quanlytreem/features/usage/data/usage_repository.dart';
import 'package:quanlytreem/features/usage/domain/app_usage.dart';

import '../../helpers/protection_fakes.dart';

void main() {
  late AppDatabase db;
  late FakeUsageNativeSource native;
  late DateTime now;
  late DriftUsageRepository repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    native = FakeUsageNativeSource();
    now = DateTime(2026, 12, 11, 14, 30);
    repository = DriftUsageRepository(
      native: native,
      database: db,
      firestore: () => throw StateError('Không dùng Firestore trong test này'),
      firebaseReady: false,
      clock: () => now,
    );
  });

  tearDown(() => db.close());

  test('thu thập hôm nay: lưu từng app, sắp xếp giảm dần, cộng đúng tổng', () async {
    native.byDay['2026-12-11'] = [
      appUsage('Học Toán', const Duration(minutes: 20), category: AppCategory.study),
      appUsage('YouTube Kids', const Duration(minutes: 45), category: AppCategory.entertainment),
    ];

    await repository.collectRecent();
    final today = await repository.watchDay('2026-12-11').first;

    expect(today, isNotNull);
    expect(today!.total, const Duration(minutes: 65));
    expect(today.apps.map((a) => a.appName), ['YouTube Kids', 'Học Toán']);
    expect(today.apps.first.category, AppCategory.entertainment);

    // Truy vấn hôm nay tính từ 0 giờ đến đúng thời điểm hiện tại
    expect(native.queries.last, (DateTime(2026, 12, 11), now));
  });

  test('lần đầu chạy: đọc cả hôm qua; hôm qua đã chốt sau 0 giờ thì không đọc lại', () async {
    native.byDay['2026-12-10'] = [appUsage('Game', const Duration(hours: 1))];

    await repository.collectRecent();
    expect(native.queries.map((q) => UsageDay.keyOf(q.$1)), ['2026-12-10', '2026-12-11']);
    // Hôm qua đọc trọn ngày (đến 0 giờ hôm nay)
    expect(native.queries.first.$2, DateTime(2026, 12, 11));

    native.queries.clear();
    now = now.add(const Duration(minutes: 5));
    await repository.collectRecent();
    expect(native.queries.map((q) => UsageDay.keyOf(q.$1)), ['2026-12-11']);

    final yesterday = await repository.watchDay('2026-12-10').first;
    expect(yesterday!.total, const Duration(hours: 1));
  });

  test('số liệu không đổi thì không đánh dấu cần đồng bộ lại', () async {
    native.byDay['2026-12-11'] = [appUsage('Game', const Duration(minutes: 10))];
    await repository.collectRecent();
    final first = await (db.select(db.usageDays)..where((t) => t.day.equals('2026-12-11'))).getSingle();

    now = now.add(const Duration(minutes: 1));
    await repository.collectRecent();
    final second = await (db.select(db.usageDays)..where((t) => t.day.equals('2026-12-11'))).getSingle();

    expect(second.updatedAt, first.updatedAt);
    expect(second.checkedAt, now);

    native.byDay['2026-12-11'] = [appUsage('Game', const Duration(minutes: 12))];
    now = now.add(const Duration(minutes: 1));
    await repository.collectRecent();
    final third = await (db.select(db.usageDays)..where((t) => t.day.equals('2026-12-11'))).getSingle();
    expect(third.updatedAt, now);
    expect(third.totalMs, const Duration(minutes: 12).inMilliseconds);
  });

  test('Android trả thiếu / mất quyền: không ghi đè số liệu đã có', () async {
    native.byDay['2026-12-11'] = [appUsage('Game', const Duration(minutes: 30))];
    await repository.collectRecent();

    // Lần đọc sau Android trả rỗng (ví dụ dữ liệu bị dọn): giữ nguyên 30 phút
    native.byDay['2026-12-11'] = const [];
    now = now.add(const Duration(minutes: 1));
    await repository.collectRecent();
    expect((await repository.watchDay('2026-12-11').first)!.total, const Duration(minutes: 30));

    // Mất quyền: không đọc gì cả
    native.granted = false;
    native.queries.clear();
    await repository.collectRecent();
    expect(native.queries, isEmpty);
  });

  test('chỉ giữ 35 ngày gần nhất; gỡ liên kết thì xóa sạch', () async {
    await db.into(db.usageDays).insert(
      UsageDaysCompanion.insert(
        day: '2026-10-01',
        totalMs: 1000,
        updatedAt: DateTime(2026, 10, 1),
        checkedAt: DateTime(2026, 10, 1),
      ),
    );
    native.byDay['2026-12-11'] = [appUsage('Game', const Duration(minutes: 3))];

    await repository.collectRecent();
    final days = await db.select(db.usageDays).map((r) => r.day).get();
    expect(days, isNot(contains('2026-10-01')));
    expect(days, contains('2026-12-11'));

    await repository.clearLocalData();
    expect(await db.select(db.usageDays).get(), isEmpty);
    expect(await db.select(db.usageApps).get(), isEmpty);
  });

  test('chưa có Firebase: không đồng bộ, dữ liệu vẫn nằm chờ trong máy', () async {
    native.byDay['2026-12-11'] = [appUsage('Game', const Duration(minutes: 3))];
    await repository.collectRecent();

    const link = LinkedChild(childId: 'child-1', childName: 'Bin', deviceId: 'device-1');
    expect(await repository.syncPending(link), 0);
    final row = await (db.select(db.usageDays)..where((t) => t.day.equals('2026-12-11'))).getSingle();
    expect(row.syncedAt, isNull);
  });

  test('mã tài liệu Firestore: {ngày}_{deviceId}', () {
    expect(FirestoreSchema.usageDocId('2026-12-11', 'device-1'), '2026-12-11_device-1');
  });
}
