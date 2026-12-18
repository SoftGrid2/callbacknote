import 'package:flutter/material.dart';

import '../../core/platform/native_api.g.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/surfaces.dart';
import '../../l10n/generated/app_localizations.dart';

/// Today's numbers as three tiles, or as rows in one card when the words need
/// more room.
class TodayStatsRow extends StatelessWidget {
  const TodayStatsRow({super.key, required this.stats});

  static const _minTileWidth = 104.0;

  final TodayStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = [
      (
        AppIcons.missedCall,
        Tone.primary,
        stats.unansweredCalls,
        l10n.statUnanswered,
      ),
      (AppIcons.send, Tone.success, stats.smsSent, l10n.statSmsSent),
      (AppIcons.chat, Tone.primary, stats.chatsOpened, l10n.statChatsOpened),
    ];
    final tileWidth = MediaQuery.textScalerOf(context).scale(_minTileWidth);

    return LayoutBuilder(
      builder: (context, constraints) {
        final gaps = AppSpacing.md * (items.length - 1);
        final sideBySide =
            constraints.maxWidth >= tileWidth * items.length + gaps;
        return sideBySide ? _tiles(context, items) : _rows(context, items);
      },
    );
  }

  Widget _tiles(
    BuildContext context,
    List<(AppIcons, Tone, int, String)> items,
  ) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        for (final (icon, tone, count, label) in items)
          Expanded(
            child: MergeSemantics(
              child: AppCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconBadge(icon, tone: tone, size: 36),
                    const SizedBox(height: AppSpacing.md),
                    AnimatedCount(count, style: context.text.statValue.tabular),
                    Text(label, style: context.text.secondary),
                  ],
                ),
              ),
            ),
          ),
      ],
    ),
  );

  Widget _rows(
    BuildContext context,
    List<(AppIcons, Tone, int, String)> items,
  ) => CardGroup(
    children: [
      for (final (icon, tone, count, label) in items)
        MergeSemantics(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: [
                IconBadge(icon, tone: tone),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: Text(label, style: context.text.body)),
                const SizedBox(width: AppSpacing.md),
                AnimatedCount(
                  count,
                  style: context.text.sectionHeading.tabular,
                ),
              ],
            ),
          ),
        ),
    ],
  );
}

/// A number that counts to its new value when it changes.
class AnimatedCount extends StatelessWidget {
  const AnimatedCount(this.value, {super.key, required this.style});

  final int value;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value.toDouble()),
      duration: AppMotion.of(context, const Duration(milliseconds: 250)),
      curve: AppMotion.curve,
      builder: (context, shown, _) => Text('${shown.round()}', style: style),
    );
  }
}
