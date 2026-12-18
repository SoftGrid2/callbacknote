import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/surfaces.dart';

/// One setting in a [CardGroup]: an icon, the name, the current value and,
/// when it can be changed, an arrow.
class SettingRow extends StatelessWidget {
  const SettingRow({
    super.key,
    required this.title,
    this.icon,
    this.value,
    this.onTap,
    this.trailing,
    this.footer,
  });

  final String title;
  final AppIcons? icon;
  final String? value;
  final VoidCallback? onTap;

  /// In place of the arrow, for example a switch.
  final Widget? trailing;

  /// A note or a button under the text, inside the same row.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.touchTarget + 16),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              IconBadge(icon!),
              const SizedBox(width: AppSpacing.md),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.text.listTitle),
                  if (value != null && value!.isNotEmpty)
                    Text(value!, style: context.text.secondary),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: AppSpacing.md),
              trailing!,
            ] else if (onTap != null) ...[
              const SizedBox(width: AppSpacing.sm),
              AppIcon(AppIcons.chevron, size: 20, color: colors.secondaryText),
            ],
          ],
        ),
      ),
    );
    final tappable = MergeSemantics(
      child: onTap == null
          ? row
          : Semantics(
              button: trailing == null,
              child: InkWell(onTap: onTap, child: row),
            ),
    );
    if (footer == null) return tappable;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        tappable,
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            icon == null ? AppSpacing.lg : 68,
            0,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: footer,
        ),
      ],
    );
  }
}
