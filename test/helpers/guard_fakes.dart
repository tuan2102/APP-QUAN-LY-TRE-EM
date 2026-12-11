import 'dart:async';

import 'package:quanlytreem/core/storage/preferences_provider.dart';
import 'package:quanlytreem/features/alerts/data/alerts_repository.dart';
import 'package:quanlytreem/features/alerts/domain/child_alert.dart';
import 'package:quanlytreem/features/apps/data/managed_apps_repository.dart';
import 'package:quanlytreem/features/apps/domain/managed_app.dart';
import 'package:quanlytreem/features/devices/domain/pairing_code.dart';
import 'package:quanlytreem/features/rules/data/extra_time_repository.dart';
import 'package:quanlytreem/features/rules/data/rules_repository.dart';
import 'package:quanlytreem/features/rules/domain/child_rules.dart';
import 'package:quanlytreem/features/rules/domain/extra_time_request.dart';
import 'package:quanlytreem/features/usage/domain/app_usage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// shared_preferences thật nhưng lưu trong bộ nhớ (mỗi test 1 bản trống).
Future<SharedPreferencesWithCache> testPreferences([Map<String, Object> initial = const {}]) async {
  SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.withData(initial);
  return openPreferences();
}

/// `children/{id}/rules/current` giả.
class FakeRulesRepository implements RulesRepository {
  FakeRulesRepository([ChildRules initial = ChildRules.empty]) : current = initial;

  ChildRules current;
  final saved = <ChildRules>[];
  final _changes = StreamController<ChildRules>.broadcast();

  @override
  Stream<ChildRules> watchRules(String childId) async* {
    yield current;
    yield* _changes.stream;
  }

  @override
  Future<ChildRules?> fetchRules(String childId) async => current;

  @override
  Future<void> saveRules(String childId, ChildRules rules) async {
    saved.add(rules);
    current = rules;
    _changes.add(rules);
  }
}

/// `children/{id}/apps` giả.
class FakeManagedAppsRepository implements ManagedAppsRepository {
  FakeManagedAppsRepository([List<ManagedApp> apps = const []]) : apps = [...apps];

  final List<ManagedApp> apps;
  final updates = <(String, AppStatus?)>[];
  final _changes = StreamController<List<ManagedApp>>.broadcast();

  @override
  Stream<List<ManagedApp>> watchApps(String childId) async* {
    yield List.unmodifiable(apps);
    yield* _changes.stream;
  }

  @override
  Future<List<ManagedApp>?> fetchApps(String childId) async => apps;

  @override
  Future<void> updateApp(
    String childId,
    String packageName, {
    AppStatus? status,
    bool? alwaysAllowed,
    int? dailyLimitMinutes,
    bool clearLimit = false,
    AppCategory? category,
  }) async {
    updates.add((packageName, status));
    final index = apps.indexWhere((a) => a.packageName == packageName);
    if (index < 0) return;
    final a = apps[index];
    apps[index] = ManagedApp(
      packageName: a.packageName,
      appName: a.appName,
      autoCategory: a.autoCategory,
      categoryOverride: category ?? a.categoryOverride,
      icon: a.icon,
      status: status ?? a.status,
      alwaysAllowed: alwaysAllowed ?? a.alwaysAllowed,
      dailyLimitMinutes: clearLimit ? null : (dailyLimitMinutes ?? a.dailyLimitMinutes),
    );
    _changes.add(List.unmodifiable(apps));
  }

  @override
  Future<AppsSyncResult> syncInstalled(
    LinkedChild link,
    List<InstalledApp> installed, {
    required bool lockNewApps,
    required bool isFirstSync,
  }) async => const AppsSyncResult(added: 0, updated: 0, newApps: []);
}

/// `children/{id}/requests` giả.
class FakeExtraTimeRepository implements ExtraTimeRepository {
  FakeExtraTimeRepository([List<ExtraTimeRequest> requests = const []]) : requests = [...requests];

  final List<ExtraTimeRequest> requests;
  final responses = <(String, bool)>[];
  final _changes = StreamController<void>.broadcast();

  Stream<List<ExtraTimeRequest>> _watch(bool Function(ExtraTimeRequest) test) async* {
    yield requests.where(test).toList();
    await for (final _ in _changes.stream) {
      yield requests.where(test).toList();
    }
  }

  @override
  Future<void> create(
    LinkedChild link, {
    required int minutes,
    required String reason,
    String? packageName,
    String? appName,
  }) async {
    requests.add(
      ExtraTimeRequest(
        id: 'r${requests.length + 1}',
        deviceId: link.deviceId,
        minutes: minutes,
        reason: reason,
        date: UsageDay.keyOf(DateTime.now()),
        status: RequestStatus.pending,
        packageName: packageName,
        appName: appName,
        createdAt: DateTime.now(),
      ),
    );
    _changes.add(null);
  }

  @override
  Stream<List<ExtraTimeRequest>> watchDay(String childId, String date) => _watch((r) => r.date == date);

  @override
  Future<List<ExtraTimeRequest>?> fetchDay(String childId, String date) async =>
      requests.where((r) => r.date == date).toList();

  @override
  Stream<List<ExtraTimeRequest>> watchRecent(String childId) => _watch((_) => true);

  @override
  Stream<List<ExtraTimeRequest>> watchPending(String childId) => _watch((r) => r.isPending);

  @override
  Future<void> respond(String childId, String requestId, {required bool approve, String? responderName}) async {
    responses.add((requestId, approve));
    final index = requests.indexWhere((r) => r.id == requestId);
    final r = requests[index];
    requests[index] = ExtraTimeRequest(
      id: r.id,
      deviceId: r.deviceId,
      minutes: r.minutes,
      reason: r.reason,
      date: r.date,
      status: approve ? RequestStatus.approved : RequestStatus.denied,
      packageName: r.packageName,
      appName: r.appName,
      createdAt: r.createdAt,
      respondedBy: 'parent',
      respondedByName: responderName,
      respondedAt: DateTime.now(),
    );
    _changes.add(null);
  }
}

/// `children/{id}/alerts` giả.
class FakeAlertsRepository implements AlertsRepository {
  FakeAlertsRepository([List<ChildAlert> alerts = const []]) : alerts = [...alerts];

  final List<ChildAlert> alerts;
  final _changes = StreamController<void>.broadcast();

  Stream<List<ChildAlert>> _watch(bool Function(ChildAlert) test) async* {
    yield alerts.where(test).toList();
    await for (final _ in _changes.stream) {
      yield alerts.where(test).toList();
    }
  }

  @override
  Future<void> addAll(LinkedChild link, List<NewAlert> newAlerts) async {}

  @override
  Stream<List<ChildAlert>> watchAlerts(String childId) => _watch((_) => true);

  @override
  Stream<List<ChildAlert>> watchUnread(String childId) => _watch((a) => !a.isRead);

  @override
  Future<List<ChildAlert>?> fetchUnread(String childId) async => alerts.where((a) => !a.isRead).toList();

  @override
  Future<void> markRead(String childId, Iterable<String> alertIds) async {
    final ids = alertIds.toSet();
    for (var i = 0; i < alerts.length; i++) {
      final a = alerts[i];
      if (!ids.contains(a.id)) continue;
      alerts[i] = ChildAlert(
        id: a.id,
        type: a.type,
        title: a.title,
        message: a.message,
        packageName: a.packageName,
        createdAt: a.createdAt,
        isRead: true,
      );
    }
    _changes.add(null);
  }
}
