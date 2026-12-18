import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/platform/providers.dart';
import 'core/widgets/app_shell.dart';
import 'features/history/history_screen.dart';
import 'features/home/home_screen.dart';
import 'features/messages/messages_screen.dart';
import 'features/numbers/numbers_screen.dart';
import 'features/onboarding/battery_screen.dart';
import 'features/onboarding/onboarding_messages_screen.dart';
import 'features/onboarding/onboarding_permissions_screen.dart';
import 'features/onboarding/welcome_screen.dart';
import 'features/permissions/permissions_screen.dart';
import 'features/settings/how_it_works_screen.dart';
import 'features/settings/settings_screen.dart';

abstract final class Routes {
  static const home = '/';
  static const history = '/history';
  static const messages = '/messages';
  static const settings = '/settings';
  static const permissions = '/permissions';
  static const numbers = '/numbers';
  static const howItWorks = '/how-it-works';
  static const onboarding = '/onboarding';
  static const onboardingPermissions = '/onboarding/permissions';
  static const onboardingBattery = '/onboarding/battery';
  static const onboardingMessages = '/onboarding/messages';
}

final routerProvider = Provider<GoRouter>((ref) {
  final rootKey = GlobalKey<NavigatorState>();
  StatefulShellBranch branch(String path, GoRouterWidgetBuilder builder) =>
      StatefulShellBranch(
        routes: [GoRoute(path: path, builder: builder)],
      );

  final router = GoRouter(
    navigatorKey: rootKey,
    // First run only. If the settings could not be read, the app opens normally
    // and Home shows the error.
    redirect: (context, state) {
      final done = ref.read(settingsProvider).value?.onboardingCompleted;
      final inOnboarding = state.matchedLocation.startsWith(Routes.onboarding);
      if (done == false && !inOnboarding) return Routes.onboarding;
      if (done == true && inOnboarding) return Routes.home;
      return null;
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          branch(Routes.home, (_, _) => const HomeScreen()),
          branch(Routes.history, (_, _) => const HistoryScreen()),
          branch(Routes.messages, (_, _) => const MessagesScreen()),
          branch(Routes.settings, (_, _) => const SettingsScreen()),
        ],
      ),
      GoRoute(
        path: Routes.permissions,
        parentNavigatorKey: rootKey,
        builder: (_, _) => const PermissionsScreen(),
      ),
      GoRoute(
        path: Routes.numbers,
        parentNavigatorKey: rootKey,
        builder: (_, _) => const NumbersScreen(),
      ),
      GoRoute(
        path: Routes.howItWorks,
        parentNavigatorKey: rootKey,
        builder: (_, _) => const HowItWorksScreen(),
      ),
      GoRoute(
        path: Routes.onboarding,
        builder: (_, _) => const WelcomeScreen(),
        routes: [
          GoRoute(
            path: 'permissions',
            builder: (_, _) => const OnboardingPermissionsScreen(),
          ),
          GoRoute(path: 'battery', builder: (_, _) => const BatteryScreen()),
          GoRoute(
            path: 'messages',
            builder: (_, _) => const OnboardingMessagesScreen(),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
