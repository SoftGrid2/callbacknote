import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/surfaces.dart';
import '../../l10n/generated/app_localizations.dart';

/// Steps for "Allow restricted settings". A separate object, so it is a card.
class RestrictedSteps extends StatelessWidget {
  const RestrictedSteps({super.key, required this.onOpenAppInfo});

  final VoidCallback onOpenAppInfo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppCard(
      color: context.colors.warningSoft,
      borderColor: context.colors.warningSoft,
      child: Padding(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.sm,
          children: [
            Row(
              children: [
                AppIcon(
                  AppIcons.warning,
                  size: 24,
                  color: context.colors.warningIcon,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      l10n.restrictedTitle,
                      style: context.text.sectionHeading,
                    ),
                  ),
                ),
              ],
            ),
            Text(l10n.restrictedWhy, style: context.text.body),
            Text(l10n.restrictedStep1, style: context.text.body),
            Text(l10n.restrictedStep2, style: context.text.body),
            Text(l10n.restrictedStep3, style: context.text.body),
            Text(l10n.restrictedNote, style: context.text.secondary),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton(
                onPressed: onOpenAppInfo,
                child: Text(l10n.restrictedOpenAppInfo),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
