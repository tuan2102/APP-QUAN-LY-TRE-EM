import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

/// Widget gốc: theme Phụ huynh (sáng/tối theo máy) + router.
/// Các màn hình chế độ Trẻ em tự bọc theme Trẻ em (xem ShellRoute trong app_router.dart).
class QuanLyTreEmApp extends ConsumerWidget {
  const QuanLyTreEmApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Quản lý trẻ em',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.parent(Brightness.light),
      darkTheme: AppTheme.parent(Brightness.dark),
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}
