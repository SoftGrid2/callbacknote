import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/generated/app_localizations.dart';
import '../theme/app_theme.dart';
import 'app_icon.dart';

/// Bottom bar on phones, navigation rail from 600 dp.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  void _open(int index) =>
      shell.goBranch(index, initialLocation: index == shell.currentIndex);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = [
      (AppIcons.home, l10n.navHome),
      (AppIcons.history, l10n.navHistory),
      (AppIcons.messages, l10n.navMessages),
      (AppIcons.settings, l10n.navSettings),
    ];
    final useRail = MediaQuery.sizeOf(context).width >= AppSizes.railBreakpoint;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: Colors.transparent,
            systemNavigationBarIconBrightness: isDark
                ? Brightness.light
                : Brightness.dark,
          ),
      child: Scaffold(
        body: useRail
            ? Row(
                children: [
                  _Rail(
                    items: items,
                    selected: shell.currentIndex,
                    onSelected: _open,
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(
                    child: MediaQuery.removePadding(
                      context: context,
                      removeLeft: true,
                      child: shell,
                    ),
                  ),
                ],
              )
            : shell,
        bottomNavigationBar: useRail
            ? null
            : DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: context.colors.border)),
                ),
                child: NavigationBar(
                  selectedIndex: shell.currentIndex,
                  onDestinationSelected: _open,
                  destinations: [
                    for (final (icon, label) in items)
                      NavigationDestination(icon: AppIcon(icon), label: label),
                  ],
                ),
              ),
      ),
    );
  }
}

/// Scrolls when a phone in landscape is too short for all destinations.
class _Rail extends StatelessWidget {
  const _Rail({
    required this.items,
    required this.selected,
    required this.onSelected,
  });

  final List<(AppIcons, String)> items;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.colors.surface,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(
              child: NavigationRail(
                selectedIndex: selected,
                onDestinationSelected: onSelected,
                labelType: NavigationRailLabelType.all,
                destinations: [
                  for (final (icon, label) in items)
                    NavigationRailDestination(
                      icon: AppIcon(icon),
                      label: Text(label),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
