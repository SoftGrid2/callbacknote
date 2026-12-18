import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/platform/native_api.g.dart';
import 'core/platform/providers.dart';
import 'core/theme/app_theme.dart';
import 'features/history/history_providers.dart';
import 'l10n/generated/app_localizations.dart';
import 'router.dart';

class CallBackNoteApp extends ConsumerStatefulWidget {
  const CallBackNoteApp({super.key});

  @override
  ConsumerState<CallBackNoteApp> createState() => _CallBackNoteAppState();
}

class _CallBackNoteAppState extends ConsumerState<CallBackNoteApp>
    with WidgetsBindingObserver {
  late final AppLifecycleListener _lifecycle;

  /// Android's "Remove animations". Read here because MaterialApp adds the
  /// MediaQuery that the screens use.
  bool get _animationsOff => WidgetsBinding
      .instance
      .platformDispatcher
      .accessibilityFeatures
      .disableAnimations;

  @override
  void didChangeAccessibilityFeatures() => setState(() {});

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // The day may have changed while the app was in the background.
    _lifecycle = AppLifecycleListener(
      onResume: () {
        ref.invalidate(todayStatsProvider);
        ref.invalidate(latestRecordsProvider);
        ref.invalidate(historyProvider);
        // Permissions and SIM cards may have changed in Android settings.
        ref.invalidate(healthProvider);
        ref.invalidate(permissionsProvider);
        ref.invalidate(simCardsProvider);
      },
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(
      settingsProvider.select((settings) => settings.value?.themeMode),
    );
    return MaterialApp.router(
      onGenerateTitle: (_) => ref.read(appInfoProvider).value?.name ?? '',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: switch (themeMode) {
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
        AppThemeMode.system || null => ThemeMode.system,
      },
      themeAnimationDuration: _animationsOff
          ? Duration.zero
          : AppTheme.stateChange,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
