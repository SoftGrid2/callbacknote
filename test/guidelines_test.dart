import 'package:callback_note/core/platform/native_api.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_test.dart' show openTab;
import 'fake_native.dart';

Future<void> _checkGuidelines(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

void main() {
  for (final mode in [AppThemeMode.light, AppThemeMode.dark]) {
    testWidgets('Phase 4 screens meet the guidelines, ${mode.name}', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final native = FakeNative()
        ..settings = testSettings(themeMode: mode)
        ..records = [
          testRecord(
            1,
            name: 'Ravi',
            sms: SmsStatus.failed,
            failure: SmsFailure.noSignal,
          ),
        ];
      native.numbers[NumberList.blocked]!.add(
        ListedNumber(number: '+919812345678', label: 'Spam', addedAtMillis: 1),
      );
      await pumpApp(tester, native);

      await openTab(tester, 'History');
      await tester.tap(find.text('Ravi'));
      await tester.pumpAndSettle();
      await _checkGuidelines(tester);
      Navigator.of(tester.element(find.byType(BottomSheet))).pop();
      await tester.pumpAndSettle();

      await openTab(tester, 'Settings');
      await tester.ensureVisible(find.text('Blocked and customer numbers'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Blocked and customer numbers'));
      await tester.pumpAndSettle();
      await _checkGuidelines(tester);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('How it works'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('How it works'));
      await tester.pumpAndSettle();
      await _checkGuidelines(tester);
      semantics.dispose();
    });
  }

  for (final size in const [Size(320, 568), Size(840, 1180)]) {
    testWidgets('Numbers and details fit at ${size.width} with 200% text', (
      tester,
    ) async {
      final native = FakeNative()
        ..records = [
          testRecord(
            1,
            name: 'Shri Ganesh Automobiles and Spare Parts',
            sms: SmsStatus.failed,
            failure: SmsFailure.blockedByAndroid,
          ),
        ];
      native.numbers[NumberList.customers]!.add(
        ListedNumber(
          number: '+919812345678',
          label: 'Shri Ganesh Automobiles and Spare Parts',
          addedAtMillis: 1,
        ),
      );
      await pumpApp(tester, native, size: size, textScale: 2);
      await openTab(tester, 'History');
      await tester.ensureVisible(
        find.text('Shri Ganesh Automobiles and Spare Parts').last,
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.text('Shri Ganesh Automobiles and Spare Parts').last,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'details');
      if (size.width < 840) {
        Navigator.of(tester.element(find.byType(BottomSheet))).pop();
        await tester.pumpAndSettle();
      } else {
        // Wide screens show the details next to the list.
        expect(find.byType(BottomSheet), findsNothing);
        expect(find.text('Send SMS again'), findsOneWidget);
      }

      await openTab(tester, 'Settings');
      await tester.ensureVisible(find.text('Blocked and customer numbers'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Blocked and customer numbers'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Customers'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'numbers');
      await tester.ensureVisible(find.text('Add number'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add number'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'add dialog');
    });
  }
}
