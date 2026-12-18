import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/platform/native_api.g.dart';
import '../../core/platform/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/async_states.dart';
import '../../core/widgets/surfaces.dart';
import '../../core/widgets/choice_sheet.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../router.dart';
import '../history/record_texts.dart';
import 'business_name_dialog.dart';
import 'country_sheet.dart';
import 'daily_limit_dialog.dart';
import 'setting_row.dart';
import 'setting_switch.dart';
import '../../core/widgets/app_icon.dart';

String themeModeText(AppLocalizations l10n, AppThemeMode mode) =>
    switch (mode) {
      AppThemeMode.system => l10n.themeSystem,
      AppThemeMode.light => l10n.themeLight,
      AppThemeMode.dark => l10n.themeDark,
    };

String sendingModeText(AppLocalizations l10n, SendingMode mode) =>
    switch (mode) {
      SendingMode.everyoneExceptBlocked => l10n.modeEveryone,
      SendingMode.onlyCustomers => l10n.modeCustomers,
    };

/// The SIM choice, with the SIM's name when Android gives it.
String simChoiceText(
  AppLocalizations l10n,
  SimChoice choice,
  List<SimCard> sims,
) {
  int? slot = switch (choice) {
    SimChoice.sameAsCall => null,
    SimChoice.sim1 => 0,
    SimChoice.sim2 => 1,
  };
  if (slot == null) return l10n.simSameAsCall;
  for (final sim in sims) {
    if (sim.slot == slot && sim.name.trim().isNotEmpty) {
      return l10n.simSlotNamed(slot + 1, sim.name.trim());
    }
  }
  return l10n.simSlot(slot + 1);
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppPage(
      title: AppLocalizations.of(context).navSettings,
      slivers: [
        SliverToBoxAdapter(
          child: AsyncView(
            value: ref.watch(settingsProvider),
            onRetry: () => ref.invalidate(settingsProvider),
            builder: (settings) => _SettingsList(settings: settings),
          ),
        ),
      ],
    );
  }
}

class _SettingsList extends ConsumerWidget {
  const _SettingsList({required this.settings});

  final Settings settings;

  Future<void> _save(
    BuildContext context,
    WidgetRef ref,
    SettingsPatch patch,
  ) async {
    try {
      await ref.read(settingsProvider.notifier).save(patch);
    } on Exception {
      if (context.mounted) {
        showMessage(context, AppLocalizations.of(context).saveError);
      }
    }
  }

  /// While the automation runs, SMS or WhatsApp must stay on.
  Future<void> _setChannel(
    BuildContext context,
    WidgetRef ref, {
    bool? sms,
    bool? whatsApp,
  }) async {
    final smsOn = sms ?? settings.smsEnabled;
    final whatsAppOn = whatsApp ?? settings.whatsAppEnabled;
    if (settings.automationEnabled && !smsOn && !whatsAppOn) {
      showMessage(context, AppLocalizations.of(context).settingsNeedOneChannel);
      return;
    }
    await _save(
      context,
      ref,
      SettingsPatch(smsEnabled: sms, whatsAppEnabled: whatsApp),
    );
  }

  Future<void> _editBusinessName(BuildContext context, WidgetRef ref) async {
    final name = await showDialog<String>(
      context: context,
      animationStyle: AppMotion.dialog(context),
      builder: (_) => BusinessNameDialog(initial: settings.businessName),
    );
    if (name == null || !context.mounted) return;
    await _save(context, ref, SettingsPatch(businessName: name));
  }

  Future<void> _chooseSim(
    BuildContext context,
    WidgetRef ref,
    List<SimCard>? sims,
  ) async {
    final l10n = AppLocalizations.of(context);
    String? present(int slot) {
      if (sims == null || sims.isEmpty) return null;
      return sims.any((sim) => sim.slot == slot) ? null : l10n.simNotInPhone;
    }

    final picked = await showChoiceSheet<SimChoice>(
      context,
      title: l10n.settingsSim,
      selected: settings.simChoice,
      note: (sims?.isEmpty ?? false) ? l10n.simNeedsPhone : null,
      choices: [
        for (final option in SimChoice.values)
          choice(
            option,
            simChoiceText(l10n, option, sims ?? const []),
            subtitle: switch (option) {
              SimChoice.sameAsCall => null,
              SimChoice.sim1 => present(0),
              SimChoice.sim2 => present(1),
            },
          ),
      ],
    );
    if (picked == null || !context.mounted) return;
    await _save(context, ref, SettingsPatch(simChoice: picked));
  }

  Future<void> _chooseWhatsAppApp(
    BuildContext context,
    WidgetRef ref,
    List<WhatsAppApp>? installed,
  ) async {
    final l10n = AppLocalizations.of(context);
    final app = await showChoiceSheet<WhatsAppApp>(
      context,
      title: l10n.settingsWhatsAppApp,
      selected: settings.whatsAppApp,
      choices: [
        for (final option in WhatsAppApp.values)
          choice(
            option,
            l10n.whatsAppAppName(option),
            subtitle: installed != null && !installed.contains(option)
                ? l10n.notInstalled
                : null,
          ),
      ],
    );
    if (app == null || !context.mounted) return;
    await _save(context, ref, SettingsPatch(whatsAppApp: app));
  }

  Future<void> _chooseMode(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final mode = await showChoiceSheet<SendingMode>(
      context,
      title: l10n.settingsSendingMode,
      selected: settings.sendingMode,
      choices: [
        choice(SendingMode.everyoneExceptBlocked, l10n.modeEveryone),
        choice(
          SendingMode.onlyCustomers,
          l10n.modeCustomers,
          subtitle: l10n.numbersCustomersHelp,
        ),
      ],
    );
    if (mode == null || !context.mounted) return;
    await _save(context, ref, SettingsPatch(sendingMode: mode));
  }

  Future<void> _editLimit(BuildContext context, WidgetRef ref) async {
    final limit = await showDialog<int>(
      context: context,
      animationStyle: AppMotion.dialog(context),
      builder: (_) => DailyLimitDialog(initial: settings.dailySmsLimit),
    );
    if (limit == null || !context.mounted) return;
    await _save(context, ref, SettingsPatch(dailySmsLimit: limit));
  }

  Future<void> _chooseCountry(BuildContext context, WidgetRef ref) async {
    final code = await showCountrySheet(context, settings.defaultCountry);
    if (code == null || !context.mounted) return;
    await _save(context, ref, SettingsPatch(defaultCountry: code));
  }

  Future<void> _chooseTheme(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final mode = await showChoiceSheet<AppThemeMode>(
      context,
      title: l10n.settingsTheme,
      selected: settings.themeMode,
      choices: [
        for (final option in AppThemeMode.values)
          choice(option, themeModeText(l10n, option)),
      ],
    );
    if (mode == null || !context.mounted) return;
    await _save(context, ref, SettingsPatch(themeMode: mode));
  }

  Future<void> _openPage(
    BuildContext context,
    WidgetRef ref,
    SystemPage page,
  ) async {
    final opened = await ref.read(nativeApiProvider).openSystemPage(page);
    if (!opened && context.mounted) {
      showMessage(context, AppLocalizations.of(context).pageNotOpened);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final info = ref.watch(appInfoProvider).value;
    final health = ref.watch(healthProvider).value;
    final sims = ref.watch(simCardsProvider).value;
    final countries = ref.watch(countriesProvider).value;
    final overlayAllowed =
        ref
            .watch(permissionsProvider)
            .value
            ?.any(
              (p) =>
                  p.permission == AppPermission.overlay &&
                  p.status == PermissionStatus.granted,
            ) ??
        true;
    final country = countries
        ?.where((c) => c.code == settings.defaultCountry)
        .firstOrNull;
    final whatsAppName = l10n.whatsAppAppName(settings.whatsAppApp);

    final permissionsOk =
        health != null &&
        health.missingPermissions.isEmpty &&
        !health.notificationsBlocked;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupLabel(l10n.settingsBusiness),
        CardGroup(
          children: [
            SettingRow(
              icon: AppIcons.business,
              title: l10n.settingsBusinessName,
              value: settings.businessName.isEmpty
                  ? l10n.settingsBusinessNameEmpty
                  : settings.businessName,
              onTap: () => _editBusinessName(context, ref),
            ),
          ],
        ),
        GroupLabel(l10n.settingsMessages),
        CardGroup(
          children: [
            SettingSwitch(
              icon: AppIcons.send,
              title: l10n.settingsSms,
              subtitle: l10n.settingsSmsHelp,
              value: settings.smsEnabled,
              onChanged: (on) => _setChannel(context, ref, sms: on),
            ),
            SettingRow(
              icon: AppIcons.sim,
              title: l10n.settingsSim,
              value: simChoiceText(l10n, settings.simChoice, sims ?? const []),
              onTap: () => _chooseSim(context, ref, sims),
            ),
            SettingRow(
              icon: AppIcons.limit,
              title: l10n.dailyLimitTitle,
              value: l10n.settingsDailyLimitValue(settings.dailySmsLimit),
              onTap: () => _editLimit(context, ref),
            ),
            SettingSwitch(
              icon: AppIcons.notification,
              title: l10n.settingsWhatsApp,
              subtitle: l10n.settingsWhatsAppHelp,
              value: settings.whatsAppEnabled,
              onChanged: (on) => _setChannel(context, ref, whatsApp: on),
            ),
            SettingRow(
              icon: AppIcons.chat,
              title: l10n.settingsWhatsAppApp,
              value: whatsAppName,
              onTap: () => _chooseWhatsAppApp(
                context,
                ref,
                health?.installedWhatsAppApps,
              ),
              footer: health != null && !health.whatsAppInstalled
                  ? StatusPill(
                      icon: AppIcons.info,
                      tone: Tone.warning,
                      text: l10n.settingsWhatsAppMissing(whatsAppName),
                    )
                  : null,
            ),
            SettingSwitch(
              icon: AppIcons.automatic,
              title: l10n.settingsOpenWhatsApp,
              subtitle: l10n.settingsOpenWhatsAppHelp,
              value: settings.openWhatsAppAutomatically,
              onChanged: (on) => _save(
                context,
                ref,
                SettingsPatch(openWhatsAppAutomatically: on),
              ),
              footer: settings.openWhatsAppAutomatically && !overlayAllowed
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StatusPill(
                          icon: AppIcons.warning,
                          tone: Tone.warning,
                          text: l10n.settingsOpenWhatsAppNeeds,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          l10n.permissionOverlayHint(info?.name ?? ''),
                          style: context.text.secondary,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        OutlinedButton(
                          onPressed: () =>
                              _openPage(context, ref, SystemPage.overlay),
                          child: Text(l10n.permissionTurnOn),
                        ),
                      ],
                    )
                  : null,
            ),
          ],
        ),
        GroupLabel(l10n.settingsGroupNumbers),
        CardGroup(
          children: [
            SettingRow(
              icon: AppIcons.sendingMode,
              title: l10n.settingsSendingMode,
              value: sendingModeText(l10n, settings.sendingMode),
              onTap: () => _chooseMode(context, ref),
            ),
            SettingRow(
              icon: AppIcons.customers,
              title: l10n.settingsNumbers,
              onTap: () => context.push(Routes.numbers),
            ),
            SettingRow(
              icon: AppIcons.country,
              title: l10n.settingsCountry,
              value: country == null
                  ? settings.defaultCountry
                  : l10n.settingsCountryValue(
                      country.name,
                      country.callingCode,
                    ),
              onTap: () => _chooseCountry(context, ref),
            ),
          ],
        ),
        GroupLabel(l10n.settingsPhone),
        CardGroup(
          children: [
            SettingRow(
              icon: AppIcons.unlock,
              title: l10n.settingsPermissions,
              value: health == null
                  ? null
                  : permissionsOk
                  ? l10n.permissionsAllAllowed
                  : l10n.permissionsSomeMissing,
              onTap: () => context.push(Routes.permissions),
            ),
            SettingRow(
              icon: AppIcons.battery,
              title: l10n.settingsBattery,
              value: health == null
                  ? null
                  : health.batteryUnrestricted
                  ? l10n.batteryUnrestricted
                  : l10n.batteryRestricted,
              onTap: () => ref.read(nativeApiProvider).openBatterySettings(),
            ),
          ],
        ),
        GroupLabel(l10n.settingsApp),
        CardGroup(
          children: [
            SettingRow(
              icon: AppIcons.theme,
              title: l10n.settingsTheme,
              value: themeModeText(l10n, settings.themeMode),
              onTap: () => _chooseTheme(context, ref),
            ),
            SettingRow(
              icon: AppIcons.help,
              title: l10n.settingsHowItWorks,
              onTap: () => context.push(Routes.howItWorks),
            ),
            SettingRow(
              icon: AppIcons.permissions,
              title: l10n.settingsPrivacy,
              value: l10n.settingsPrivacyNote,
            ),
            SettingRow(
              icon: AppIcons.info,
              title: l10n.settingsVersion,
              value: info?.version ?? '',
            ),
            SettingRow(
              icon: AppIcons.licences,
              title: l10n.settingsLicences,
              onTap: () => showLicensePage(
                context: context,
                useRootNavigator: true,
                applicationName: info?.name,
                applicationVersion: info?.version,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
