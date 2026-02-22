import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_state.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/pages/signup_page.dart';
import 'features/matches/presentation/pages/matches_page.dart';
import 'features/tutor/presentation/pages/tutor_profile_page.dart';

class AppRouter {
  AppRouter._();

  static final _rootNavigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/login',
    redirect: (BuildContext context, GoRouterState state) {
      final authState = context.read<AuthBloc>().state;
      final isAuthenticated = authState is Authenticated;
      final currentPath = state.matchedLocation;
      final isAuthRoute = currentPath == '/login' || currentPath == '/signup';

      if (!isAuthenticated && !isAuthRoute) return '/login';
      if (isAuthenticated && isAuthRoute) return '/matches';
      return null;
    },
    refreshListenable: _AuthChangeNotifier(),
    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (_, __) => const LoginPage(),
      ),
      GoRoute(
        path: '/signup',
        name: 'signup',
        builder: (_, __) => const SignupPage(),
      ),
      GoRoute(
        path: '/matches',
        name: 'matches',
        builder: (_, __) => const MatchesPage(),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (_, __) => const TutorProfilePage(),
      ),
    ],
  );
}

/// Drives GoRouter re-evaluation when the BLoC emits a new [AuthState].
/// Wrap with a [BlocListener] or directly use [ChangeNotifier] pattern.
class _AuthChangeNotifier extends ChangeNotifier {
  _AuthChangeNotifier();
}
