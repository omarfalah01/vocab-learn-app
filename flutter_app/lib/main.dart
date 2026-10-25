import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'l10n/app_localizations.dart';
import 'providers/theme_mode_provider.dart';
import 'router.dart';
import 'theme/app_theme.dart';
import 'services/api_client.dart';
import 'services/supabase_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );
  final api = ApiClient();
  final hasStoredToken = await api.getToken() != null;
  runApp(
    ProviderScope(
      overrides: [
        apiClientProvider.overrideWithValue(api),
        initialRouteProvider.overrideWithValue(hasStoredToken ? '/' : '/login'),
      ],
      child: const VocabApp(),
    ),
  );
}

class VocabApp extends ConsumerWidget {
  const VocabApp({super.key});

  /// The last style pushed to the platform. Setting the overlay style is a
  /// platform channel call — skipping it when the mode has not changed keeps
  /// every unrelated root rebuild off the channel.
  static ThemeMode? _appliedChromeMode;

  static void _applySystemChrome(ThemeMode mode) {
    if (_appliedChromeMode == mode) return;
    _appliedChromeMode = mode;
    final isDark = mode == ThemeMode.dark;
    final colors = isDark ? AppThemeColors.dark : AppThemeColors.light;
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: colors.barBackground,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      systemNavigationBarColor: colors.barBackground,
      systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
    ));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    _applySystemChrome(themeMode);

    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'VocabLearn',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('ckb'), // Sorani Kurdish
      ],
    );
  }
}
