import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_database.g.dart';

/// Tổng thời gian dùng máy mỗi ngày trên máy trẻ (cache khi mất mạng).
@DataClassName('UsageDayRow')
class UsageDays extends Table {
  /// Ngày dạng yyyy-MM-dd.
  TextColumn get day => text()();

  IntColumn get totalMs => integer()();

  /// Lần cuối số liệu thay đổi.
  DateTimeColumn get updatedAt => dateTime()();

  /// Lần cuối đọc lại từ Android (kể cả khi số liệu không đổi).
  DateTimeColumn get checkedAt => dateTime()();

  /// Lần cuối đẩy lên Firestore thành công; null = chưa đồng bộ.
  DateTimeColumn get syncedAt => dateTime().nullable()();

  /// Bước 10: số lần mở từng app theo giờ, JSON `[{"p": package, "h": giờ, "n": số lần}]`.
  TextColumn get opensJson => text().nullable()();

  /// Bước 12: số lần nhắc "ngồi xa màn hình" trong ngày (chỉ đếm, không lưu ảnh).
  IntColumn get eyeTooClose => integer().withDefault(const Constant(0))();

  /// Bước 12: số lần nhắc "mắt mỏi, đi ngủ" trong ngày.
  IntColumn get eyeSleepy => integer().withDefault(const Constant(0))();

  /// Nhóm 1: số lần nhắc ít chớp mắt / cúi đầu lâu / nằm dùng máy / phòng quá tối.
  IntColumn get eyeFewBlinks => integer().withDefault(const Constant(0))();

  IntColumn get eyeHeadDown => integer().withDefault(const Constant(0))();

  IntColumn get eyeLyingDown => integer().withDefault(const Constant(0))();

  IntColumn get eyeTooDark => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {day};
}

/// Thời gian dùng từng app trong ngày.
@DataClassName('UsageAppRow')
class UsageApps extends Table {
  TextColumn get day => text().references(UsageDays, #day, onDelete: KeyAction.cascade)();

  TextColumn get packageName => text()();

  TextColumn get appName => text()();

  TextColumn get category => text()();

  IntColumn get totalMs => integer()();

  @override
  Set<Column> get primaryKey => {day, packageName};
}

/// Bản sao luật của bố mẹ trên máy trẻ (Bước 7, 10, 11): vẫn áp dụng khi mất mạng.
/// Lưu nguyên JSON để không phải đổi bảng mỗi khi luật có thêm trường.
@DataClassName('GuardCacheRow')
class GuardCache extends Table {
  TextColumn get childId => text()();

  /// `rules/current` dạng JSON (ChildRules).
  TextColumn get rulesJson => text()();

  /// Trạng thái từng app (`apps/{package}`, không gồm icon) dạng JSON.
  TextColumn get appsJson => text()();

  /// Yêu cầu xin thêm giờ của hôm nay dạng JSON.
  TextColumn get requestsJson => text()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {childId};
}

/// CSDL SQLite cục bộ (drift). Mở được ở cả isolate chính và isolate nền của workmanager.
@DriftDatabase(tables: [UsageDays, UsageApps, GuardCache])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openDefault());

  static QueryExecutor _openDefault() => driftDatabase(name: 'quanlytreem');

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(usageDays, usageDays.opensJson);
        await m.addColumn(usageDays, usageDays.eyeTooClose);
        await m.addColumn(usageDays, usageDays.eyeSleepy);
        await m.createTable(guardCache);
      }
      if (from < 3) {
        await m.addColumn(usageDays, usageDays.eyeFewBlinks);
        await m.addColumn(usageDays, usageDays.eyeHeadDown);
        await m.addColumn(usageDays, usageDays.eyeLyingDown);
        await m.addColumn(usageDays, usageDays.eyeTooDark);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      // App và tác vụ nền có thể ghi cùng lúc -> chờ tối đa 5 giây thay vì báo "database is locked"
      await customStatement('PRAGMA busy_timeout = 5000');
    },
  );
}

@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
}
