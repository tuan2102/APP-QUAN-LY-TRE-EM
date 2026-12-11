import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/app_mode/domain/app_mode.dart';
import '../../features/app_mode/presentation/app_mode_controller.dart';
import '../../features/app_mode/presentation/mode_select_screen.dart';
import '../../features/auth/presentation/auth_providers.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/child_home/presentation/child_home_screen.dart';
import '../../features/parent_home/presentation/parent_home_screen.dart';
import '../theme/app_theme.dart';
import 'app_routes.dart';

part 'app_router.g.dart';

/// Sơ đồ điều hướng:
///
///   /mode ──Phụ huynh──> /parent/login <-> /parent/register, /parent/forgot-password
///     │                      └─(đã đăng nhập)─> /parent
///     └────Trẻ em─────> /child (bọc theme Trẻ em tươi sáng)
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final refreshNotifier = ValueNotifier<int>(0);
  ref.listen<AppMode?>(appModeControllerProvider, (_, _) => refreshNotifier.value++);
  ref.listen<bool>(isParentSignedInProvider, (_, _) => refreshNotifier.value++);

  final router = GoRouter(
    initialLocation: AppRoutes.modeSelect,
    refreshListenable: refreshNotifier,
    redirect: (context, state) => appRedirect(
      mode: ref.read(appModeControllerProvider),
      isParentSignedIn: ref.read(isParentSignedInProvider),
      location: state.matchedLocation,
    ),
    routes: [
      GoRoute(
        path: AppRoutes.modeSelect,
        builder: (context, state) => const ModeSelectScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => ForgotPasswordScreen(
          initialEmail: state.uri.queryParameters['email'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.parentHome,
        builder: (context, state) => const ParentHomeScreen(),
      ),
      // Mọi màn hình của chế độ Trẻ em nằm trong ShellRoute này để dùng chung theme Trẻ em
      ShellRoute(
        builder: (context, state, child) => Theme(data: AppTheme.child(), child: child),
        routes: [
          GoRoute(
            path: AppRoutes.childHome,
            builder: (context, state) => const ChildHomeScreen(),
          ),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refreshNotifier.dispose();
  });
  return router;
}
