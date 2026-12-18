import 'package:flutter/widgets.dart';

/// The placeholders, filled in for each call. Same as MessageTemplate.kt.
abstract final class Placeholders {
  static const businessName = '{business_name}';
  static const time = '{time}';
}

/// Fills in a message the way the phone does before sending it.
String renderMessage(
  String template, {
  required String businessName,
  required String time,
}) => template
    .replaceAll(Placeholders.businessName, businessName.trim())
    .replaceAll(Placeholders.time, time)
    .trim();

/// Inserts [text] at the cursor, or in place of the selected text.
void insertAtCursor(TextEditingController controller, String text) {
  final value = controller.value;
  final selection = value.selection;
  final start = selection.isValid ? selection.start : value.text.length;
  final end = selection.isValid ? selection.end : value.text.length;
  controller.value = value.copyWith(
    text: value.text.replaceRange(start, end, text),
    selection: TextSelection.collapsed(offset: start + text.length),
    composing: TextRange.empty,
  );
}
