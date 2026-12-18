import 'package:callback_note/core/platform/native_api.g.dart';
import 'package:callback_note/features/history/history_csv.dart';
import 'package:callback_note/l10n/generated/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_native.dart';

void main() {
  final l10n = AppLocalizationsEn();

  test('cells are quoted only when needed', () {
    expect(csvCell('Asha'), 'Asha');
    expect(csvCell('Patil, Motors'), '"Patil, Motors"');
    expect(csvCell('Say "hi"'), '"Say ""hi"""');
    expect(csvCell('two\nlines'), '"two\nlines"');
  });

  test('formulas are not run by spreadsheets, phone numbers stay', () {
    expect(csvCell('=HYPERLINK("x")'), '"\'=HYPERLINK(""x"")"');
    expect(csvCell('@SUM(A1)'), "'@SUM(A1)");
    expect(csvCell('-5+3'), "'-5+3");
    expect(csvCell('+919812345678'), '+919812345678');
  });

  test('the file has a header, one row per record and readable texts', () {
    final time = DateTime(2026, 3, 10, 14, 5);
    final csv = historyCsv([
      testRecord(1, name: 'Asha, Pune', time: time),
      testRecord(
        2,
        time: time,
        sms: SmsStatus.failed,
        whatsApp: WhatsAppStatus.chatOpened,
        failure: SmsFailure.noSignal,
      ),
      testRecord(
        3,
        time: time,
        sms: SmsStatus.skipped,
        whatsApp: WhatsAppStatus.off,
        skip: SkipReason.blocked,
      ),
    ], l10n);

    expect(csv.startsWith('\uFEFF'), isTrue);
    final lines = csv.substring(1).split('\r\n');
    expect(lines, hasLength(5));
    expect(lines.last, isEmpty);
    expect(lines[0], 'Date,Time,Name,Number,SMS,WhatsApp,Reason');
    expect(
      lines[1],
      '2026-03-10,14:05,"Asha, Pune",+919800000001,SMS sent,'
      'WhatsApp not opened yet,',
    );
    expect(
      lines[2],
      '2026-03-10,14:05,,+919800000002,SMS failed,Chat opened,'
      'No mobile signal.',
    );
    expect(
      lines[3],
      '2026-03-10,14:05,,+919800000003,SMS skipped,,Skipped: blocked number',
    );
  });

  test('the file name has the date', () {
    expect(
      historyFileName(DateTime(2026, 12, 18, 9)),
      'callback-note-history-2026-12-18.csv',
    );
  });
}
