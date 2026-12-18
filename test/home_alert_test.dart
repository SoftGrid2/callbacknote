import 'package:callback_note/core/platform/native_api.g.dart';
import 'package:callback_note/core/widgets/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_native.dart';

final _warningIcon = find.byWidgetPredicate(
  (widget) => widget is AppIcon && widget.icon == AppIcons.warning,
);

void main() {
  late FakeNative native;
  setUp(() => native = FakeNative());

  testWidgets('a missing permission shows one alert that opens the fix', (
    tester,
  ) async {
    native
      ..permissions[AppPermission.callLog] = PermissionStatus.permanentlyDenied
      ..permissions[AppPermission.sms] = PermissionStatus.denied;
    await pumpApp(tester, native);
    expect(
      find.text('Call log access is off. Unanswered calls cannot be found.'),
      findsOneWidget,
    );
    expect(_warningIcon, findsOneWidget);
    // Only the first problem is shown.
    expect(find.text('SMS access is off. No SMS can be sent.'), findsNothing);

    await tester.tap(find.text('Fix this'));
    await tester.pumpAndSettle();
    expect(find.text('Allow access'), findsWidgets);
    expect(find.text('Blocked. Allow it in Android settings.'), findsOneWidget);
  });

  testWidgets('no alert when everything is fine', (tester) async {
    native.settings = testSettings(automationEnabled: true);
    await pumpApp(tester, native);
    expect(find.text('Fix this'), findsNothing);
    expect(_warningIcon, findsNothing);
  });

  testWidgets('the SMS limit alert lets the limit be raised', (tester) async {
    native
      ..settings = testSettings(automationEnabled: true)
      ..smsPartsUsedToday = 90;
    await pumpApp(tester, native);
    expect(
      find.text(
        'Daily SMS limit reached (90 of 90). SMS starts again tomorrow.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Change limit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '0');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a number from 1 to 1000.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '100');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(native.settings.dailySmsLimit, 100);
    expect(find.text('Change limit'), findsNothing);
  });

  testWidgets('no SIM and blocked notifications open their pages', (
    tester,
  ) async {
    native
      ..settings = testSettings(automationEnabled: true)
      ..noSim = true;
    await pumpApp(tester, native);
    await tester.tap(find.text('Open SIM settings'));
    await tester.pumpAndSettle();
    expect(native.openedPages, [SystemPage.simSettings]);

    native
      ..noSim = false
      ..permissions[AppPermission.notifications] = PermissionStatus.denied;
    native.changes.add(DataChange.settings);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Turn on notifications'));
    await tester.pumpAndSettle();
    expect(native.openedPages.last, SystemPage.notifications);
  });
}
