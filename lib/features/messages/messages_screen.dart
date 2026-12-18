import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/platform/native_api.g.dart';
import '../../core/platform/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/async_states.dart';
import '../../core/widgets/surfaces.dart';
import '../../l10n/generated/app_localizations.dart';
import 'message_editor.dart';
import 'test_sms_dialog.dart';
import '../../core/widgets/app_icon.dart';

class MessagesScreen extends ConsumerWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppPage(
      title: AppLocalizations.of(context).navMessages,
      slivers: [
        SliverToBoxAdapter(
          child: AsyncView(
            value: ref.watch(settingsProvider),
            onRetry: () => ref.invalidate(settingsProvider),
            builder: (settings) => _MessagesForm(saved: settings),
          ),
        ),
      ],
    );
  }
}

class _MessagesForm extends ConsumerStatefulWidget {
  const _MessagesForm({required this.saved});

  final Settings saved;

  @override
  ConsumerState<_MessagesForm> createState() => _MessagesFormState();
}

class _MessagesFormState extends ConsumerState<_MessagesForm> {
  final _form = GlobalKey<FormState>();
  late final _sms = TextEditingController(text: widget.saved.smsTemplate);
  late final _whatsApp = TextEditingController(
    text: widget.saved.whatsAppTemplate,
  );
  bool _saving = false;
  Timer? _minute;

  @override
  void initState() {
    super.initState();
    _waitForNextMinute();
  }

  /// Keeps {time} in the preview current.
  void _waitForNextMinute() {
    final now = DateTime.now();
    _minute = Timer(
      Duration(seconds: 60 - now.second, milliseconds: -now.millisecond),
      () {
        ref.invalidate(previewTimeProvider);
        _waitForNextMinute();
      },
    );
  }

  @override
  void dispose() {
    _minute?.cancel();
    _sms.dispose();
    _whatsApp.dispose();
    super.dispose();
  }

  bool get _changed =>
      _sms.text.trim() != widget.saved.smsTemplate ||
      _whatsApp.text.trim() != widget.saved.whatsAppTemplate;

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _saving = true);
    var result = l10n.messagesSaved;
    try {
      await ref
          .read(settingsProvider.notifier)
          .save(
            SettingsPatch(
              smsTemplate: _sms.text,
              whatsAppTemplate: _whatsApp.text,
            ),
          );
    } on Exception {
      result = l10n.saveError;
    }
    if (!mounted) return;
    setState(() => _saving = false);
    showMessage(context, result);
  }

  Future<void> _sendTest() async {
    final l10n = AppLocalizations.of(context);
    if (_sms.text.trim().isEmpty) {
      showMessage(context, l10n.messagesEmpty);
      return;
    }
    await showDialog<void>(
      context: context,
      animationStyle: AppMotion.dialog(context),
      barrierDismissible: false,
      builder: (_) => TestSmsDialog(template: _sms.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = widget.saved;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.messagesHint, style: context.text.secondary),
          if (settings.businessName.trim().isEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            StatusPill(
              icon: AppIcons.warning,
              tone: Tone.warning,
              text: l10n.messagesNoBusinessName,
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          MessageEditor(
            icon: AppIcons.send,
            label: l10n.messagesSms,
            controller: _sms,
            businessName: settings.businessName,
            isSms: true,
            offNote: settings.smsEnabled ? null : l10n.messagesSmsOff,
          ),
          const SizedBox(height: AppSpacing.lg),
          MessageEditor(
            icon: AppIcons.chat,
            label: l10n.messagesWhatsApp,
            controller: _whatsApp,
            businessName: settings.businessName,
            offNote: settings.whatsAppEnabled ? null : l10n.messagesWhatsAppOff,
          ),
          const SizedBox(height: AppSpacing.xl),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              ListenableBuilder(
                listenable: Listenable.merge([_sms, _whatsApp]),
                builder: (context, _) => FilledButton.icon(
                  onPressed: _changed && !_saving ? _save : null,
                  icon: _saving
                      ? const ButtonSpinner()
                      : const AppIcon(AppIcons.check, size: 20),
                  label: Text(l10n.messagesSave),
                ),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(
                    AppSizes.touchTarget,
                    AppSizes.button,
                  ),
                ),
                onPressed: _sendTest,
                icon: const AppIcon(AppIcons.phone, size: 20),
                label: Text(l10n.messagesTestSms),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A labelled multi-line field that refuses empty text.
class MessageField extends StatelessWidget {
  const MessageField({
    super.key,
    required this.label,
    required this.controller,
    this.emptyText,
    this.minLines = 3,
    this.icon,
  });

  final String label;
  final TextEditingController controller;

  /// Shown when the field is empty. Defaults to "Write a message first."
  final String? emptyText;
  final int minLines;
  final AppIcons? icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Row(
            children: [
              if (icon != null) ...[
                IconBadge(icon!, size: 36),
                const SizedBox(width: AppSpacing.md),
              ],
              Expanded(child: Text(label, style: context.text.sectionHeading)),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Semantics(
          label: label,
          child: TextFormField(
            controller: controller,
            style: context.text.body,
            minLines: minLines,
            maxLines: null,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: (value) => (value ?? '').trim().isEmpty
                ? emptyText ?? AppLocalizations.of(context).messagesEmpty
                : null,
          ),
        ),
      ],
    );
  }
}
