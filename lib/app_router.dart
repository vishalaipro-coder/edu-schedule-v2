import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'features/auth/screens/welcome_screen.dart';
import 'features/auth/screens/create_institution_screen.dart';
import 'features/auth/screens/join_institution_screen.dart';
import 'features/dashboard/screens/dashboard_screen.dart';
import 'features/timetable/screens/timetable_screen.dart';
import 'features/substitution/screens/substitution_screen.dart';
import 'features/faculty/screens/faculty_screen.dart';
import 'features/settings/screens/settings_screen.dart';
import 'features/leaves/screens/leave_screen.dart';
import 'features/class_detail/screens/class_detail_screen.dart';
import 'features/audit/screens/audit_log_screen.dart';
import 'features/reports/screens/report_dashboard_screen.dart';
import 'features/faculty/screens/faculty_bulk_import_screen.dart';
import 'features/timetable/screens/vision_screen.dart';
import 'features/timetable/screens/vision_review_screen.dart';
import 'shared/widgets/app_shell.dart';

// ─── Route Names ───
class AppRoutes {
  static const welcome = '/';
  static const createInstitution = '/create-institution';
  static const joinInstitution = '/join-institution';
  static const dashboard = '/dashboard';
  static const timetable = '/timetable';
  static const substitution = '/substitution';
  static const faculty = '/faculty';
  static const reports = '/reports';
  static const settings = '/settings';
  static const leaves = '/leaves';
  static const classDetail = '/class-detail';
  static const auditLog = '/audit-log';
  static const facultyBulkImport = '/faculty/bulk-import';
  static const vision = '/vision';
  static const visionReview = '/vision-review';
}

// ─── Shell Navigation Key ───
final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

// ─── Router Provider ───
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.welcome,
    routes: [
      // Auth flow (no bottom nav)
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.createInstitution,
        builder: (context, state) => const CreateInstitutionScreen(),
      ),
      GoRoute(
        path: AppRoutes.joinInstitution,
        builder: (context, state) {
          final extraCode = state.extra as String?;
          return JoinInstitutionScreen(initialCode: extraCode);
        },
      ),

      // Main app shell with bottom navigation
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: DashboardScreen()),
          ),
          GoRoute(
            path: AppRoutes.timetable,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: TimetableScreen()),
          ),
          GoRoute(
            path: AppRoutes.substitution,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SubstitutionScreen()),
          ),
          GoRoute(
            path: AppRoutes.faculty,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: FacultyScreen()),
          ),
          GoRoute(
            path: AppRoutes.reports,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: ReportDashboardScreen()),
          ),
          GoRoute(
            path: AppRoutes.vision,
            pageBuilder: (context, state) =>
                NoTransitionPage(child: const TimetableVisionScreen()),
          ),
          GoRoute(
            path: AppRoutes.visionReview,
            pageBuilder: (context, state) => NoTransitionPage(
              child: TimetableReviewScreen(data: state.extra as Map<String, dynamic>),
            ),
          ),
          GoRoute(
            path: AppRoutes.settings,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SettingsScreen()),
          ),
        ],
      ),

      // Sub-screens (full-page, not in shell)
      GoRoute(
        path: AppRoutes.leaves,
        builder: (context, state) => const LeaveScreen(),
      ),
       GoRoute(
        path: AppRoutes.facultyBulkImport,
        builder: (context, state) => const FacultyBulkImportScreen(),
      ),
      GoRoute(
        path: AppRoutes.classDetail,
        builder: (context, state) => const ClassDetailScreen(),
      ),
      GoRoute(
        path: AppRoutes.auditLog,
        builder: (context, state) => const AuditLogScreen(),
      ),
    ],
  );
});
