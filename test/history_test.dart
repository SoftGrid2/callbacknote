import 'package:callback_note/core/platform/native_api.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_test.dart' show openTab;
import 'fake_native.dart';

void main() {
  late FakeNative native;

  setUp(() {
    native = FakeNative()
      ..records = [
        testRecord(1, name: 'Asha Kulkarni'),
        testRecord(
          2,
          name: 'Ravi Shinde',
          sms: SmsStatus.failed,
          failure: SmsFailure.noSignal,
        ),
        testRecord(
          3,
          sms: SmsStatus.skipped,
          whatsApp: WhatsAppStatus.skipped,
          skip: SkipReason.landline,
          canMessage: false,
        ),
      ];
  });

  Future<void> openHistory(WidgetTester tester) async {
    await pumpApp(tester, native);
    await openTab(tester, 'History');
  }

  Future<void> openRecord(WidgetTester tester, String title) async {
    await tester.tap(find.text(title).last);
    await tester.pumpAndSettle();
  }

  testWidgets('filters and search narrow the list', (tester) async {
    await openHistory(tester);
    expect(find.text('Asha Kulkarni'), findsOneWidget);
    expect(find.text('Ravi Shinde'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Failed'));
    await tester.pumpAndSettle();
    expect(find.text('Asha Kulkarni'), findsNothing);
    expect(find.text('Ravi Shinde'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Skipped'));
    await tester.pumpAndSettle();
    expect(find.text('+919800000003'), findsOneWidget);
    expect(find.text('Ravi Shinde'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.enterText(find.byType(TextField), 'asha');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('Asha Kulkarni'), findsOneWidget);
    expect(find.text('Ravi Shinde'), findsNothing);

    await tester.enterText(find.byType(TextField), 'nobody');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(
      find.text('No calls match. Try another filter or search.'),
      findsOneWidget,
    );
  });

  testWidgets('a failed SMS shows the reason and can be sent again', (
    tester,
  ) async {
    await openHistory(tester);
    await openRecord(tester, 'Ravi Shinde');
    expect(find.text('No mobile signal.'), findsOneWidget);
    expect(find.text('+919800000002'), findsWidgets);

    await tester.tap(find.text('Send SMS again'));
    await tester.pumpAndSettle();
    expect(native.resent, [2]);
    expect(find.text('Sending the SMS again.'), findsOneWidget);
    // The record updates while the details are open.
    expect(find.text('Sending SMS'), findsWidgets);
    expect(find.text('Send SMS again'), findsNothing);
  });

  testWidgets('send again says when the daily limit stops it', (tester) async {
    native.resendResult = ResendResult.limitReached;
    await openHistory(tester);
    await openRecord(tester, 'Ravi Shinde');
    await tester.tap(find.text('Send SMS again'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Daily SMS limit reached. Try tomorrow or raise the limit in Settings.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('details can call, open WhatsApp and add to the lists', (
    tester,
  ) async {
    await openHistory(tester);
    await openRecord(tester, 'Asha Kulkarni');
    expect(find.text('Send SMS again'), findsNothing);

    await tester.tap(find.text('Call'));
    await tester.pumpAndSettle();
    expect(native.dialled, ['+919800000001']);

    await tester.tap(find.text('Open WhatsApp'));
    await tester.pumpAndSettle();
    expect(native.openedChats, [1]);

    await tester.tap(find.text('Add to blocked list'));
    await tester.pumpAndSettle();
    expect(find.text('Added to your blocked list.'), findsOneWidget);
    final blocked = native.numbers[NumberList.blocked]!.single;
    expect(blocked.number, '+919800000001');
    expect(blocked.label, 'Asha Kulkarni');

    await tester.tap(find.text('Add to customer list'));
    await tester.pumpAndSettle();
    expect(
      native.numbers[NumberList.customers]!.single.number,
      '+919800000001',
    );
  });

  testWidgets('WhatsApp not installed is said plainly', (tester) async {
    native.chatResult = OpenChatResult.notInstalled;
    await openHistory(tester);
    await openRecord(tester, 'Asha Kulkarni');
    await tester.tap(find.text('Open WhatsApp'));
    await tester.pumpAndSettle();
    expect(
      find.text('WhatsApp is not installed on this phone.'),
      findsOneWidget,
    );
  });

  testWidgets('a landline offers only Call', (tester) async {
    await openHistory(tester);
    await openRecord(tester, '+919800000003');
    expect(find.text('Skipped: landline'), findsWidgets);
    expect(find.text('Call'), findsOneWidget);
    expect(find.text('Open WhatsApp'), findsNothing);
    expect(find.text('Add to blocked list'), findsNothing);
  });

  testWidgets('a blocked number shows it and offers no block', (tester) async {
    native.records = [testRecord(5, name: 'Spam', isBlocked: true)];
    await openHistory(tester);
    await openRecord(tester, 'Spam');
    expect(find.text('In your blocked list'), findsOneWidget);
    expect(find.text('Add to blocked list'), findsNothing);
    expect(find.text('Add to customer list'), findsOneWidget);
  });

  testWidgets('export saves a CSV file of all records', (tester) async {
    await openHistory(tester);
    await tester.tap(find.byTooltip('More options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Export to CSV'));
    await tester.pumpAndSettle();
    final (name, content) = native.savedFiles.single;
    expect(name, startsWith('callback-note-history-'));
    expect(name, endsWith('.csv'));
    expect('\r\n'.allMatches(content), hasLength(4));
    expect(content, contains('Asha Kulkarni'));
    expect(find.text('History saved.'), findsOneWidget);
  });

  testWidgets('cancelling the file picker says nothing', (tester) async {
    native.saveResult = SaveFileResult.cancelled;
    await openHistory(tester);
    await tester.tap(find.byTooltip('More options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Export to CSV'));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('clearing history asks first', (tester) async {
    await openHistory(tester);
    await tester.tap(find.byTooltip('More options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear history'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(native.records, hasLength(3));

    await tester.tap(find.byTooltip('More options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear history'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(native.records, isEmpty);
    expect(find.text('History cleared.'), findsOneWidget);
    expect(
      find.text(
        'No unanswered calls yet. They will appear here after your next call.',
      ),
      findsOneWidget,
    );
  });
}
