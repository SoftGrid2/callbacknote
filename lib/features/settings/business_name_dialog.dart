import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';

/// Closes with the new name, or with null when cancelled.
class BusinessNameDialog extends StatefulWidget {
  const BusinessNameDialog({super.key, required this.initial});

  final String initial;

  @override
  State<BusinessNameDialog> createState() => _BusinessNameDialogState();
}

class _BusinessNameDialogState extends State<BusinessNameDialog> {
  late final _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.settingsBusinessName),
      content: Semantics(
        label: l10n.settingsBusinessName,
        child: TextField(
          controller: _name,
          autofocus: true,
          maxLength: 60,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          onSubmitted: (value) => Navigator.pop(context, value),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _name.text),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
