import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../features/onboarding/presentation/splash_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/dashboard/presentation/dashboard_screen.dart';
import '../features/income/presentation/income_list_screen.dart';
import '../features/income/presentation/add_income_screen.dart';
import '../features/expense/presentation/expense_list_screen.dart';
import '../features/expense/presentation/add_expense_screen.dart';
import '../features/analytics/presentation/analytics_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/budget/presentation/budget_screen.dart';
import '../features/budget/presentation/add_budget_screen.dart';
import '../features/recurring/presentation/recurring_screen.dart';
import '../features/recurring/presentation/add_recurring_screen.dart';
import '../features/settings/presentation/update_screen.dart';
import 'shell_screen.dart';

Page<void> _fadeTransition(GoRouterState state, Widget child) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(opacity: animation, child: child);
    },
    transitionDuration: const Duration(milliseconds: 300),
  );
}

Page<void> _slideUpTransition(GoRouterState state, Widget child) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final tween = Tween(
        begin: const Offset(0, 0.15),
        end: Offset.zero,
      ).chain(CurveTween(curve: Curves.easeOutCubic));
      return SlideTransition(
        position: animation.drive(tween),
        child: FadeTransition(opacity: animation, child: child),
      );
    },
    transitionDuration: const Duration(milliseconds: 350),
  );
}

final appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      pageBuilder: (context, state) =>
          _fadeTransition(state, const SplashScreen()),
    ),
    GoRoute(
      path: '/onboarding',
      pageBuilder: (context, state) =>
          _fadeTransition(state, const OnboardingScreen()),
    ),
    ShellRoute(
      builder: (context, state, child) => ShellScreen(child: child),
      routes: [
        GoRoute(
          path: '/dashboard',
          pageBuilder: (context, state) =>
              _fadeTransition(state, const DashboardScreen()),
        ),
        GoRoute(
          path: '/income',
          pageBuilder: (context, state) =>
              _fadeTransition(state, const IncomeListScreen()),
        ),
        GoRoute(
          path: '/expenses',
          pageBuilder: (context, state) =>
              _fadeTransition(state, const ExpenseListScreen()),
        ),
        GoRoute(
          path: '/analytics',
          pageBuilder: (context, state) =>
              _fadeTransition(state, const AnalyticsScreen()),
        ),
      ],
    ),
    GoRoute(
      path: '/income/add',
      pageBuilder: (context, state) =>
          _slideUpTransition(state, const AddIncomeScreen()),
    ),
    GoRoute(
      path: '/income/edit',
      pageBuilder: (context, state) {
        final id = state.extra as int;
        return _slideUpTransition(state, AddIncomeScreen(editId: id));
      },
    ),
    GoRoute(
      path: '/expense/add',
      pageBuilder: (context, state) =>
          _slideUpTransition(state, const AddExpenseScreen()),
    ),
    GoRoute(
      path: '/expense/edit',
      pageBuilder: (context, state) {
        final id = state.extra as int;
        return _slideUpTransition(state, AddExpenseScreen(editId: id));
      },
    ),
    GoRoute(
      path: '/budgets',
      pageBuilder: (context, state) =>
          _slideUpTransition(state, const BudgetScreen()),
    ),
    GoRoute(
      path: '/budget/add',
      pageBuilder: (context, state) =>
          _slideUpTransition(state, const AddBudgetScreen()),
    ),
    GoRoute(
      path: '/recurring',
      pageBuilder: (context, state) =>
          _slideUpTransition(state, const RecurringScreen()),
    ),
    GoRoute(
      path: '/recurring/add',
      pageBuilder: (context, state) =>
          _slideUpTransition(state, const AddRecurringScreen()),
    ),
    GoRoute(
      path: '/settings',
      pageBuilder: (context, state) =>
          _slideUpTransition(state, const SettingsScreen()),
    ),
    GoRoute(
      path: '/updates',
      pageBuilder: (context, state) =>
          _slideUpTransition(state, const UpdateScreen()),
    ),
  ],
);
