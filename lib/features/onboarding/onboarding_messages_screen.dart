import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/platform/native_api.g.dart';
import '../../core/platform/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/async_states.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/step_page.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../router.dart';
import '../messages/messages_screen.dart';
import 'onboarding_steps.dart';

/// The last step: the user reads the message before anything can be sent.
class OnboardingMessagesScreen extends ConsumerWidget {
  const OnboardingMessagesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    return settings.when(
      skipLoadingOnReload: true,
      data: (saved) => _Form(saved: saved),
      loading: () => const Scaffold(body: SafeArea(child: LoadingState())),
      error: (_, _) => Scaffold(
        body: SafeArea(
          child: ErrorState(onRetry: () => ref.invalidate(settingsProvider)),
        ),
      ),
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form({required this.saved});

  final Settings saved;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.saved.businessName);
  late final _sms = TextEditingController(text: widget.saved.smsTemplate);
  late final _whatsApp = TextEditingController(
    text: widget.saved.whatsAppTemplate,
  );
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _sms.dispose();
    _whatsApp.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(settingsProvider.notifier)
          .save(
            SettingsPatch(
              businessName: _name.text,
              smsTemplate: _sms.text,
              whatsAppTemplate: _whatsApp.text,
              onboardingCompleted: true,
            ),
          );
      if (mounted) context.go(Routes.home);
    } on Exception {
      if (!mounted) return;
      setState(() => _saving = false);
      showMessage(context, AppLocalizations.of(context).saveError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = ref.watch(phoneBrandProvider).value;
    final total = onboardingStepCount(brand);
    return StepPage(
      title: l10n.onboardingMessagesTitle,
      step: (step: total, total: total),
      icon: AppIcons.messages,
      actions: [
        FilledButton(
          onPressed: _saving ? null : _finish,
          child: Text(l10n.onboardingFinish),
        ),
      ],
      children: [
        BodyText(l10n.onboardingMessagesBody, secondary: true),
        Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MessageField(
                label: l10n.settingsBusinessName,
                controller: _name,
                emptyText: l10n.businessNameEmpty,
                minLines: 1,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(l10n.messagesHint, style: context.text.secondary),
              const SizedBox(height: AppSpacing.md),
              MessageField(label: l10n.messagesSms, controller: _sms),
              const SizedBox(height: AppSpacing.lg),
              MessageField(label: l10n.messagesWhatsApp, controller: _whatsApp),
            ],
          ),
        ),
      ],
    );
  }
}
