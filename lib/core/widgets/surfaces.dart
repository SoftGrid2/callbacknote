import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'app_icon.dart';

/// The colour pairs used for icons and status labels.
enum Tone { primary, success, error, warning, neutral }

extension ToneColors on Tone {
  /// The icon and text colour.
  Color foreground(AppColors c) => switch (this) {
    Tone.primary => c.primary,
    Tone.success => c.success,
    Tone.error => c.error,
    // The warning colour is too light for text, so its text uses the body
    // colour and only the icon is amber.
    Tone.warning => c.text,
    Tone.neutral => c.secondaryText,
  };

  Color icon(AppColors c) =>
      this == Tone.warning ? c.warningIcon : foreground(c);

  Color background(AppColors c) => switch (this) {
    Tone.primary => c.primarySoft,
    Tone.success => c.successSoft,
    Tone.error => c.errorSoft,
    Tone.warning => c.warningSoft,
    Tone.neutral => c.neutralSoft,
  };
}

/// A flat surface with a thin border. Tappable when [onTap] is given.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.color,
    this.borderColor,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: color ?? colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.card,
        side: BorderSide(color: borderColor ?? colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Rows in one card, divided by thin lines that start after the row icons.
class CardGroup extends StatelessWidget {
  const CardGroup({super.key, required this.children, this.indent = 68});

  final List<Widget> children;

  /// Where the divider starts. 0 for rows without a leading icon.
  final double indent;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0) Divider(indent: indent),
            child,
          ],
        ],
      ),
    );
  }
}

/// A small heading above a [CardGroup].
class GroupLabel extends StatelessWidget {
  const GroupLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.xs,
        AppSpacing.xl,
        AppSpacing.xs,
        AppSpacing.sm,
      ),
      child: Semantics(
        header: true,
        child: Text(text, style: context.text.groupLabel),
      ),
    );
  }
}

/// An icon on a soft square, at the start of rows and cards.
class IconBadge extends StatelessWidget {
  const IconBadge(
    this.icon, {
    super.key,
    this.tone = Tone.primary,
    this.size = AppSizes.badge,
    this.circle = false,
  });

  final AppIcons icon;
  final Tone tone;
  final double size;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AnimatedContainer(
      duration: AppMotion.of(context),
      curve: AppMotion.curve,
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tone.background(colors),
        borderRadius: circle ? null : AppRadius.badge,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
      ),
      child: AppIcon(icon, size: size * 0.5, color: tone.icon(colors)),
    );
  }
}

/// A status as a small rounded label: always an icon with text, never colour
/// alone.
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.icon,
    required this.text,
    this.tone = Tone.neutral,
  });

  final AppIcons icon;
  final String text;
  final Tone tone;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tone.background(colors),
        borderRadius: AppRadius.pill,
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.sm,
          AppSpacing.xs,
          AppSpacing.md,
          AppSpacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIcon(icon, size: AppSizes.smallIcon, color: tone.icon(colors)),
            const SizedBox(width: AppSpacing.xs + 2),
            Flexible(
              child: Text(
                text,
                style: context.text.bodySmall!.copyWith(
                  color: tone.foreground(colors),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cross-fades between children when [child]'s key changes. Instant when
/// animations are off.
class FadeSwitch extends StatelessWidget {
  const FadeSwitch({super.key, required this.child, this.alignment});

  final Widget child;
  final AlignmentGeometry? alignment;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppMotion.of(context),
      switchInCurve: AppMotion.curve,
      switchOutCurve: Curves.easeIn,
      layoutBuilder: (current, previous) => Stack(
        alignment: alignment ?? AlignmentDirectional.topStart,
        children: [...previous, ?current],
      ),
      child: child,
    );
  }
}

/// Grows and shrinks with its child, so content below moves smoothly.
class SmoothSize extends StatelessWidget {
  const SmoothSize({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: AppMotion.of(context),
      curve: AppMotion.curve,
      alignment: AlignmentDirectional.topStart,
      child: child,
    );
  }
}
