import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../../../core/firebase/firestore_schema.dart';
import '../../apps/data/managed_apps_repository.dart';
import '../domain/app_usage.dart';
import '../domain/usage_stats.dart';

part 'usage_stats_repository.g.dart';

/// Phụ huynh đọc thời gian sử dụng của con từ Firestore (cập nhật realtime).
abstract interface class UsageStatsRepository {
  /// Các tài liệu có `date` trong [range] (mọi máy của trẻ).
  Stream<List<UsageRecord>> watchRecords(String childId, DayRange range);
}

class FirestoreUsageStatsRepository implements UsageStatsRepository {
  FirestoreUsageStatsRepository({
    required FirebaseFirestore Function() firestore,
    required this._firebaseReady,
  }) : _firestoreOf = firestore;

  final FirebaseFirestore Function() _firestoreOf;
  final bool _firebaseReady;

  @override
  Stream<List<UsageRecord>> watchRecords(String childId, DayRange range) {
    if (!_firebaseReady) return Stream.value(const []);
    // Chỉ lọc khoảng trên 1 trường `date` -> không cần tạo chỉ mục (index) riêng
    return _firestoreOf()
        .collection(FirestoreSchema.children)
        .doc(childId)
        .collection(FirestoreSchema.usage)
        .where(UsageFields.date, isGreaterThanOrEqualTo: range.firstKey)
        .where(UsageFields.date, isLessThanOrEqualTo: range.lastKey)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((d) => _fromData(d.data())).nonNulls.toList())
        .handleError((Object e) => throw mapDataError(e));
  }

  static UsageRecord? _fromData(Map<String, dynamic> data) {
    final date = data[UsageFields.date];
    if (date is! String) return null;
    final rawApps = data[UsageFields.apps];
    final rawOpens = data[UsageFields.opens];
    return UsageRecord(
      date: date,
      deviceId: (data[UsageFields.deviceId] as String?) ?? '',
      totalMinutes: (data[UsageFields.totalMinutes] as num?)?.toInt() ?? 0,
      apps: [
        if (rawApps is List)
          for (final item in rawApps)
            if (item is Map && item[UsageFields.appPackage] is String)
              AppMinutes(
                packageName: item[UsageFields.appPackage] as String,
                appName: (item[UsageFields.appName] as String?) ?? item[UsageFields.appPackage] as String,
                category: AppCategory.fromKey(item[UsageFields.appCategory] as String?),
                minutes: (item[UsageFields.appMinutes] as num?)?.toInt() ?? 0,
              ),
      ],
      opens: [
        if (rawOpens is List)
          for (final item in rawOpens)
            if (item is Map && item[UsageFields.openPackage] is String)
              HourlyOpen(
                packageName: item[UsageFields.openPackage] as String,
                hour: (item[UsageFields.openHour] as num?)?.toInt() ?? 0,
                count: (item[UsageFields.openCount] as num?)?.toInt() ?? 0,
              ),
      ],
      eyeTooClose: (data[UsageFields.eyeTooClose] as num?)?.toInt() ?? 0,
      eyeSleepy: (data[UsageFields.eyeSleepy] as num?)?.toInt() ?? 0,
    );
  }
}

@Riverpod(keepAlive: true)
UsageStatsRepository usageStatsRepository(Ref ref) => FirestoreUsageStatsRepository(
  firestore: () => ref.read(firestoreProvider),
  firebaseReady: ref.watch(firebaseReadyProvider),
);

/// Tổng hợp thống kê của một trẻ trong một kỳ, tự cập nhật khi máy trẻ gửi số liệu mới.
/// Áp dụng nhóm ứng dụng bố mẹ đã sửa tay (Bước 10).
@riverpod
Stream<UsageSummary> usageSummary(Ref ref, String childId, StatsWindow window) {
  final overrides = <String, AppCategory>{
    for (final app in ref.watch(managedAppsProvider(childId)).value ?? const [])
      if (app.categoryOverride != null) app.packageName: app.categoryOverride!,
  };
  return ref
      .watch(usageStatsRepositoryProvider)
      .watchRecords(childId, window.queryRange)
      .map((records) => UsageSummary.from(window, records, categoryOverrides: overrides));
}
