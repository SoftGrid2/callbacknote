import 'package:intl/intl.dart';

import '../../core/platform/native_api.g.dart';
import '../../l10n/generated/app_localizations.dart';
import 'record_texts.dart';

String historyFileName(DateTime now) =>
    'callback-note-history-${DateFormat('yyyy-MM-dd').format(now)}.csv';

/// The records as CSV. Dates use a fixed form that spreadsheets read in every
/// language. Starts with a byte order mark so that Excel reads Marathi and
/// Hindi names correctly.
String historyCsv(List<CallRecord> records, AppLocalizations l10n) {
  final date = DateFormat('yyyy-MM-dd');
  final time = DateFormat('HH:mm');
  final rows = <List<String>>[
    [
      l10n.csvDate,
      l10n.csvTime,
      l10n.csvName,
      l10n.csvNumber,
      l10n.csvSms,
      l10n.csvWhatsApp,
      l10n.csvReason,
    ],
    for (final record in records)
      () {
        final when = DateTime.fromMillisecondsSinceEpoch(record.callTimeMillis);
        return [
          date.format(when),
          time.format(when),
          record.name ?? '',
          record.number,
          l10n.smsStatus(record.smsStatus) ?? '',
          l10n.whatsAppStatus(record.whatsAppStatus) ?? '',
          l10n.recordReason(record) ?? '',
        ];
      }(),
  ];
  return '\uFEFF${rows.map((row) => row.map(csvCell).join(',')).join('\r\n')}\r\n';
}

final _phoneNumber = RegExp(r'^\+?[0-9]+$');
final _needsQuotes = RegExp(r'[",\r\n]');

/// Quotes the cell when needed. A cell that a spreadsheet would run as a
/// formula gets a leading apostrophe; phone numbers such as +91… stay as they
/// are, because a spreadsheet reads them as plain numbers.
String csvCell(String value) {
  var cell = value;
  if (cell.isNotEmpty &&
      '=+-@\t\r'.contains(cell[0]) &&
      !_phoneNumber.hasMatch(cell)) {
    cell = "'$cell";
  }
  if (_needsQuotes.hasMatch(cell)) {
    cell = '"${cell.replaceAll('"', '""')}"';
  }
  return cell;
}
