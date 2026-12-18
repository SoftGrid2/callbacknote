import 'package:callback_note/core/platform/native_api.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_native.dart';

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.pumpAndSettle();
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

void main() {
  late FakeNative native;
  setUp(() {
    native = FakeNative()
      ..settings = testSettings(businessName: '', onboardingCompleted: false)
      ..denyAll();
  });

  testWidgets('first run goes through every step and ends on Home, still off', (
    tester,
  ) async {
    native.brand = PhoneBrand.vivo;
    await pumpApp(tester, native);
    expect(find.text('Step 1 of 4'), findsOneWidget);
    await tapText(tester, 'Get started');

    expect(find.text('Step 2 of 4'), findsOneWidget);
    expect(
      find.text('To check if the customer answered your call.'),
      findsOneWidget,
    );
    await tapText(tester, 'Allow access');
    expect(find.text('Allowed'), findsNWidgets(4));
    await tapText(tester, 'Continue');

    expect(find.text('Step 3 of 4'), findsOneWidget);
    expect(find.textContaining('Background power consumption'), findsOneWidget);
    await tapText(tester, 'Open battery settings');
    expect(native.openedPages, [BatteryPage.autostart]);
    await tapText(tester, 'Continue');

    expect(find.text('Step 4 of 4'), findsOneWidget);
    await tapText(tester, 'Save and finish');
    expect(find.text('Enter your business name.'), findsOneWidget);
    expect(native.settings.onboardingCompleted, isFalse);

    await tester.enterText(find.byType(TextFormField).first, 'Patil Motors');
    await tapText(tester, 'Save and finish');
    expect(native.settings.onboardingCompleted, isTrue);
    expect(native.settings.businessName, 'Patil Motors');
    expect(native.settings.automationEnabled, isFalse);
    expect(find.text('Off. No messages will be sent.'), findsOneWidget);
  });

  testWidgets('other brands skip the battery step', (tester) async {
    await pumpApp(tester, native);
    await tapText(tester, 'Get started');
    expect(find.text('Step 2 of 3'), findsOneWidget);
    await tapText(tester, 'Not now');
    expect(find.text('Step 3 of 3'), findsOneWidget);
    expect(find.text('Check your message'), findsOneWidget);
  });

  testWidgets('blocked permissions point to the right settings page', (
    tester,
  ) async {
    native
      ..answer = PermissionStatus.permanentlyDenied
      ..permissions[AppPermission.sms] = PermissionStatus.restricted
      ..permissions[AppPermission.callLog] = PermissionStatus.restricted;
    await pumpApp(tester, native);
    await tapText(tester, 'Get started');
    await tapText(tester, 'Allow access');

    expect(
      find.text('Blocked. Allow it in Android settings.'),
      findsNWidgets(2),
    );
    expect(
      find.text('Blocked by Android. Follow the steps below.'),
      findsNWidgets(2),
    );
    expect(find.text('Allow restricted settings'), findsOneWidget);

    await tapText(tester, 'Open app info');
    expect(native.openedPages.last, SystemPage.appInfo);
    await tester.tap(find.bySemanticsLabel('Notifications: Open settings'));
    await tester.pumpAndSettle();
    expect(native.openedPages.last, SystemPage.notifications);
    await tapText(tester, 'Turn on');
    expect(native.openedPages.last, SystemPage.overlay);
  });

  for (final size in const [Size(320, 568), Size(740, 360), Size(840, 1180)]) {
    testWidgets(
      'onboarding fits at ${size.width}x${size.height} with 200% text',
      (tester) async {
        native
          ..brand = PhoneBrand.xiaomi
          ..answer = PermissionStatus.restricted;
        await pumpApp(tester, native, size: size, textScale: 2);
        expect(tester.takeException(), isNull);
        await tapText(tester, 'Get started');
        await tapText(tester, 'Allow access');
        expect(find.text('Allow restricted settings'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tapText(tester, 'Not now');
        expect(tester.takeException(), isNull);
        await tapText(tester, 'Not now');
        await tester.showKeyboard(find.byType(TextFormField).first);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('onboarding meets the touch, label and contrast guidelines', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    for (final mode in [AppThemeMode.light, AppThemeMode.dark]) {
      native = FakeNative()
        ..settings = testSettings(
          businessName: '',
          onboardingCompleted: false,
          themeMode: mode,
        )
        ..brand = PhoneBrand.oppo
        ..denyAll()
        ..answer = PermissionStatus.restricted;
      await pumpApp(tester, native);
      Future<void> check() async {
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }

      await check();
      await tapText(tester, 'Get started');
      await tapText(tester, 'Allow access');
      await check();
      await tapText(tester, 'Not now');
      await check();
      await tapText(tester, 'Not now');
      await check();
    }
    semantics.dispose();
  });
}
