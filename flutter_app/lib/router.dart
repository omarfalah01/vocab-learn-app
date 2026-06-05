import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'providers/auth_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/lesson/lesson_screen.dart';
import 'screens/lesson/lesson_complete_screen.dart';
import 'screens/lesson/puzzle_screen.dart';
import 'screens/lesson/match_screen.dart';
import 'screens/review/review_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'models/progress.dart';
import 'theme/app_theme.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull != null;
      final isAuthRoute = state.matchedLocation.startsWith('/login') ||
          state.matchedLocation.startsWith('/register');
      if (!isLoggedIn && !isAuthRoute) return '/login';
      if (isLoggedIn && isAuthRoute) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      ShellRoute(
        builder: (context, state, child) => _AppShell(child: child, state: state),
        routes: [
          GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
          GoRoute(
            path: '/lesson/:levelId',
            builder: (_, s) => LessonScreen(levelId: int.parse(s.pathParameters['levelId']!)),
          ),
          GoRoute(
            path: '/lesson/:levelId/puzzle',
            builder: (_, s) => PuzzleScreen(levelId: int.parse(s.pathParameters['levelId']!)),
          ),
          GoRoute(
            path: '/lesson/:levelId/match',
            builder: (_, s) => MatchScreen(levelId: int.parse(s.pathParameters['levelId']!)),
          ),
          GoRoute(
            path: '/lesson/complete',
            builder: (_, s) => LessonCompleteScreen(extra: s.extra as LessonResult),
          ),
          GoRoute(path: '/review', builder: (_, __) => const ReviewScreen()),
          GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
        ],
      ),
    ],
  );
});

// ── App shell with bottom nav ─────────────────────────────────────────────────

class _AppShell extends StatelessWidget {
  final Widget child;
  final GoRouterState state;
  const _AppShell({required this.child, required this.state});

  @override
  Widget build(BuildContext context) {
    final loc = state.matchedLocation;
    // Hide nav bar during lesson/puzzle flows
    final hideNav = loc.contains('/lesson');
    final selectedIndex = _index(loc);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: child,
      bottomNavigationBar: hideNav ? null : _BottomNav(selectedIndex: selectedIndex),
    );
  }

  int _index(String loc) {
    if (loc.startsWith('/review')) return 1;
    if (loc.startsWith('/profile')) return 2;
    return 0;
  }
}

class _BottomNav extends StatelessWidget {
  final int selectedIndex;
  const _BottomNav({required this.selectedIndex});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(icon: Icons.home_outlined, activeIcon: Icons.home, label: 'Home', active: selectedIndex == 0, onTap: () => context.go('/')),
              _NavItem(icon: Icons.replay_outlined, activeIcon: Icons.replay, label: 'Review', active: selectedIndex == 1, onTap: () => context.go('/review')),
              _NavItem(icon: Icons.person_outline, activeIcon: Icons.person, label: 'Profile', active: selectedIndex == 2, onTap: () => context.go('/profile')),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _NavItem({required this.icon, required this.activeIcon, required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.primary : AppColors.textHint;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(active ? activeIcon : icon, color: color, size: 24),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: active ? FontWeight.w600 : FontWeight.w400)),
          ],
        ),
      ),
    );
  }
}
