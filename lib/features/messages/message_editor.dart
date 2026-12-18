import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/platform/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/surfaces.dart';
import '../../l10n/generated/app_localizations.dart';
import 'message_template.dart';
import 'messages_screen.dart';
import 'sms_length.dart';
import '../../core/widgets/app_icon.dart';

/// The time {time} shows in the preview: now, formatted by the phone like in a
/// real message. The Messages screen reads it again when the minute changes.
final previewTimeProvider = FutureProvider.autoDispose<String>(
  (ref) => ref
      .watch(nativeApiProvider)
      .formatTime(DateTime.now().millisecondsSinceEpoch),
);

/// A message field with insert buttons, a live preview and, for SMS, the
/// counter.
class MessageEditor extends ConsumerWidget {
  const MessageEditor({
    super.key,
    required this.label,
    required this.controller,
    required this.businessName,
    this.isSms = false,
    this.offNote,
    this.icon,
  });

  final String label;
  final TextEditingController controller;
  final String businessName;
  final bool isSms;

  /// Shown when this kind of message is turned off.
  final String? offNote;
  final AppIcons? icon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final time = ref.watch(previewTimeProvider).value ?? '';

    Widget insert(String field, String placeholder) => Semantics(
      label: l10n.messagesInsertSemantics(field, label),
      button: true,
      excludeSemantics: true,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          shape: const StadiumBorder(),
          side: BorderSide(color: context.colors.border),
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.lg,
            AppSpacing.xs,
          ),
        ),
        onPressed: () => insertAtCursor(controller, placeholder),
        icon: const AppIcon(AppIcons.add, size: 18),
        label: Text(field),
      ),
    );

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MessageField(label: label, controller: controller, icon: icon),
          if (offNote != null) ...[
            const SizedBox(height: AppSpacing.sm),
            StatusPill(icon: AppIcons.info, text: offNote!),
          ],
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              insert(l10n.messagesInsertName, Placeholders.businessName),
              insert(l10n.messagesInsertTime, Placeholders.time),
            ],
          ),
          ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              final preview = renderMessage(
                controller.text,
                businessName: businessName,
                time: time,
              );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isSms) _SmsCounter(text: preview),
                  const SizedBox(height: AppSpacing.lg),
                  _Preview(text: preview),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SmsCounter extends StatelessWidget {
  const _SmsCounter({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final count = countSms(text);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Semantics(
        liveRegion: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.smsCounter(count.characters, count.parts),
              style: context.text.secondary.tabular,
            ),
            if (count.unicode)
              Text(l10n.smsCounterUnicode, style: context.text.secondary),
            if (count.parts > 1)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: StatusPill(
                  icon: AppIcons.warning,
                  tone: Tone.warning,
                  text: l10n.smsCounterWarning(count.parts),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The message as a customer receives it.
class _Preview extends StatelessWidget {
  const _Preview({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.messagesPreview, style: context.text.groupLabel),
          const SizedBox(height: AppSpacing.sm),
          // Shaped like a received message.
          Container(
            constraints: const BoxConstraints(minWidth: double.infinity),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: context.colors.neutralSoft,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(16),
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Text(text, style: context.text.body),
          ),
        ],
      ),
    );
  }
}
