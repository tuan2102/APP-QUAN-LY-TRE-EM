import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/app_mode/domain/app_mode.dart';
import '../../features/app_mode/presentation/app_mode_controller.dart';
import '../../features/app_mode/presentation/mode_select_screen.dart';
import '../../features/alerts/presentation/alerts_screen.dart';
import '../../features/apps/presentation/managed_apps_screen.dart';
import '../../features/auth/presentation/auth_providers.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/child_home/presentation/child_home_screen.dart';
import '../../features/children/presentation/child_edit_screen.dart';
import '../../features/devices/presentation/child_detail_screen.dart';
import '../../features/devices/presentation/child_pair_screen.dart';
import '../../features/devices/presentation/parent_pairing_screen.dart';
import '../../features/eye_care/presentation/eye_guard_setup_screen.dart';
import '../../features/eye_care/presentation/eye_rest_screen.dart';
import '../../features/family/presentation/child_parents_screen.dart';
import '../../features/family/presentation/join_family_screen.dart';
import '../../features/family/presentation/profile_screen.dart';
import '../../features/parent_home/presentation/parent_home_screen.dart';
import '../../features/protection/presentation/protection_setup_screen.dart';
import '../../features/rules/presentation/requests_screen.dart';
import '../../features/rules/presentation/rules_editor_screen.dart';
import '../../features/usage/presentation/usage_stats_screen.dart';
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
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.joinFamily,
        builder: (context, state) => JoinFamilyScreen(initialCode: state.uri.queryParameters['code']),
      ),
      // "add" phải khai báo TRƯỚC ":childId", nếu không "add" bị hiểu là mã hồ sơ
      GoRoute(
        path: AppRoutes.childAdd,
        builder: (context, state) => const ChildEditScreen(),
      ),
      GoRoute(
        path: '/parent/children/:childId',
        builder: (context, state) =>
            ChildDetailScreen(childId: state.pathParameters['childId']!),
      ),
      GoRoute(
        path: '/parent/children/:childId/edit',
        builder: (context, state) =>
            ChildEditScreen(childId: state.pathParameters['childId']!),
      ),
      GoRoute(
        path: '/parent/children/:childId/pair',
        builder: (context, state) =>
            ParentPairingScreen(childId: state.pathParameters['childId']!),
      ),
      GoRoute(
        path: '/parent/children/:childId/stats',
        builder: (context, state) => UsageStatsScreen(childId: state.pathParameters['childId']!),
      ),
      GoRoute(
        path: '/parent/children/:childId/rules',
        builder: (context, state) => RulesEditorScreen(childId: state.pathParameters['childId']!),
      ),
      GoRoute(
        path: '/parent/children/:childId/apps',
        builder: (context, state) => ManagedAppsScreen(childId: state.pathParameters['childId']!),
      ),
      GoRoute(
        path: '/parent/children/:childId/requests',
        builder: (context, state) => RequestsScreen(childId: state.pathParameters['childId']!),
      ),
      GoRoute(
        path: '/parent/children/:childId/alerts',
        builder: (context, state) => AlertsScreen(childId: state.pathParameters['childId']!),
      ),
      GoRoute(
        path: '/parent/children/:childId/parents',
        builder: (context, state) => ChildParentsScreen(childId: state.pathParameters['childId']!),
      ),
      // Mọi màn hình của chế độ Trẻ em nằm trong ShellRoute này để dùng chung theme Trẻ em
      ShellRoute(
        builder: (context, state, child) => Theme(data: AppTheme.child(), child: child),
        routes: [
          GoRoute(
            path: AppRoutes.childHome,
            builder: (context, state) => const ChildHomeScreen(),
          ),
          GoRoute(
            path: AppRoutes.childPair,
            builder: (context, state) => const ChildPairScreen(),
          ),
          GoRoute(
            path: AppRoutes.childSetup,
            builder: (context, state) => const ProtectionSetupScreen(),
          ),
          GoRoute(
            path: AppRoutes.childEyeRest,
            builder: (context, state) => const EyeRestScreen(),
          ),
          GoRoute(
            path: AppRoutes.childEyeGuard,
            builder: (context, state) => const EyeGuardSetupScreen(),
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
