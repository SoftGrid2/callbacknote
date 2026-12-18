import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/platform/native_api.g.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/surfaces.dart';
import '../../l10n/generated/app_localizations.dart';
import 'record_texts.dart';

/// The icon and colour that sum up what happened after a call.
(AppIcons, Tone) recordOutcome(CallRecord record) {
  if (record.skipReason != null) return (AppIcons.blocked, Tone.neutral);
  return switch (record.smsStatus) {
    SmsStatus.failed => (AppIcons.error, Tone.error),
    SmsStatus.sending => (AppIcons.pending, Tone.primary),
    SmsStatus.sent => (AppIcons.success, Tone.success),
    SmsStatus.off || SmsStatus.skipped => switch (record.whatsAppStatus) {
      WhatsAppStatus.chatOpened => (AppIcons.success, Tone.success),
      WhatsAppStatus.notified => (AppIcons.chat, Tone.primary),
      _ => (AppIcons.missedCall, Tone.neutral),
    },
  };
}

class RecordTile extends StatelessWidget {
  const RecordTile({
    super.key,
    required this.record,
    this.onTap,
    this.selected = false,
  });

  final CallRecord record;
  final VoidCallback? onTap;

  /// Shown next to the details on wide screens.
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final locale = Localizations.localeOf(context).toString();
    final time = DateFormat.jm(
      locale,
    ).format(DateTime.fromMillisecondsSinceEpoch(record.callTimeMillis));
    final name = record.name?.trim() ?? '';
    final (icon, tone) = recordOutcome(record);
    final pills = _statusPills(context);

    final content = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBadge(icon, tone: tone, circle: true),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: Text(
                        name.isEmpty ? record.number : name,
                        style: context.text.listTitle.tabular,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Text(time, style: context.text.bodySmall!.tabular),
                  ],
                ),
                if (name.isNotEmpty)
                  Text(record.number, style: context.text.secondary.tabular),
                if (pills.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: pills,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
    final marked = AnimatedContainer(
      duration: AppMotion.of(context),
      curve: AppMotion.curve,
      decoration: BoxDecoration(
        color: colors.primarySoft.withValues(alpha: selected ? 0.5 : 0),
        border: BorderDirectional(
          start: BorderSide(
            color: selected ? colors.primary : colors.primary.withAlpha(0),
            width: 3,
          ),
        ),
      ),
      child: content,
    );
    return MergeSemantics(
      child: onTap == null
          ? marked
          : Semantics(
              button: true,
              selected: selected,
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(onTap: onTap, child: marked),
              ),
            ),
    );
  }

  List<Widget> _statusPills(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final skipped = record.skipReason;

    final sms = switch (record.smsStatus) {
      SmsStatus.off => null,
      // The reason already says it.
      SmsStatus.skipped when skipped != null => null,
      SmsStatus.skipped => StatusPill(
        icon: AppIcons.blocked,
        text: l10n.smsSkipped,
      ),
      SmsStatus.sending => StatusPill(
        icon: AppIcons.pending,
        text: l10n.smsSending,
        tone: Tone.primary,
      ),
      SmsStatus.sent => StatusPill(
        icon: AppIcons.send,
        text: l10n.smsSent,
        tone: Tone.success,
      ),
      SmsStatus.failed => StatusPill(
        icon: AppIcons.error,
        text: l10n.smsFailed,
        tone: Tone.error,
      ),
    };
    final whatsApp = switch (record.whatsAppStatus) {
      WhatsAppStatus.off => null,
      WhatsAppStatus.skipped when skipped != null => null,
      WhatsAppStatus.skipped => StatusPill(
        icon: AppIcons.blocked,
        text: l10n.whatsAppSkipped,
      ),
      WhatsAppStatus.notInstalled => StatusPill(
        icon: AppIcons.info,
        text: l10n.whatsAppNotInstalled,
      ),
      WhatsAppStatus.notified => StatusPill(
        icon: AppIcons.notification,
        text: l10n.whatsAppNotified,
        tone: Tone.primary,
      ),
      WhatsAppStatus.chatOpened => StatusPill(
        icon: AppIcons.chat,
        text: l10n.whatsAppChatOpened,
        tone: Tone.success,
      ),
    };
    return [
      if (skipped != null)
        StatusPill(icon: AppIcons.blocked, text: l10n.skipReason(skipped)),
      ?sms,
      ?whatsApp,
    ];
  }
}
