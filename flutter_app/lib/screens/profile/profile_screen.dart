import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/auth_provider.dart';
import '../../providers/theme_mode_provider.dart';
import '../../theme/app_theme.dart';
import '../../theme/responsive.dart';
import '../../widgets/auth_form_card.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(authStateProvider);
    final outerPadding = EdgeInsets.symmetric(
      horizontal: context.hPadding,
      vertical: context.isMobile ? 20 : 28,
    );

    return ColoredBox(
      color: context.tabScaffoldColor,
      child: SafeArea(
        child: userAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
          error: (e, _) => Center(child: Text('$e')),
          data: (user) {
            if (user == null) {
              return const Center(child: Text('Not logged in'));
            }

            return SingleChildScrollView(
              padding: outerPadding,
              child: Align(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: context.contentWidth),
                  child: AppSurfaceCard(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AuthHeader(
                          title: user.name,
                          subtitle: user.email,
                          avatarText: _initial(user.name),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        const _SettingsGroup(
                          title: 'Appearance',
                          children: [
                            _DarkModeTile(),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _SettingsGroup(
                          title: 'Learning',
                          children: [
                            _SettingTile(
                              icon: Icons.flag_rounded,
                              iconTint: const Color(0xFF4A90E2),
                              title: 'Daily goal',
                              subtitle: 'Set how much you want to practice',
                              onTap: () {},
                            ),
                            _SettingTile(
                              icon: Icons.notifications_active_rounded,
                              iconTint: const Color(0xFFE67E22),
                              title: 'Reminders',
                              subtitle: 'Get nudges to keep your streak',
                              onTap: () {},
                            ),
                            _SettingTile(
                              icon: Icons.translate_rounded,
                              iconTint: AppColors.primary,
                              title: 'App language',
                              subtitle: 'English & Sorani Kurdish',
                              onTap: () {},
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _SettingsGroup(
                          title: 'Developer',
                          children: [
                            _SettingTile(
                              icon: Icons.edit_note_rounded,
                              iconTint: const Color(0xFF9B59B6),
                              title: 'Add lesson data',
                              subtitle: 'Create sections, levels & exercises',
                              onTap: () => context.push('/admin/data'),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        const _LogoutButton(),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  String _initial(String name) =>
      name.isNotEmpty ? name[0].toUpperCase() : '?';
}

class _SettingsGroup extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsGroup({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            title.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.textSecondary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: colors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: context.isDarkMode ? 0.2 : 0.04),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    indent: 68,
                    endIndent: 16,
                    color: colors.divider,
                  ),
                children[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final Color iconTint;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  const _SettingTile({
    required this.icon,
    required this.iconTint,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconTint.withValues(alpha: context.isDarkMode ? 0.18 : 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(icon, size: 20, color: iconTint),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colors.textSecondary,
                              height: 1.3,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null)
                trailing!
              else if (onTap != null)
                Icon(Icons.chevron_right_rounded, size: 22, color: colors.textHint),
            ],
          ),
        ),
      ),
    );
  }
}

class _DarkModeTile extends ConsumerWidget {
  const _DarkModeTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;

    return _SettingTile(
      icon: isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
      iconTint: const Color(0xFF5C6BC0),
      title: 'Dark mode',
      subtitle: isDark ? 'On — easier on the eyes' : 'Off — light theme',
      trailing: Switch.adaptive(
        value: isDark,
        activeTrackColor: AppColors.primary.withValues(alpha: 0.45),
        activeThumbColor: AppColors.primary,
        onChanged: (value) {
          ref.read(themeModeProvider.notifier).setThemeMode(
                value ? ThemeMode.dark : ThemeMode.light,
              );
        },
      ),
    );
  }
}

class _LogoutButton extends ConsumerWidget {
  const _LogoutButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () async {
          await ref.read(authStateProvider.notifier).logout();
          if (context.mounted) context.go('/login');
        },
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.red.shade50.withValues(alpha: context.isDarkMode ? 0.08 : 1),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: Colors.red.shade200.withValues(alpha: context.isDarkMode ? 0.35 : 1),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.logout_rounded, size: 20, color: Colors.red.shade600),
                const SizedBox(width: 8),
                Text(
                  'Log out',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Colors.red.shade600,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
