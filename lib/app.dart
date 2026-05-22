import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_routes.dart';
import 'presentation/auth/auth_providers.dart';
import 'presentation/auth/splash_screen.dart';
import 'presentation/auth/login_screen.dart';
import 'presentation/admin/dashboard/admin_dashboard_screen.dart';
import 'presentation/worker/dashboard/worker_dashboard_screen.dart';
import 'presentation/cattle/cattle_list_screen.dart';
import 'presentation/cattle/add_edit_cattle_screen.dart';
import 'presentation/cattle/cattle_detail_screen.dart';
import 'presentation/palm/palm_lots_screen.dart';
import 'presentation/finance/finance_dashboard_screen.dart';
import 'presentation/tasks/task_list_screen.dart';

/// Configuración del router con guards por rol
final _router = GoRouter(
  initialLocation: AppRoutes.splash,
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const LoginScreen(),
    ),
    // ── Admin ────────────────────────────────────
    GoRoute(
      path: AppRoutes.adminDashboard,
      builder: (context, state) => const AdminDashboardScreen(),
    ),
    GoRoute(
      path: AppRoutes.adminCattle,
      builder: (context, state) => const CattleListScreen(),
    ),
    GoRoute(
      path: AppRoutes.adminCattleNew,
      builder: (context, state) => const AddEditCattleScreen(),
    ),
    GoRoute(
      path: AppRoutes.adminCattleId,
      builder: (context, state) =>
          CattleDetailScreen(id: state.params['id']!),
    ),
    GoRoute(
      path: AppRoutes.adminPalm,
      builder: (context, state) => const PalmLotsScreen(),
    ),
    GoRoute(
      path: AppRoutes.adminFinance,
      builder: (context, state) => const FinanceDashboardScreen(),
    ),
    GoRoute(
      path: AppRoutes.adminTasks,
      builder: (context, state) => const TaskListScreen(),
    ),
    // ── Worker ───────────────────────────────────
    GoRoute(
      path: AppRoutes.workerDashboard,
      builder: (context, state) => const WorkerDashboardScreen(),
    ),
    GoRoute(
      path: AppRoutes.workerTasks,
      builder: (context, state) => const TaskListScreen(),
    ),
  ],
);

/// Widget raíz de la aplicación CampoApp
class CampoApp extends ConsumerWidget {
  const CampoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'CampoApp',
      theme: AppTheme.light,
      routerConfig: _router,
    );
  }
}
