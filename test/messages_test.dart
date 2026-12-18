import 'package:callback_note/core/platform/native_api.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_test.dart' show openTab;
import 'fake_native.dart';

Finder _field(String label) => switch (label) {
  'SMS message' => find.byType(EditableText).at(0),
  'WhatsApp message' => find.byType(EditableText).at(1),
  _ => find.descendant(
    of: find.byType(AlertDialog),
    matching: find.byType(EditableText),
  ),
};

void main() {
  late FakeNative native;

  setUp(() {
    native = FakeNative()
      ..settings = testSettings(
        businessName: 'Patil Motors',
        smsTemplate: 'Hello, this is {business_name}.',
        whatsAppTemplate: 'Called at {time}.',
      );
  });

  Future<void> openMessages(WidgetTester tester) async {
    await pumpApp(tester, native);
    await openTab(tester, 'Messages');
  }

  testWidgets('preview shows the real business name and time', (tester) async {
    await openMessages(tester);
    expect(find.text('Hello, this is Patil Motors.'), findsOneWidget);
    expect(find.text('Called at 10:30 am.'), findsOneWidget);
  });

  testWidgets('counter counts the message as sent and warns above one SMS', (
    tester,
  ) async {
    await openMessages(tester);
    // "Hello, this is Patil Motors." has 28 characters.
    expect(find.text('28 characters, 1 SMS'), findsOneWidget);
    expect(find.textContaining('Longer than one SMS'), findsNothing);

    await tester.enterText(_field('SMS message'), 'a' * 161);
    await tester.pump();
    expect(find.text('161 characters, 2 SMS'), findsOneWidget);
    expect(
      find.text(
        'Longer than one SMS. Each customer uses 2 SMS from your plan.',
      ),
      findsOneWidget,
    );

    await tester.enterText(_field('SMS message'), 'नमस्कार {business_name}');
    await tester.pump();
    // नमस्कार is 7 UTF-16 code units, like on the network.
    expect(find.text('20 characters, 1 SMS'), findsOneWidget);
    expect(
      find.text('Marathi, Hindi and emoji allow 70 characters per SMS.'),
      findsOneWidget,
    );
  });

  testWidgets('insert buttons add the placeholder at the cursor', (
    tester,
  ) async {
    await openMessages(tester);
    await tester.enterText(_field('SMS message'), 'Call time: ');
    await tester.tap(find.bySemanticsLabel('Insert Time into the SMS message'));
    await tester.pump();
    final field = tester.widget<EditableText>(_field('SMS message'));
    expect(field.controller.text, 'Call time: {time}');
    expect(find.text('Call time: 10:30 am'), findsOneWidget);
  });

  testWidgets('saves both messages', (tester) async {
    await openMessages(tester);
    await tester.enterText(_field('WhatsApp message'), 'New WhatsApp text');
    await tester.ensureVisible(find.text('Save messages'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save messages'));
    await tester.pumpAndSettle();
    expect(native.settings.whatsAppTemplate, 'New WhatsApp text');
    expect(find.text('Messages saved.'), findsOneWidget);
  });

  testWidgets('test SMS asks for a number, confirms, and shows the result', (
    tester,
  ) async {
    await openMessages(tester);
    await tester.enterText(_field('SMS message'), 'Unsaved {business_name}');
    await tester.ensureVisible(find.text('Send test SMS'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send test SMS'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a mobile number.'), findsOneWidget);

    await tester.enterText(_field('Phone number'), '98123 45678');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(
      find.text('Send the SMS to 98123 45678? It uses your SIM plan.'),
      findsOneWidget,
    );
    expect(native.testSms, isEmpty);

    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    expect(native.testSms.single, ('98123 45678', 'Unsaved {business_name}'));
    expect(find.text('Test SMS sent.'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Test SMS sent.'), findsNothing);
  });

  testWidgets('a failed test SMS says why', (tester) async {
    native.testSmsResult = TestSmsResult(
      status: TestSmsStatus.failed,
      failure: SmsFailure.noBalanceOrRejected,
    );
    await openMessages(tester);
    await tester.ensureVisible(find.text('Send test SMS'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send test SMS'));
    await tester.pumpAndSettle();
    await tester.enterText(_field('Phone number'), '9812345678');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Test SMS not sent. No SMS balance, or the operator refused it.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a missing business name is pointed out', (tester) async {
    native.settings = testSettings(businessName: '');
    await openMessages(tester);
    expect(
      find.text('Your business name is not set. Add it in Settings.'),
      findsOneWidget,
    );
  });
}
