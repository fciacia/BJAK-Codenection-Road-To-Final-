import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../screens/landing/landing_screen.dart';
import '../screens/compare/compare_screen.dart';
import '../screens/renewal/renewal_screen.dart';

import '../screens/dashboard/dashboard_screen.dart';
import '../screens/support/support_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        name: 'landing',
        path: '/',
        builder: (context, state) => const LandingScreen(),
      ),
      GoRoute(
        name: 'compare',
        path: '/compare',
        builder: (context, state) => CompareScreen(
          plate: state.uri.queryParameters['plate'] ?? '',
          ic: state.uri.queryParameters['ic'] ?? '',
        ),
      ),
      GoRoute(
        name: 'renewal',
        path: '/renewal',
        builder: (context, state) => RenewalScreen(
          planId: state.uri.queryParameters['planId'],
        ),
      ),

      GoRoute(
        name: 'dashboard',
        path: '/dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        name: 'support',
        path: '/support',
        builder: (context, state) => const SupportScreen(),
      ),
    ],
  );
});


