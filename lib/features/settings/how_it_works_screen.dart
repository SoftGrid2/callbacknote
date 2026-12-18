import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/surfaces.dart';
import '../../l10n/generated/app_localizations.dart';

class HowItWorksScreen extends StatelessWidget {
  const HowItWorksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final points = [
      (AppIcons.missedCall, l10n.howBusy),
      (AppIcons.pending, l10n.howOncePerDay),
      (AppIcons.sim, l10n.howSimPlan),
      (AppIcons.info, l10n.howConfirm),
      (AppIcons.paused, l10n.howForceStop),
      (AppIcons.chat, l10n.howWhatsApp),
    ];
    final padding = context.pagePadding;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsHowItWorks)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              padding,
              AppSpacing.lg,
              padding,
              AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              AppCard(
                color: context.colors.primarySoft,
                borderColor: Colors.transparent,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppIcon(
                      AppIcons.automatic,
                      size: 24,
                      color: context.colors.primary,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        l10n.howItWorksIntro,
                        style: context.text.body,
                      ),
                    ),
                  ],
                ),
              ),
              GroupLabel(l10n.howItWorksLimits),
              CardGroup(
                children: [
                  for (final (icon, point) in points)
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          IconBadge(icon),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Text(point, style: context.text.body),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
