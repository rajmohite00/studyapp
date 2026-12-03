import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'providers/auth_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/otp_screen.dart';
import 'screens/profile_setup_screen.dart';
import 'screens/home_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/exam_planner_screen.dart';
import 'screens/exam_planner_setup_screen.dart';
import 'screens/subject_info_screen.dart';
import 'screens/change_password_screen.dart';
import 'screens/test_setup_screen.dart';
import 'screens/test_active_screen.dart';
import 'screens/test_results_screen.dart';
import 'screens/test_report_screen.dart';
import 'screens/test_history_screen.dart';
import 'screens/test_analytics_screen.dart';

CustomTransitionPage<T> _fade<T>({
  required BuildContext context,
  required GoRouterState state,
  required Widget child,
}) =>
    CustomTransitionPage<T>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 240),
      reverseTransitionDuration: const Duration(milliseconds: 180),
      transitionsBuilder: (_, animation, secondaryAnimation, child) {
        final curve = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        final fade = CurvedAnimation(parent: animation, curve: Curves.easeOut);
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.03),
            end: Offset.zero,
          ).animate(curve),
          child: FadeTransition(
            opacity: fade,
            child: child,
          ),
        );
      },
    );

class _AuthRouterNotifier extends ChangeNotifier {
  _AuthRouterNotifier(Ref ref) {
    ref.listen<AuthState>(authStateProvider, (prev, next) {
      if (prev?.isAuthenticated != next.isAuthenticated ||
          prev?.initialized != next.initialized) {
        notifyListeners();
      }
    });
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _AuthRouterNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final auth = ref.read(authStateProvider);
      final isAuth = auth.isAuthenticated;
      final isAuthRoute = ['/login', '/signup', '/welcome', '/otp']
          .any((r) => state.matchedLocation.startsWith(r));
      if (state.matchedLocation == '/splash') return null;
      if (!isAuth && !isAuthRoute) return '/welcome';
      if (isAuth && isAuthRoute) return '/home';
      return null;
    },
    routes: [
      // ── Auth ──────────────────────────────────────────
      GoRoute(path: '/splash',
          pageBuilder: (c, s) => _fade(context: c, state: s, child: const SplashScreen())),
      GoRoute(path: '/welcome',
          pageBuilder: (c, s) => _fade(context: c, state: s, child: const WelcomeScreen())),
      GoRoute(path: '/login',
          pageBuilder: (c, s) => _fade(context: c, state: s, child: const LoginScreen())),
      GoRoute(path: '/signup',
          pageBuilder: (c, s) => _fade(context: c, state: s, child: const SignupScreen())),
      GoRoute(path: '/otp',
          pageBuilder: (c, s) => _fade(context: c, state: s,
              child: OtpScreen(email: (s.extra as String?) ?? ''))),
      GoRoute(path: '/profile-setup',
          pageBuilder: (c, s) => _fade(context: c, state: s, child: const ProfileSetupScreen())),

      // ── Main shell ────────────────────────────────────
      GoRoute(path: '/home',
          pageBuilder: (c, s) => _fade(context: c, state: s, child: const HomeScreen())),
      // /home/tests — opens HomeScreen with Tests tab pre-selected
      GoRoute(path: '/home/tests',
          pageBuilder: (c, s) => _fade(context: c, state: s, child: const HomeScreen(initialTab: 3))),

      // ── AI ────────────────────────────────────────────
      // /ai/chat opens HomeScreen with AI tab (index 2) selected — no duplicate screen
      GoRoute(path: '/ai/chat',
          pageBuilder: (c, s) => _fade(
              context: c, state: s,
              child: const HomeScreen(initialTab: 2))),
      GoRoute(path: '/ai/quiz',
          pageBuilder: (c, s) => _fade(context: c, state: s,
              child: QuizScreen(quizData: (s.extra as Map<String, dynamic>?) ?? const {}))),

      // ── Exam Planner ──────────────────────────────────
      GoRoute(path: '/exam-planner',
          pageBuilder: (c, s) => _fade(context: c, state: s, child: const ExamPlannerScreen())),
      GoRoute(path: '/exam-planner/setup',
          pageBuilder: (c, s) => _fade(context: c, state: s, child: const ExamPlannerSetupScreen())),
      GoRoute(path: '/exam-planner/subject-info',
          pageBuilder: (c, s) => _fade(context: c, state: s,
              child: SubjectInfoScreen(subject: (s.extra as String?) ?? 'General'))),

      // ── Profile ───────────────────────────────────────
      GoRoute(path: '/profile',
          pageBuilder: (c, s) => _fade(context: c, state: s, child: const ProfileScreen())),
      GoRoute(path: '/change-password',
          pageBuilder: (c, s) => _fade(context: c, state: s, child: const ChangePasswordScreen())),
      GoRoute(path: '/settings',
          pageBuilder: (c, s) => _fade(context: c, state: s, child: const SettingsScreen())),

      // ── Tests module ──────────────────────────────────
      // NOTE: /tests is NOT a standalone route — Tests tab lives inside HomeScreen shell.
      // Use /home/tests to land on the Tests tab with bottom nav visible.
      GoRoute(path: '/tests/setup',
          pageBuilder: (c, s) => _fade(context: c, state: s, child: const TestSetupScreen())),
      GoRoute(path: '/tests/active/:id',
          pageBuilder: (c, s) => _fade(context: c, state: s,
              child: TestActiveScreen(testId: s.pathParameters['id']!))),
      GoRoute(path: '/tests/results/:id',
          pageBuilder: (c, s) => _fade(context: c, state: s,
              child: TestResultsScreen(testId: s.pathParameters['id']!))),
      GoRoute(path: '/tests/report/:id',
          pageBuilder: (c, s) => _fade(context: c, state: s,
              child: TestReportScreen(testId: s.pathParameters['id']!))),
      GoRoute(path: '/tests/history',
          pageBuilder: (c, s) => _fade(context: c, state: s, child: const TestHistoryScreen())),
      GoRoute(path: '/tests/analytics',
          pageBuilder: (c, s) => _fade(context: c, state: s, child: const TestAnalyticsScreen())),
    ],
    errorBuilder: (c, s) => Scaffold(
      body: Center(child: Text('Page not found: ${s.error}')),
    ),
  );
});
