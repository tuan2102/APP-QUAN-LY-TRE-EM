import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/notifications/local_notifications.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/alerts/data/parent_notifier.dart';

/// Widget gốc: theme Phụ huynh (sáng/tối theo máy) + router.
/// Các màn hình chế độ Trẻ em tự bọc theme Trẻ em (xem ShellRoute trong app_router.dart).
class QuanLyTreEmApp extends ConsumerStatefulWidget {
  const QuanLyTreEmApp({super.key});

  @override
  ConsumerState<QuanLyTreEmApp> createState() => _QuanLyTreEmAppState();
}

class _QuanLyTreEmAppState extends ConsumerState<QuanLyTreEmApp> {
  StreamSubscription<String>? _taps;

  @override
  void initState() {
    super.initState();
    final notifications = ref.read(localNotificationsProvider);
    if (!notifications.isSupported) return;
    // Bấm thông báo (yêu cầu xin thêm giờ, cảnh báo...) -> mở đúng màn hình
    _taps = notifications.taps.listen(_open);
    unawaited(notifications.launchPayload().then((payload) {
      if (payload != null) _open(payload);
    }));
  }

  void _open(String payload) {
    if (!mounted || !payload.startsWith('/')) return;
    ref.read(appRouterProvider).push(payload);
  }

  @override
  void dispose() {
    _taps?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Phụ huynh đăng nhập: nghe yêu cầu / cảnh báo mới của các con và hiện thông báo
    ref.watch(parentAlertsWatcherProvider);
    return MaterialApp.router(
      title: 'Quản lý trẻ em',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.parent(Brightness.light),
      darkTheme: AppTheme.parent(Brightness.dark),
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}
