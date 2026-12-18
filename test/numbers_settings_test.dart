import 'package:callback_note/core/platform/native_api.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_test.dart' show openTab;
import 'fake_native.dart';

void main() {
  late FakeNative native;

  setUp(() => native = FakeNative());

  Future<void> openSettings(WidgetTester tester) async {
    await pumpApp(tester, native);
    await openTab(tester, 'Settings');
  }

  Future<void> tapRow(WidgetTester tester, String title) async {
    await tester.ensureVisible(find.text(title));
    await tester.pumpAndSettle();
    await tester.tap(find.text(title));
    await tester.pumpAndSettle();
  }

  Finder dialogField(int index) => find
      .descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(EditableText),
      )
      .at(index);

  group('Numbers', () {
    Future<void> openNumbers(WidgetTester tester) async {
      await openSettings(tester);
      await tapRow(tester, 'Blocked and customer numbers');
    }

    testWidgets('adds a valid number and refuses bad ones', (tester) async {
      await openNumbers(tester);
      expect(
        find.text('No blocked numbers. Add one to stop messages to it.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Add number'));
      await tester.pumpAndSettle();
      expect(
        find.text('Numbers without a country code are read as India numbers.'),
        findsOneWidget,
      );
      await tester.enterText(dialogField(0), '98123');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('This is not a valid phone number.'), findsOneWidget);

      await tester.enterText(dialogField(0), '98123 45678');
      await tester.enterText(dialogField(1), 'Spam caller');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Spam caller'), findsOneWidget);
      expect(find.text('+919812345678'), findsOneWidget);

      await tester.tap(find.text('Add number'));
      await tester.pumpAndSettle();
      await tester.enterText(dialogField(0), '+91 98123-45678');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('This number is already in the list.'), findsOneWidget);
    });

    testWidgets('removing shows Undo, which puts it back', (tester) async {
      native.numbers[NumberList.blocked]!.add(
        ListedNumber(number: '+919812345678', label: 'Spam', addedAtMillis: 1),
      );
      await openNumbers(tester);
      await tester.tap(find.byTooltip('Remove Spam'));
      await tester.pumpAndSettle();
      expect(find.text('Spam'), findsNothing);
      expect(native.numbers[NumberList.blocked], isEmpty);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(find.text('Spam'), findsOneWidget);
      expect(native.numbers[NumberList.blocked], hasLength(1));
    });

    testWidgets('customers are a separate list, with search', (tester) async {
      native.numbers[NumberList.customers]!.addAll([
        ListedNumber(number: '+919812345678', label: 'Asha', addedAtMillis: 2),
        ListedNumber(number: '+919922001100', label: 'Ravi', addedAtMillis: 1),
      ]);
      await openNumbers(tester);
      await tester.tap(find.text('Customers'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('so this list is not used now'),
        findsOneWidget,
      );
      expect(find.text('Asha'), findsOneWidget);

      await tester.enterText(find.byType(TextField).last, '2200');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.text('Asha'), findsNothing);
      expect(find.text('Ravi'), findsOneWidget);
    });
  });

  group('Settings', () {
    testWidgets('SMS or WhatsApp must stay on while running', (tester) async {
      native.settings = testSettings(
        automationEnabled: true,
        whatsAppEnabled: false,
      );
      await openSettings(tester);
      await tester.tap(find.text('Send SMS'));
      await tester.pumpAndSettle();
      expect(native.settings.smsEnabled, isTrue);
      expect(
        find.text(
          'Keep SMS or WhatsApp on, or turn off automatic messages on Home first.',
        ),
        findsOneWidget,
      );

      native.settings = testSettings(whatsAppEnabled: false);
      await openSettings(tester);
      await tester.tap(find.text('Send SMS'));
      await tester.pumpAndSettle();
      expect(native.settings.smsEnabled, isFalse);
    });

    testWidgets('SIM choice shows the SIM names', (tester) async {
      native.sims = [
        SimCard(slot: 0, name: 'Jio'),
        SimCard(slot: 1, name: 'Airtel'),
      ];
      await openSettings(tester);
      await tapRow(tester, 'SIM for SMS');
      expect(find.text('SIM 1: Jio'), findsOneWidget);
      await tester.tap(find.text('SIM 2: Airtel'));
      await tester.pumpAndSettle();
      expect(native.settings.simChoice, SimChoice.sim2);
      expect(find.text('SIM 2: Airtel'), findsOneWidget);
    });

    testWidgets('a missing WhatsApp is noted, and SMS still works', (
      tester,
    ) async {
      native.installedWhatsApp = [WhatsAppApp.whatsappBusiness];
      await openSettings(tester);
      expect(
        find.text('WhatsApp is not installed. SMS still works.'),
        findsOneWidget,
      );
      await tapRow(tester, 'WhatsApp app');
      expect(find.text('Not installed'), findsOneWidget);
      await tester.tap(find.text('WhatsApp Business'));
      await tester.pumpAndSettle();
      expect(native.settings.whatsAppApp, WhatsAppApp.whatsappBusiness);
      expect(find.textContaining('is not installed'), findsNothing);
    });

    testWidgets('opening WhatsApp by itself needs the overlay permission', (
      tester,
    ) async {
      native.permissions[AppPermission.overlay] = PermissionStatus.denied;
      await openSettings(tester);
      await tapRow(tester, 'Open WhatsApp by itself');
      expect(native.settings.openWhatsAppAutomatically, isTrue);
      expect(find.text('Needs Display over other apps.'), findsOneWidget);
      await tester.ensureVisible(find.text('Turn on'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Turn on'));
      await tester.pumpAndSettle();
      expect(native.openedPages, [SystemPage.overlay]);
    });

    testWidgets('sending mode, limit and country can be changed', (
      tester,
    ) async {
      await openSettings(tester);
      await tapRow(tester, 'Who gets messages');
      await tester.tap(find.text('Only my customers'));
      await tester.pumpAndSettle();
      expect(native.settings.sendingMode, SendingMode.onlyCustomers);

      await tapRow(tester, 'Daily SMS limit');
      await tester.enterText(dialogField(0), '150');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(native.settings.dailySmsLimit, 150);
      expect(find.text('150 SMS a day'), findsOneWidget);

      expect(find.text('India (+91)'), findsOneWidget);
      await tapRow(tester, 'Default country');
      await tester.enterText(find.byType(TextField).last, '977');
      await tester.pumpAndSettle();
      expect(find.text('India'), findsNothing);
      await tester.tap(find.text('Nepal'));
      await tester.pumpAndSettle();
      expect(native.settings.defaultCountry, 'NP');
      expect(find.text('Nepal (+977)'), findsOneWidget);
    });

    testWidgets('battery and permission status are shown', (tester) async {
      native
        ..batteryUnrestricted = false
        ..permissions[AppPermission.sms] = PermissionStatus.denied;
      await openSettings(tester);
      await tester.ensureVisible(find.text('Battery'));
      await tester.pumpAndSettle();
      expect(
        find.text('Android may stop the app in the background. Tap to change.'),
        findsOneWidget,
      );
      expect(find.text('Some access is missing. Tap to fix.'), findsOneWidget);
      await tester.tap(find.text('Battery'));
      await tester.pumpAndSettle();
      expect(native.openedPages, [BatteryPage.autostart]);
    });

    testWidgets('How it works lists the known limits', (tester) async {
      await openSettings(tester);
      await tapRow(tester, 'How it works');
      expect(
        find.text(
          'WhatsApp messages need you to press Send. The app never sends them by itself.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('force-stop'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('How it works'), findsOneWidget);
    });
  });
}
