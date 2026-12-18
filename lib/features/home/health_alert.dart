import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/platform/native_api.g.dart';
import '../../core/platform/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/async_states.dart';
import '../../core/widgets/surfaces.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../router.dart';
import '../settings/daily_limit_dialog.dart';

enum HomeProblem { permission, noSim, limitReached, notificationsOff }

/// The most important problem, or null. Only one is shown at a time.
HomeProblem? homeProblem(AppHealth health, Settings settings) {
  if (health.missingPermissions.isNotEmpty) return HomeProblem.permission;
  if (!settings.automationEnabled) return null;
  if (settings.smsEnabled && health.noSim) return HomeProblem.noSim;
  if (settings.smsEnabled && health.smsPartsUsedToday >= health.dailySmsLimit) {
    return HomeProblem.limitReached;
  }
  if (health.notificationsBlocked) return HomeProblem.notificationsOff;
  return null;
}

class HealthAlert extends ConsumerWidget {
  const HealthAlert({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final health = ref.watch(healthProvider).value;
    final settings = ref.watch(settingsProvider).value;
    if (health == null || settings == null) return const SizedBox.shrink();
    final problem = homeProblem(health, settings);
    if (problem == null) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final api = ref.read(nativeApiProvider);
    Future<void> openPage(SystemPage page) async {
      final opened = await api.openSystemPage(page);
      if (!opened && context.mounted) showMessage(context, l10n.pageNotOpened);
    }

    final (text, action, onPressed) = switch (problem) {
      HomeProblem.permission => (
        switch (health.missingPermissions.first) {
          AppPermission.phone => l10n.alertPhoneMissing,
          AppPermission.callLog => l10n.alertCallLogMissing,
          _ => l10n.alertSmsMissing,
        },
        l10n.alertFix,
        () => context.push(Routes.permissions),
      ),
      HomeProblem.noSim => (
        l10n.alertNoSim,
        l10n.alertOpenSimSettings,
        () => openPage(SystemPage.simSettings),
      ),
      HomeProblem.limitReached => (
        l10n.alertLimitReached(health.smsPartsUsedToday, health.dailySmsLimit),
        l10n.alertChangeLimit,
        () => _changeLimit(context, ref, health.dailySmsLimit),
      ),
      HomeProblem.notificationsOff => (
        l10n.alertNotificationsOff,
        l10n.alertTurnOnNotifications,
        () => openPage(SystemPage.notifications),
      ),
    };

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: AppCard(
        color: context.colors.warningSoft,
        borderColor: context.colors.warningSoft,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppIcon(
              AppIcons.warning,
              size: 24,
              color: context.colors.warningIcon,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    liveRegion: true,
                    child: Text(text, style: context.text.body),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(
                        AppSizes.touchTarget,
                        AppSizes.touchTarget,
                      ),
                    ),
                    onPressed: onPressed,
                    child: Text(action),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _changeLimit(
    BuildContext context,
    WidgetRef ref,
    int current,
  ) async {
    final limit = await showDialog<int>(
      context: context,
      animationStyle: AppMotion.dialog(context),
      builder: (_) => DailyLimitDialog(initial: current),
    );
    if (limit == null) return;
    try {
      await ref
          .read(settingsProvider.notifier)
          .save(SettingsPatch(dailySmsLimit: limit));
      ref.invalidate(healthProvider);
    } on Exception {
      if (context.mounted) {
        showMessage(context, AppLocalizations.of(context).saveError);
      }
    }
  }
}
