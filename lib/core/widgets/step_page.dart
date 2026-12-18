import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../theme/app_theme.dart';
import 'app_icon.dart';
import 'surfaces.dart';

/// A full screen with a title, scrolling content and its actions kept at the
/// bottom, above the keyboard and the gesture bar.
class StepPage extends StatelessWidget {
  const StepPage({
    super.key,
    required this.title,
    required this.children,
    required this.actions,
    this.step,
    this.icon,
    this.header,
    this.showBack = false,
  });

  final String title;

  /// Where this page is in a series of steps, shown as a bar.
  final ({int step, int total})? step;

  /// A large icon above the title.
  final AppIcons? icon;

  /// Shown above the title in place of [icon].
  final Widget? header;
  final List<Widget> children;

  /// The primary action first.
  final List<Widget> actions;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final padding = context.pagePadding;
    Widget limit(Widget child) => Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
        child: child,
      ),
    );

    return Scaffold(
      appBar: showBack ? AppBar(toolbarHeight: AppSizes.touchTarget + 8) : null,
      body: SafeArea(
        top: !showBack,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  padding,
                  showBack ? 0 : AppSpacing.xl,
                  padding,
                  AppSpacing.xl,
                ),
                child: limit(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (step case final step?) ...[
                        _StepBar(step: step.step, total: step.total),
                        const SizedBox(height: AppSpacing.xl),
                      ],
                      if (header != null) ...[
                        header!,
                        const SizedBox(height: AppSpacing.lg),
                      ] else if (icon != null) ...[
                        IconBadge(icon!, size: 56),
                        const SizedBox(height: AppSpacing.lg),
                      ],
                      Semantics(
                        header: true,
                        child: Text(title, style: context.text.screenTitle),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      ...children,
                    ],
                  ),
                ),
              ),
            ),
            const Divider(),
            ColoredBox(
              color: context.colors.surface,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: padding,
                  vertical: AppSpacing.md,
                ),
                child: limit(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.sm,
                    children: actions,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Paragraphs with the same spacing everywhere.
class BodyText extends StatelessWidget {
  const BodyText(this.text, {super.key, this.secondary = false});

  final String text;
  final bool secondary;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Text(
        text,
        style: secondary ? context.text.secondary : context.text.body,
      ),
    );
  }
}

/// "Step 2 of 3" with a bar of segments, one per step.
class _StepBar extends StatelessWidget {
  const _StepBar({required this.step, required this.total});

  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      label: AppLocalizations.of(context).onboardingStep(step, total),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).onboardingStep(step, total),
            style: context.text.groupLabel.tabular,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            spacing: AppSpacing.xs + 2,
            children: [
              for (var i = 1; i <= total; i++)
                Expanded(
                  child: AnimatedContainer(
                    duration: AppMotion.of(context),
                    height: 4,
                    decoration: BoxDecoration(
                      color: i <= step ? colors.primary : colors.border,
                      borderRadius: AppRadius.pill,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
