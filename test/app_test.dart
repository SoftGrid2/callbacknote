import 'package:callback_note/core/platform/native_api.g.dart';
import 'package:callback_note/features/history/day_groups.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_native.dart';

const tabs = ['Home', 'History', 'Messages', 'Settings'];

Future<void> openTab(WidgetTester tester, String name) async {
  final navigation = find.byWidgetPredicate(
    (widget) => widget is NavigationBar || widget is NavigationRail,
  );
  await tester.tap(
    find.descendant(of: navigation, matching: find.text(name)).last,
  );
  await tester.pumpAndSettle();
}

void main() {
  late FakeNative native;
  setUp(() => native = FakeNative());

  testWidgets('home shows the empty state and the off status', (tester) async {
    await pumpApp(tester, native);
    expect(find.text('Off. No messages will be sent.'), findsOneWidget);
    expect(find.textContaining('No unanswered calls yet.'), findsOneWidget);
  });

  testWidgets('the main switch turns the automation on and off', (
    tester,
  ) async {
    await pumpApp(tester, native);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(native.settings.automationEnabled, isTrue);
    expect(
      find.text('Running. Unanswered calls will get an SMS.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Automatic messages'));
    await tester.pumpAndSettle();
    expect(native.settings.automationEnabled, isFalse);
    expect(find.text('Off. No messages will be sent.'), findsOneWidget);
  });

  testWidgets('the switch stays off and explains what is missing', (
    tester,
  ) async {
    native.settings = testSettings(businessName: '');
    await pumpApp(tester, native);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(native.settings.automationEnabled, isFalse);
    expect(
      find.text('Add your business name in Settings first.'),
      findsOneWidget,
    );

    native.settings = testSettings();
    native.permissions[AppPermission.sms] = PermissionStatus.denied;
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(native.settings.automationEnabled, isFalse);
    // Opens the permissions screen, where the missing access can be allowed.
    expect(find.text('To send the message from your SIM.'), findsOneWidget);
  });

  testWidgets('home updates live when a record is added', (tester) async {
    await pumpApp(tester, native);
    native.records = [testRecord(1, name: 'Asha Kulkarni')];
    native.stats = TodayStats(unansweredCalls: 7, smsSent: 1, chatsOpened: 0);
    native.changes.add(DataChange.records);
    await tester.pumpAndSettle();
    expect(find.text('Asha Kulkarni'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
  });

  testWidgets('a failed load can be tried again', (tester) async {
    native.failRecords = true;
    await pumpApp(tester, native);
    await openTab(tester, 'History');
    expect(find.text('This could not be loaded.'), findsOneWidget);
    native.failRecords = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No unanswered calls yet.'), findsOneWidget);
  });

  testWidgets('messages are saved, and an empty one is refused', (
    tester,
  ) async {
    await pumpApp(tester, native);
    await openTab(tester, 'Messages');
    await tester.enterText(find.byType(TextFormField).first, '  ');
    await tester.pump();
    await tester.ensureVisible(find.text('Save messages'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save messages'));
    await tester.pumpAndSettle();
    expect(find.text('Write a message first.'), findsOneWidget);
    expect(native.settings.smsTemplate, 'SMS text');

    await tester.enterText(find.byType(TextFormField).first, 'New text');
    await tester.pump();
    await tester.ensureVisible(find.text('Save messages'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save messages'));
    await tester.pumpAndSettle();
    expect(native.settings.smsTemplate, 'New text');
    expect(find.text('Messages saved.'), findsOneWidget);
  });

  testWidgets('choosing the dark theme applies it', (tester) async {
    await pumpApp(tester, native);
    await openTab(tester, 'Settings');
    await tester.ensureVisible(find.text('Theme'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Theme'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    final context = tester.element(find.text('Theme'));
    expect(Theme.of(context).brightness, Brightness.dark);
  });

  for (final size in const [
    Size(320, 568),
    Size(412, 892),
    Size(740, 360),
    Size(840, 1180),
  ]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('no overflow at ${size.width}x${size.height}, text x$scale', (
        tester,
      ) async {
        native
          ..settings = testSettings(
            businessName: 'Shri Ganesh Automobiles and Spare Parts',
          )
          ..stats = TodayStats(
            unansweredCalls: 128,
            smsSent: 90,
            chatsOpened: 41,
          )
          ..records = [
            testRecord(1, name: 'Raghunath Venkatanarasimharajuvaripeta'),
            testRecord(2, sms: SmsStatus.failed),
            testRecord(
              3,
              sms: SmsStatus.skipped,
              whatsApp: WhatsAppStatus.skipped,
              skip: SkipReason.notCustomer,
            ),
          ];
        await pumpApp(tester, native, size: size, textScale: scale);
        for (final tab in tabs) {
          await openTab(tester, tab);
          expect(tester.takeException(), isNull, reason: tab);
        }
        expect(
          find.byType(NavigationRail),
          size.width >= 600 ? findsOneWidget : findsNothing,
        );
        await tester.ensureVisible(find.text('Theme'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Theme'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'theme sheet');
        expect(find.byType(RadioListTile<AppThemeMode>), findsNWidgets(3));
      });
    }
  }

  testWidgets('controls meet the touch, label and contrast guidelines', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    native.records = [testRecord(1), testRecord(2, sms: SmsStatus.failed)];
    for (final mode in [AppThemeMode.light, AppThemeMode.dark]) {
      native.settings = testSettings(themeMode: mode);
      await pumpApp(tester, native);
      for (final tab in tabs) {
        await openTab(tester, tab);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
    }
    semantics.dispose();
  });

  test('records are grouped by calendar day', () {
    final groups = groupByDay([
      testRecord(3, time: DateTime(2026, 3, 2, 0, 5)),
      testRecord(2, time: DateTime(2026, 3, 1, 23, 55)),
      testRecord(1, time: DateTime(2026, 3, 1, 9)),
    ]);
    expect(groups.map((g) => g.day), [
      DateTime(2026, 3, 2),
      DateTime(2026, 3, 1),
    ]);
    expect(groups.last.records.map((r) => r.id), [2, 1]);
    expect(daysBetween(DateTime(2026, 2, 28, 23), DateTime(2026, 3, 1)), 1);
  });
}
