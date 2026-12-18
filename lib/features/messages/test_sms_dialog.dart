import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/platform/native_api.g.dart';
import '../../core/platform/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/async_states.dart';
import '../../l10n/generated/app_localizations.dart';
import '../history/record_texts.dart';
import '../../core/widgets/app_icon.dart';

enum _Stage { number, confirm, sending, done }

/// Asks for a number, asks again before sending, then shows Android's result.
class TestSmsDialog extends ConsumerStatefulWidget {
  const TestSmsDialog({super.key, required this.template});

  /// The SMS text as it is in the editor, saved or not.
  final String template;

  @override
  ConsumerState<TestSmsDialog> createState() => _TestSmsDialogState();
}

class _TestSmsDialogState extends ConsumerState<TestSmsDialog> {
  final _form = GlobalKey<FormState>();
  final _number = TextEditingController();
  var _stage = _Stage.number;
  String _result = '';
  bool _sent = false;

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  void _next() {
    if (_form.currentState!.validate()) setState(() => _stage = _Stage.confirm);
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _stage = _Stage.sending);
    String text;
    var sent = false;
    try {
      final result = await ref
          .read(nativeApiProvider)
          .sendTestSms(_number.text.trim(), widget.template);
      sent = result.status == TestSmsStatus.sent;
      text = switch (result.status) {
        TestSmsStatus.sent => l10n.testSmsSent,
        TestSmsStatus.failed => l10n.testSmsFailed(
          l10n.smsFailure(result.failure ?? SmsFailure.unknown),
        ),
        TestSmsStatus.invalidNumber => l10n.testSmsWrongNumber,
        TestSmsStatus.noResult => l10n.testSmsNoResult,
      };
    } on Exception {
      text = l10n.testSmsFailed(l10n.failureUnknown);
    }
    if (!mounted) return;
    setState(() {
      _stage = _Stage.done;
      _sent = sent;
      _result = text;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final close = MaterialLocalizations.of(context).closeButtonLabel;
    return PopScope(
      canPop: _stage != _Stage.sending,
      child: AlertDialog(
        scrollable: true,
        title: Text(l10n.testSmsTitle),
        content: switch (_stage) {
          _Stage.number => Form(
            key: _form,
            child: Semantics(
              label: l10n.testSmsNumber,
              child: TextFormField(
                controller: _number,
                autofocus: true,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9+ \-()]')),
                ],
                style: context.text.body.tabular,
                decoration: InputDecoration(
                  labelText: l10n.testSmsNumber,
                  helperText: l10n.testSmsHelp,
                  helperMaxLines: 3,
                ),
                onFieldSubmitted: (_) => _next(),
                validator: (value) =>
                    (value ?? '').replaceAll(RegExp(r'\D'), '').length < 6
                    ? l10n.testSmsInvalid
                    : null,
              ),
            ),
          ),
          _Stage.confirm => Text(
            l10n.testSmsConfirm(_number.text.trim()),
            style: context.text.body,
          ),
          _Stage.sending => Row(
            children: [
              const SizedBox.square(
                dimension: AppSizes.icon,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(l10n.testSmsSending, style: context.text.body),
              ),
            ],
          ),
          _Stage.done => Semantics(
            liveRegion: true,
            child: StatusLabel(
              icon: _sent ? AppIcons.success : AppIcons.error,
              color: _sent ? context.colors.success : context.colors.error,
              text: _result,
              style: context.text.body,
            ),
          ),
        },
        actions: switch (_stage) {
          _Stage.number => [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: _next,
              child: Text(l10n.permissionsContinue),
            ),
          ],
          _Stage.confirm => [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
            FilledButton(onPressed: _send, child: Text(l10n.testSmsSend)),
          ],
          _Stage.sending => const [],
          _Stage.done => [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: Text(close),
            ),
          ],
        },
      ),
    );
  }
}
