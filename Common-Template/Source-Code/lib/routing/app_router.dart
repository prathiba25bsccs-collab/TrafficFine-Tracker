import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/feedback_widgets.dart';
import '../features/auth/forgot_password_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/auth/welcome_screen.dart';
import '../features/challans/challan_details_screen.dart';
import '../features/challans/challan_history_screen.dart';
import '../features/challans/challan_results_screen.dart';
import '../features/challans/check_challans_screen.dart';
import '../features/challans/payment_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/vehicles/my_vehicles_screen.dart';
import '../features/vehicles/vehicle_form_screen.dart';
import '../services/app_state.dart';
import 'app_shell.dart';

GoRouter createRouter(AppState appState) {
  final shellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'shell');
  final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

  String? authRedirect(BuildContext context, GoRouterState state) {
    if (!appState.initialized) return null;
    final loc = state.matchedLocation;
    final onAuthScreen = loc == '/welcome' ||
        loc == '/login' ||
        loc == '/register' ||
        loc == '/forgot-password';
    if (!appState.onboarded && loc != '/welcome') return '/welcome';
    if (appState.onboarded && !appState.loggedIn && !onAuthScreen) {
      return '/login';
    }
    if (appState.loggedIn && onAuthScreen) return '/';
    return null;
  }

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    redirect: authRedirect,
    refreshListenable: appState,
    routes: [
      GoRoute(path: '/welcome', builder: (_, __) => const WelcomeScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(
        path: '/forgot-password',
        builder: (_, __) => const ForgotPasswordScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, __, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            navigatorKey: shellNavigatorKey,
            routes: [
              GoRoute(path: '/', builder: (_, __) => const DashboardScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/check-challans',
                builder: (_, __) => const CheckChallansScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/vehicles',
                builder: (_, __) => const MyVehiclesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/notifications',
                builder: (_, __) => const NotificationsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (_, __) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/challan-results',
        builder: (_, state) => ChallanResultsScreen(
          vehicleNumber: state.uri.queryParameters['vehicle'] ?? '',
        ),
      ),
      GoRoute(
        path: '/challan/:id',
        builder: (_, state) =>
            ChallanDetailsScreen(challanId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/challan/:id/pay',
        builder: (_, state) =>
            PaymentScreen(challanId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/history',
        builder: (_, __) => const ChallanHistoryScreen(),
      ),
      GoRoute(
        path: '/vehicles/add',
        builder: (_, __) => const VehicleFormScreen(),
      ),
      GoRoute(
        path: '/vehicles/edit/:id',
        builder: (_, state) =>
            VehicleFormScreen(vehicleId: state.pathParameters['id']),
      ),
      GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
      GoRoute(
        path: '/profile/edit',
        builder: (_, __) => const EditProfileScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Page not found')),
      body: EmptyState(
        icon: Icons.explore_off_outlined,
        title: 'Page not found',
        message: 'We could not open ${state.uri.path}.',
        actionLabel: 'Go Home',
        onAction: () => context.go('/'),
      ),
    ),
  );
}
