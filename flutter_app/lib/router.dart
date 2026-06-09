import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'providers/auth_provider.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/lesson/lesson_screen.dart';
import 'screens/lesson/exercise_lesson_screen.dart';
import 'screens/lesson/lesson_complete_screen.dart';
import 'screens/lesson/puzzle_screen.dart';
import 'screens/lesson/match_screen.dart';
import 'screens/review/review_screen.dart';
import 'screens/review/review_session_screen.dart';
import 'screens/review/puzzles/review_puzzle_type.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/admin/admin_data_screen.dart';
import 'models/progress.dart';
import 'theme/app_theme.dart';
import 'widgets/app_light_background.dart';
import 'widgets/app_page_app_bar.dart';
import 'router/page_transitions.dart';

/// Overridden in [main] after checking for a stored auth token.
final initialRouteProvider = Provider<String>((ref) => '/login');

/// Notifies [GoRouter] when auth changes without recreating the router.
class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(this._ref) {
    _ref.listen(authStateProvider, (_, __) => notifyListeners());
  }

  final Ref _ref;
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh(ref);

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: ref.read(initialRouteProvider),
    refreshListenable: refresh,
    redirect: (context, state) {
      final authState = ref.read(authStateProvider);
      if (authState.isLoading) return null;

      final isLoggedIn = authState.valueOrNull != null;
      final loc = state.matchedLocation;
      final isAuthRoute = loc == '/login' || loc == '/register';

      if (!isLoggedIn && !isAuthRoute) return '/login';
      if (isLoggedIn && isAuthRoute) return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (_, __) => const AuthScreen(mode: AuthMode.login),
      ),
      GoRoute(
        path: '/register',
        builder: (_, __) => const AuthScreen(mode: AuthMode.register),
      ),
      GoRoute(
        path: '/lesson/complete',
        pageBuilder: (context, state) => smoothLessonPage(
          key: state.pageKey,
          child: LessonCompleteScreen(extra: state.extra as LessonResult),
        ),
      ),
      GoRoute(
        path: '/lesson/:levelId',
        pageBuilder: (context, state) => smoothLessonPage(
          key: state.pageKey,
          child: ExerciseLessonScreen(levelId: int.parse(state.pathParameters['levelId']!)),
        ),
      ),
      GoRoute(
        path: '/study/:levelId',
        pageBuilder: (context, state) => smoothLessonPage(
          key: state.pageKey,
          child: LessonScreen(levelId: int.parse(state.pathParameters['levelId']!)),
        ),
      ),
      GoRoute(
        path: '/lesson/:levelId/puzzle',
        pageBuilder: (context, state) => smoothLessonPage(
          key: state.pageKey,
          child: PuzzleScreen(levelId: int.parse(state.pathParameters['levelId']!)),
        ),
      ),
      GoRoute(
        path: '/lesson/:levelId/match',
        pageBuilder: (context, state) => smoothLessonPage(
          key: state.pageKey,
          child: MatchScreen(levelId: int.parse(state.pathParameters['levelId']!)),
        ),
      ),
      GoRoute(
        path: '/admin/data',
        builder: (_, __) => const AdminDataScreen(),
      ),
      GoRoute(
        path: '/review/play/:type',
        pageBuilder: (context, state) => smoothLessonPage(
          key: state.pageKey,
          child: ReviewSessionScreen(
            puzzleType: ReviewPuzzleType.fromSlug(state.pathParameters['type']!),
          ),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => _AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            navigatorKey: shellNavigatorKey,
            routes: [
              GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/review', builder: (_, __) => const ReviewScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});

// ── App shell with bottom nav ─────────────────────────────────────────────────

class _AppShell extends ConsumerStatefulWidget {
  final StatefulNavigationShell navigationShell;

  const _AppShell({required this.navigationShell});

  @override
  ConsumerState<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<_AppShell> {
  static const _titles = ['Home', 'Practice', 'Profile'];

  @override
  Widget build(BuildContext context) {
    final index = widget.navigationShell.currentIndex;
    final user = ref.watch(authStateProvider).valueOrNull;
    final isLight = !context.isDarkMode;

    return Scaffold(
      backgroundColor: context.tabScaffoldColor,
      appBar: AppPageAppBar(
        title: _titles[index],
        streak: user?.streak,
        xp: user?.xp,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (isLight) const Positioned.fill(child: AppLightBackground()),
          Theme(
            data: Theme.of(context).copyWith(
              canvasColor: Colors.transparent,
              scaffoldBackgroundColor: Colors.transparent,
            ),
            child: widget.navigationShell,
          ),
        ],
      ),
      bottomNavigationBar: _BottomNav(
        selectedIndex: index,
        onTap: (i) => widget.navigationShell.goBranch(
          i,
          initialLocation: i == index,
        ),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const _BottomNav({
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      decoration: BoxDecoration(
        color: colors.barBackground,
        border: Border(top: BorderSide(color: colors.barBorder, width: 1)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(iconAsset: 'assets/images/home.png', label: 'Home', active: selectedIndex == 0, onTap: () => onTap(0)),
              _NavItem(iconAsset: 'assets/images/practice.png', label: 'Practice', active: selectedIndex == 1, onTap: () => onTap(1)),
              _NavItem(iconAsset: 'assets/images/user.png', label: 'Profile', active: selectedIndex == 2, onTap: () => onTap(2)),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String iconAsset;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _NavItem({
    required this.iconAsset,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final color = active ? AppColors.primary : colors.textHint;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
              decoration: BoxDecoration(
                color: active ? colors.primaryLight.withValues(alpha: 0.85) : Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: ColorFiltered(
                colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                child: Image.asset(
                  iconAsset,
                  width: 22,
                  height: 22,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: color,
                fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
