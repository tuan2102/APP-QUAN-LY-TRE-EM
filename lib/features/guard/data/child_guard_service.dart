import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/database/app_database.dart';
import '../../../core/notifications/local_notifications.dart';
import '../../../core/storage/preferences_provider.dart';
import '../../alerts/data/alerts_repository.dart';
import '../../alerts/domain/child_alert.dart';
import '../../apps/data/managed_apps_repository.dart';
import '../../apps/domain/managed_app.dart';
import '../../devices/domain/pairing_code.dart';
import '../../rules/data/extra_time_repository.dart';
import '../../rules/data/rules_repository.dart';
import '../../rules/domain/child_rules.dart';
import '../../rules/domain/extra_time_request.dart';
import '../../usage/domain/app_usage.dart';
import '../domain/guard_snapshot.dart';
import 'guard_native_source.dart';

part 'child_guard_service.g.dart';

/// Bản sao luật trên máy trẻ (đọc từ drift).
class GuardState {
  const GuardState({required this.rules, required this.apps, required this.requests, this.updatedAt});

  static const empty = GuardState(rules: ChildRules.empty, apps: [], requests: []);

  final ChildRules rules;
  final List<ManagedApp> apps;

  /// Yêu cầu xin thêm giờ (chỉ của hôm nay).
  final List<ExtraTimeRequest> requests;
  final DateTime? updatedAt;
}

/// Phía máy trẻ: giữ luật của bố mẹ trong drift (chạy khi mất mạng), chuyển xuống Kotlin để
/// khóa app, gửi sự kiện "cố mở app bị chặn" và danh sách app đã cài lên Firestore.
class ChildGuardService {
  ChildGuardService({
    required this._native,
    required AppDatabase database,
    required RulesRepository Function() rules,
    required ManagedAppsRepository Function() apps,
    required ExtraTimeRepository Function() requests,
    required AlertsRepository Function() alerts,
    required this._prefs,
    this._notifications,
    DateTime Function()? clock,
  }) : _db = database,
       _rulesOf = rules,
       _appsOf = apps,
       _requestsOf = requests,
       _alertsOf = alerts,
       _clock = clock ?? DateTime.now;

  final GuardNativeSource _native;
  final AppDatabase _db;
  final RulesRepository Function() _rulesOf;
  final ManagedAppsRepository Function() _appsOf;
  final ExtraTimeRepository Function() _requestsOf;
  final AlertsRepository Function() _alertsOf;
  final SharedPreferencesWithCache _prefs;
  final LocalNotifications? _notifications;
  final DateTime Function() _clock;

  /// Các lần ghi luật nối tiếp nhau (luật, app, yêu cầu có thể đổi cùng lúc).
  Future<void> _saveQueue = Future.value();

  Future<int>? _uploading;
  Future<AppsSyncResult?>? _syncingApps;

  // ------------------------------------------------------------------ drift
  Future<GuardState?> loadCache(String childId) async {
    final row = await (_db.select(_db.guardCache)..where((t) => t.childId.equals(childId))).getSingleOrNull();
    return row == null ? null : _decode(row);
  }

  Stream<GuardState> watchCache(String childId) =>
      (_db.select(_db.guardCache)..where((t) => t.childId.equals(childId)))
          .watchSingleOrNull()
          .map((row) => row == null ? GuardState.empty : _decode(row));

  /// Ghi phần nào có (null = giữ nguyên bản cũ) rồi chuyển luật mới xuống Kotlin.
  Future<void> save(
    LinkedChild link, {
    ChildRules? rules,
    List<ManagedApp>? apps,
    List<ExtraTimeRequest>? requests,
  }) {
    final next = _saveQueue.then((_) => _save(link, rules: rules, apps: apps, requests: requests));
    _saveQueue = next.catchError((Object e) => debugPrint('Không lưu được luật: $e'));
    return next;
  }

  Future<void> _save(
    LinkedChild link, {
    ChildRules? rules,
    List<ManagedApp>? apps,
    List<ExtraTimeRequest>? requests,
  }) async {
    if (requests != null) await notifyRequestResults(requests);
    final current = await loadCache(link.childId) ?? GuardState.empty;
    final next = GuardState(
      rules: rules ?? current.rules,
      apps: apps ?? current.apps,
      requests: requests ?? current.requests,
      updatedAt: _clock(),
    );
    await _db.into(_db.guardCache).insertOnConflictUpdate(
      GuardCacheCompanion.insert(
        childId: link.childId,
        rulesJson: jsonEncode(_rulesToJson(next.rules)),
        appsJson: jsonEncode([for (final a in next.apps) _appToJson(a)]),
        requestsJson: jsonEncode([for (final r in next.requests) _requestToJson(r)]),
        updatedAt: next.updatedAt!,
      ),
    );
    await _push(link, next);
  }

  /// Chuyển bản đang lưu xuống Kotlin (khi mở app / tác vụ nền, kể cả khi mất mạng).
  Future<void> pushCached(LinkedChild link) async {
    final cached = await loadCache(link.childId);
    if (cached != null) await _push(link, cached);
  }

  Future<void> _push(LinkedChild link, GuardState state) async {
    final json = compileGuardSnapshot(
      childName: link.childName,
      rules: state.rules,
      apps: state.apps,
      requests: state.requests,
      now: _clock(),
    );
    if (!await _native.saveSnapshot(json) && _native.isSupported) {
      debugPrint('Kotlin không nhận bộ luật mới');
    }
  }

  /// Tác vụ nền: đọc lại luật, trạng thái app, yêu cầu hôm nay từ server.
  Future<void> refreshFromServer(LinkedChild link) async {
    final today = UsageDay.keyOf(_clock());
    final (rules, apps, requests) = await (
      _rulesOf().fetchRules(link.childId),
      _appsOf().fetchApps(link.childId),
      _requestsOf().fetchDay(link.childId, today),
    ).wait;
    await save(link, rules: rules, apps: apps, requests: requests);
  }

  /// Báo cho trẻ kết quả yêu cầu xin thêm giờ (mỗi yêu cầu 1 lần).
  Future<void> notifyRequestResults(List<ExtraTimeRequest> requests) async {
    final notifications = _notifications;
    if (notifications == null) return;
    final notified = _prefs.getStringList(PrefKeys.notifiedRequestResults) ?? const <String>[];
    final fresh = requests.where((r) => !r.isPending && !notified.contains(r.id)).toList();
    if (fresh.isEmpty) return;
    for (final r in fresh) {
      final approved = r.status == RequestStatus.approved;
      final target = r.appName == null || r.packageName == null ? '' : ' cho ${r.appName}';
      await notifications.show(
        id: LocalNotifications.idFor('result_${r.id}'),
        title: approved ? '🎉 Bố mẹ đã đồng ý!' : 'Bố mẹ chưa đồng ý lần này',
        body: approved
            ? 'Con được thêm ${r.minutes} phút$target hôm nay. Dùng máy vui vẻ nhé!'
            : 'Yêu cầu thêm ${r.minutes} phút chưa được đồng ý. Con nghỉ ngơi hoặc nói chuyện với bố mẹ nhé.',
      );
    }
    final kept = [...notified, ...fresh.map((r) => r.id)];
    await _prefs.setStringList(
      PrefKeys.notifiedRequestResults,
      kept.length > 100 ? kept.sublist(kept.length - 100) : kept,
    );
  }

  // ------------------------------------------------------------------ sự kiện native -> Firestore
  /// Gửi các sự kiện Kotlin ghi lại (cố mở app bị chặn, cài/gỡ app) lên Firestore.
  /// Trả về số sự kiện đã gửi.
  Future<int> uploadEvents(LinkedChild link) =>
      _uploading ??= _uploadEvents(link).whenComplete(() => _uploading = null);

  Future<int> _uploadEvents(LinkedChild link) async {
    final events = await _native.peekEvents();
    if (events.isEmpty) return 0;
    final childName = link.childName.isEmpty ? 'Con' : link.childName;
    final alerts = [
      for (final e in events.where((e) => e.type == 'blocked_app'))
        NewAlert(
          type: AlertType.blockedApp,
          title: '$childName cố mở ${e.appName}',
          message: '${blockReasonText(e.reason)} · lúc ${_clockText(e.time)}',
          packageName: e.packageName,
        ),
    ];
    try {
      await _alertsOf().addAll(link, alerts);
      if (events.any((e) => e.type == 'new_app' || e.type == 'app_removed')) {
        await syncApps(link);
      }
      await _native.ackEvents(events.map((e) => e.id).reduce((a, b) => a > b ? a : b));
      return events.length;
    } catch (e) {
      // Mất mạng: sự kiện vẫn nằm trong hàng đợi của Kotlin, lần sau gửi tiếp
      debugPrint('Chưa gửi được sự kiện khóa app: $e');
      return 0;
    }
  }

  static String _clockText(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  // ------------------------------------------------------------------ danh sách app
  /// Đẩy danh sách app đã cài lên Firestore (app mới -> báo bố mẹ, khóa chờ duyệt nếu bật).
  Future<AppsSyncResult?> syncApps(LinkedChild link) =>
      _syncingApps ??= _syncApps(link).whenComplete(() => _syncingApps = null);

  Future<AppsSyncResult?> _syncApps(LinkedChild link) async {
    if (!_native.isSupported) return null;
    final installed = await _native.installedApps();
    if (installed.isEmpty) return null;
    final rules = (await loadCache(link.childId))?.rules ?? ChildRules.empty;
    final isFirstSync = _prefs.getString(PrefKeys.appsSyncedChildId) != link.childId;
    try {
      final result = await _appsOf().syncInstalled(
        link,
        installed,
        lockNewApps: rules.lockNewApps,
        isFirstSync: isFirstSync,
      );
      if (isFirstSync) await _prefs.setString(PrefKeys.appsSyncedChildId, link.childId);
      return result;
    } catch (e) {
      debugPrint('Chưa đồng bộ được danh sách app: $e');
      return null;
    }
  }

  /// Gỡ liên kết: xóa luật trên máy và trong Kotlin.
  Future<void> clear() async {
    await _db.delete(_db.guardCache).go();
    await _prefs.remove(PrefKeys.appsSyncedChildId);
    await _native.clear();
  }

  // ------------------------------------------------------------------ JSON cho drift
  static GuardState _decode(GuardCacheRow row) {
    Object? parse(String raw) {
      try {
        return jsonDecode(raw);
      } catch (_) {
        return null;
      }
    }

    final rules = parse(row.rulesJson);
    final apps = parse(row.appsJson);
    final requests = parse(row.requestsJson);
    return GuardState(
      rules: rules is Map ? ChildRules.fromMap(rules.cast<String, Object?>()) : ChildRules.empty,
      apps: [
        if (apps is List)
          for (final a in apps.whereType<Map>())
            ?ManagedApp.fromMap((a['packageName'] as String?) ?? '', a.cast<String, Object?>()),
      ],
      requests: [
        if (requests is List)
          for (final r in requests.whereType<Map>())
            ?ExtraTimeRequest.fromMap((r['id'] as String?) ?? '', r.cast<String, Object?>()),
      ],
      updatedAt: row.updatedAt,
    );
  }

  static Map<String, Object?> _rulesToJson(ChildRules rules) => {
    ...rules.toMap(),
    RulesFields.updatedAt: rules.updatedAt?.millisecondsSinceEpoch,
    RulesFields.updatedBy: rules.updatedBy,
  };

  // Không lưu icon trong drift (máy trẻ không cần hiện icon)
  static Map<String, Object?> _appToJson(ManagedApp a) => {
    'packageName': a.packageName,
    AppFields.appName: a.appName,
    AppFields.autoCategory: a.autoCategory.key,
    AppFields.categoryOverride: a.categoryOverride?.key,
    AppFields.status: a.status.key,
    AppFields.alwaysAllowed: a.alwaysAllowed,
    AppFields.dailyLimitMinutes: a.dailyLimitMinutes,
    AppFields.uninstalled: a.uninstalled,
  };

  static Map<String, Object?> _requestToJson(ExtraTimeRequest r) => {
    'id': r.id,
    RequestFields.deviceId: r.deviceId,
    RequestFields.minutes: r.minutes,
    RequestFields.reason: r.reason,
    RequestFields.date: r.date,
    RequestFields.status: r.status.key,
    RequestFields.packageName: r.packageName,
    RequestFields.appName: r.appName,
    RequestFields.createdAt: r.createdAt?.toIso8601String(),
  };
}

/// Lý do khóa dạng câu cho bố mẹ đọc.
String blockReasonText(String reason) => switch (reason) {
  'blocked' => 'Ứng dụng đang bị chặn',
  'sleep' => 'Đang trong giờ ngủ',
  'study' => 'Đang trong giờ học',
  'break' => 'Đang nghỉ giải lao',
  'daily_limit' => 'Đã hết giờ dùng máy hôm nay',
  'app_limit' => 'Đã hết giờ dùng ứng dụng này hôm nay',
  _ => 'Ứng dụng bị khóa',
};

@Riverpod(keepAlive: true)
ChildGuardService childGuardService(Ref ref) => ChildGuardService(
  native: ref.watch(guardNativeSourceProvider),
  database: ref.watch(appDatabaseProvider),
  rules: () => ref.read(rulesRepositoryProvider),
  apps: () => ref.read(managedAppsRepositoryProvider),
  requests: () => ref.read(extraTimeRepositoryProvider),
  alerts: () => ref.read(alertsRepositoryProvider),
  prefs: ref.watch(sharedPreferencesProvider),
  notifications: ref.watch(localNotificationsProvider),
);
