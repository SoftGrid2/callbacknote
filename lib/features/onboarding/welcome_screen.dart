import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/platform/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/step_page.dart';
import '../../core/widgets/surfaces.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../router.dart';
import 'onboarding_steps.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final brand = ref.watch(phoneBrandProvider).value;
    final colors = context.colors;
    return StepPage(
      title: ref.watch(appInfoProvider).value?.name ?? '',
      step: (step: 1, total: onboardingStepCount(brand)),
      // The app's mark, as on the launcher icon.
      header: Container(
        width: 72,
        height: 72,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colors.primary,
          shape: BoxShape.circle,
        ),
        child: AppIcon(AppIcons.phoneCall, size: 34, color: colors.onPrimary),
      ),
      actions: [
        FilledButton(
          onPressed: () => context.go(Routes.onboardingPermissions),
          child: Text(l10n.welcomeStart),
        ),
      ],
      children: [
        CardGroup(
          children: [
            _Point(AppIcons.send, l10n.welcomeBody1),
            _Point(AppIcons.chat, l10n.welcomeBody2),
            _Point(AppIcons.permissions, l10n.welcomeBody3, tone: Tone.success),
          ],
        ),
      ],
    );
  }
}

class _Point extends StatelessWidget {
  const _Point(this.icon, this.text, {this.tone = Tone.primary});

  final AppIcons icon;
  final String text;
  final Tone tone;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBadge(icon, tone: tone),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(text, style: context.text.body)),
        ],
      ),
    );
  }
}
