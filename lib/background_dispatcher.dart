import 'dart:async';
import 'dart:ui' show DartPluginRegistrant;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workmanager/workmanager.dart';

import 'core/firebase/firebase_providers.dart';
import 'core/firebase/firestore_schema.dart';
import 'core/storage/preferences_provider.dart';
import 'features/alerts/data/alerts_repository.dart';
import 'features/alerts/data/parent_notifier.dart';
import 'features/app_mode/data/app_mode_repository.dart';
import 'features/app_mode/domain/app_mode.dart';
import 'features/devices/data/device_link_repository.dart';
import 'features/guard/data/child_guard_service.dart';
import 'features/protection/data/background_scheduler.dart';
import 'features/protection/data/child_protection_service.dart';
import 'features/rules/data/extra_time_repository.dart';
import 'features/usage/data/usage_repository.dart';
import 'features/usage/domain/app_usage.dart';

/// Tên tác vụ nền đăng ký với workmanager.
abstract final class BackgroundTasks {
  static const usageSyncUniqueName = 'quanlytreem.usage-sync';
  static const usageSync = 'usageSync';

  /// Máy phụ huynh: kiểm tra yêu cầu xin thêm giờ / cảnh báo mới khi app đã đóng.
  static const parentCheckUniqueName = 'quanlytreem.parent-check';
  static const parentCheck = 'parentCheck';
}

/// Điểm vào của tác vụ nền (workmanager gọi trong một isolate riêng, kể cả khi app đã đóng).
/// Phải là hàm top-level có `@pragma('vm:entry-point')` để không bị loại khi build release.
@pragma('vm:entry-point')
void backgroundDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    switch (task) {
      case BackgroundTasks.usageSync:
        return runUsageSync();
      case BackgroundTasks.parentCheck:
        return runParentCheck();
      default:
        return true;
    }
  });
}

Future<ProviderContainer> _openContainer() async {
  DartPluginRegistrant.ensureInitialized();
  final (preferences, firebaseReady) = await (openPreferences(), initFirebaseSafely()).wait;
  return ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(preferences),
      firebaseReadyProvider.overrideWithValue(firebaseReady),
    ],
  );
}

/// Máy trẻ: thu thập thời gian sử dụng -> drift -> Firestore; cập nhật luật khóa app cho Kotlin;
/// gửi sự kiện "cố mở app bị chặn" / app mới cài cho bố mẹ.
/// Trả về `false` để WorkManager thử lại sau (theo backoff) khi có lỗi bất ngờ.
Future<bool> runUsageSync() async {
  final container = await _openContainer();
  try {
    final firebaseReady = container.read(firebaseReadyProvider);
    final mode = container.read(appModeRepositoryProvider).read();
    final link = container.read(deviceLinkRepositoryProvider).currentLink;
    if (mode != AppMode.child || link == null) {
      // Máy không còn ở chế độ Trẻ em / chưa liên kết -> tắt hẳn chạy nền
      await container.read(childProtectionServiceProvider).deactivate();
      return true;
    }

    final usage = container.read(usageRepositoryProvider);
    final guard = container.read(childGuardServiceProvider);
    await usage.collectRecent();

    if (!firebaseReady || !await _hasSignedInUser()) {
      // Mất mạng / chưa đăng nhập: vẫn đưa luật đã lưu (drift) cho Kotlin, ví dụ sang ngày mới
      await _step('đưa luật đã lưu', () => guard.pushCached(link));
      return true; // Dữ liệu đã nằm trong drift, lần sau đồng bộ
    }

    final linkRepository = container.read(deviceLinkRepositoryProvider);
    if (await linkRepository.checkLinkActive(link) == false) {
      await container.read(childProtectionServiceProvider).handleUnlinked();
      return true;
    }

    final synced = await usage.syncPending(link);
    await linkRepository.reportOnline(link);
    await _step('tải luật', () => guard.refreshFromServer(link));
    await _step('gửi sự kiện khóa app', () => guard.uploadEvents(link));
    final prefs = container.read(sharedPreferencesProvider);
    if (prefs.getString(PrefKeys.appsSyncedChildId) != link.childId) {
      await _step('gửi danh sách app', () => guard.syncApps(link));
    }
    debugPrint('Tác vụ nền: đã thu thập, đồng bộ $synced ngày lên Firestore');
    return true;
  } catch (e, stack) {
    debugPrint('Tác vụ nền đồng bộ thời gian sử dụng lỗi: $e\n$stack');
    return false;
  } finally {
    container.dispose();
  }
}

/// Máy phụ huynh (app đã đóng): có yêu cầu xin thêm giờ / cảnh báo mới -> thông báo cục bộ.
Future<bool> runParentCheck() async {
  final container = await _openContainer();
  try {
    if (!container.read(firebaseReadyProvider)) return true;
    if (container.read(appModeRepositoryProvider).read() != AppMode.parent) {
      await container.read(backgroundSchedulerProvider).disableParentCheck();
      return true;
    }
    if (!await _hasSignedInUser()) return true;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.isAnonymous) return true;

    final children = await FirebaseFirestore.instance
        .collection(FirestoreSchema.children)
        .where(ChildFields.parentIds, arrayContains: user.uid)
        .get(const GetOptions(source: Source.server))
        .timeout(const Duration(seconds: 20));
    final today = UsageDay.keyOf(DateTime.now());
    final notifier = container.read(parentNotificationsProvider);
    var shown = 0;
    for (final doc in children.docs) {
      final name = (doc.data()[ChildFields.name] as String?) ?? 'Con';
      final (requests, unread) = await (
        container.read(extraTimeRepositoryProvider).fetchDay(doc.id, today),
        container.read(alertsRepositoryProvider).fetchUnread(doc.id),
      ).wait;
      shown += await notifier.notify(
        childId: doc.id,
        childName: name,
        pending: [...?requests?.where((r) => r.isPending)],
        unread: unread ?? const [],
      );
    }
    debugPrint('Tác vụ nền phụ huynh: ${children.docs.length} hồ sơ, $shown thông báo mới');
    return true;
  } catch (e) {
    debugPrint('Tác vụ nền phụ huynh lỗi: $e');
    return true; // Không cần thử lại gấp, 15 phút sau chạy tiếp
  } finally {
    container.dispose();
  }
}

/// Mỗi bước chạy độc lập: một bước lỗi (mất mạng giữa chừng) không chặn các bước sau.
Future<void> _step(String name, Future<Object?> Function() body) async {
  try {
    await body();
  } catch (e) {
    debugPrint('Tác vụ nền: chưa $name được: $e');
  }
}

/// Trong isolate mới, FirebaseAuth cần một nhịp để khôi phục phiên đăng nhập.
Future<bool> _hasSignedInUser() async {
  final auth = FirebaseAuth.instance;
  if (auth.currentUser != null) return true;
  try {
    final user = await auth.authStateChanges().first.timeout(const Duration(seconds: 5));
    return user != null;
  } on TimeoutException {
    return false;
  }
}
