import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pilot/core/firebase/crashlytics_bootstrap.dart';
import 'package:pilot/core/locale/locale_controller.dart';
import 'package:pilot/core/router/app_router.dart';
import 'package:pilot/core/support/support_config.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/theme/theme_mode_controller.dart';
import 'package:pilot/l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const PrilaPilotApp(),
    ),
  );
  // After the first frame: Firebase init is native work the UI does not need to wait for.
  unawaited(bootstrapCrashlytics());
}

class PrilaPilotApp extends ConsumerWidget {
  const PrilaPilotApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    return MaterialApp.router(
      title: 'Prila Pilot',
      theme: PrilaTheme.light(),
      darkTheme: PrilaTheme.dark(),
      themeMode: themeMode,
      routerConfig: router,
      // Transparent status bar on every screen; icon colour follows the active theme.
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: PrilaTheme.overlayFor(Theme.of(context).brightness),
        child: child ?? const SizedBox.shrink(),
      ),
      locale: ref.watch(localeProvider) ?? const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      debugShowCheckedModeBanner: false,
    );
  }
}
