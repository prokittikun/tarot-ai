import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/auth_controller.dart';
import '../features/auth/presentation/auth_screen.dart';
import '../features/history/presentation/history_detail_screen.dart';
import '../features/history/presentation/history_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/reading/presentation/reading_screen.dart';
import '../features/result/presentation/result_screen.dart';

/// Fade page transition used for all routes.
CustomTransitionPage<void> _fade(LocalKey key, Widget child) {
  return CustomTransitionPage(
    key: key,
    child: child,
    transitionDuration: const Duration(milliseconds: 350),
    transitionsBuilder: (_, anim, __, c) =>
        FadeTransition(opacity: anim, child: c),
  );
}

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authControllerProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      // Wait for token restore before redirecting.
      if (auth.initializing) return null;

      final loggedIn = auth.authenticated;
      final loc = state.matchedLocation;
      final onAuthPage = loc == '/login' || loc == '/register';

      if (!loggedIn && !onAuthPage) return '/login';
      if (loggedIn && onAuthPage) return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        pageBuilder: (c, s) => _fade(s.pageKey, const AuthScreen()),
      ),
      GoRoute(
        path: '/register',
        pageBuilder: (c, s) =>
            _fade(s.pageKey, const AuthScreen(isRegister: true)),
      ),
      GoRoute(
        path: '/',
        pageBuilder: (c, s) => _fade(s.pageKey, const HomeScreen()),
      ),
      GoRoute(
        path: '/reading',
        pageBuilder: (c, s) => _fade(s.pageKey, const ReadingScreen()),
      ),
      GoRoute(
        path: '/result',
        pageBuilder: (c, s) => _fade(s.pageKey, const ResultScreen()),
      ),
      GoRoute(
        path: '/history',
        pageBuilder: (c, s) => _fade(s.pageKey, const HistoryScreen()),
      ),
      GoRoute(
        path: '/history/:id',
        pageBuilder: (c, s) => _fade(
          s.pageKey,
          HistoryDetailScreen(id: s.pathParameters['id']!),
        ),
      ),
    ],
  );
});
