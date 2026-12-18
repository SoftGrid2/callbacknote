import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/generated/app_localizations.dart';

/// Closes with the new limit, or with null when cancelled.
class DailyLimitDialog extends StatefulWidget {
  const DailyLimitDialog({super.key, required this.initial});

  static const min = 1;
  static const max = 1000;

  final int initial;

  @override
  State<DailyLimitDialog> createState() => _DailyLimitDialogState();
}

class _DailyLimitDialogState extends State<DailyLimitDialog> {
  final _form = GlobalKey<FormState>();
  late final _limit = TextEditingController(text: '${widget.initial}');

  @override
  void dispose() {
    _limit.dispose();
    super.dispose();
  }

  void _save() {
    if (_form.currentState!.validate()) {
      Navigator.pop(context, int.parse(_limit.text));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.dailyLimitTitle),
      content: Form(
        key: _form,
        child: Semantics(
          label: l10n.dailyLimitTitle,
          child: TextFormField(
            controller: _limit,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(4),
            ],
            decoration: InputDecoration(helperText: l10n.dailyLimitHelp),
            onFieldSubmitted: (_) => _save(),
            validator: (value) {
              final limit = int.tryParse(value ?? '');
              final valid =
                  limit != null &&
                  limit >= DailyLimitDialog.min &&
                  limit <= DailyLimitDialog.max;
              return valid ? null : l10n.dailyLimitInvalid;
            },
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(l10n.save)),
      ],
    );
  }
}
