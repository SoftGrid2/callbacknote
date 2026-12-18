import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/platform/native_api.g.dart';
import '../../core/platform/providers.dart';
import '../../core/widgets/async_states.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/step_page.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../router.dart';
import 'onboarding_steps.dart';

/// Only shown on brands whose battery saver stops background apps.
class BatteryScreen extends ConsumerStatefulWidget {
  const BatteryScreen({super.key});

  @override
  ConsumerState<BatteryScreen> createState() => _BatteryScreenState();
}

class _BatteryScreenState extends ConsumerState<BatteryScreen> {
  bool _opened = false;

  Future<void> _openSettings() async {
    final page = await ref.read(nativeApiProvider).openBatterySettings();
    if (!mounted) return;
    setState(() => _opened = true);
    if (page == BatteryPage.none) {
      showMessage(context, AppLocalizations.of(context).pageNotOpened);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = ref.watch(phoneBrandProvider).value ?? PhoneBrand.other;
    void next() => context.go(Routes.onboardingMessages);
    final steps = switch (brand) {
      PhoneBrand.xiaomi => l10n.batteryStepsXiaomi,
      PhoneBrand.vivo => l10n.batteryStepsVivo,
      PhoneBrand.oppo || PhoneBrand.realme => l10n.batteryStepsOppo,
      PhoneBrand.oneplus => l10n.batteryStepsOnePlus,
      PhoneBrand.other => '',
    };

    return StepPage(
      title: l10n.batteryTitle,
      step: (step: 3, total: onboardingStepCount(brand)),
      icon: AppIcons.battery,
      actions: _opened
          ? [
              FilledButton(
                onPressed: next,
                child: Text(l10n.permissionsContinue),
              ),
              TextButton(
                onPressed: _openSettings,
                child: Text(l10n.batteryOpen),
              ),
            ]
          : [
              FilledButton(
                onPressed: _openSettings,
                child: Text(l10n.batteryOpen),
              ),
              TextButton(onPressed: next, child: Text(l10n.notNow)),
            ],
      children: [
        BodyText(l10n.batteryBody(brandName(brand))),
        BodyText(steps),
        BodyText(l10n.batteryNamesDiffer, secondary: true),
      ],
    );
  }
}
