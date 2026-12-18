import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/platform/native_api.g.dart';
import '../../core/platform/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/generated/app_localizations.dart';

/// Adds a number to a list. Closes with true when it was added.
class AddNumberDialog extends ConsumerStatefulWidget {
  const AddNumberDialog({super.key, required this.list, required this.country});

  final NumberList list;

  /// The default country's name, for the help text.
  final String country;

  @override
  ConsumerState<AddNumberDialog> createState() => _AddNumberDialogState();
}

class _AddNumberDialogState extends ConsumerState<AddNumberDialog> {
  final _form = GlobalKey<FormState>();
  final _number = TextEditingController();
  final _name = TextEditingController();
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _number.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _error = null);
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    String? error;
    try {
      final response = await ref
          .read(nativeApiProvider)
          .addNumber(widget.list, _number.text, _name.text);
      error = switch (response.result) {
        AddNumberResult.added => null,
        AddNumberResult.invalid => l10n.addNumberInvalid,
        AddNumberResult.duplicate => l10n.addNumberDuplicate,
      };
    } on Exception {
      error = l10n.saveError;
    }
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context, true);
      return;
    }
    setState(() {
      _saving = false;
      _error = error;
    });
    _form.currentState!.validate();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(
        widget.list == NumberList.blocked
            ? l10n.addBlockedTitle
            : l10n.addCustomerTitle,
      ),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              label: l10n.addNumberNumber,
              child: TextFormField(
                controller: _number,
                autofocus: true,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9+ \-()]')),
                ],
                style: context.text.body.tabular,
                decoration: InputDecoration(
                  labelText: l10n.addNumberNumber,
                  helperText: l10n.addNumberHelp(widget.country),
                  helperMaxLines: 3,
                  errorMaxLines: 3,
                ),
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                validator: (value) {
                  if ((value ?? '').replaceAll(RegExp(r'\D'), '').length < 3) {
                    return l10n.addNumberInvalid;
                  }
                  return _error;
                },
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Semantics(
              label: l10n.addNumberName,
              child: TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                style: context.text.body,
                decoration: InputDecoration(labelText: l10n.addNumberName),
                onFieldSubmitted: (_) => _add(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _saving ? null : _add, child: Text(l10n.add)),
      ],
    );
  }
}
