import 'package:callback_note/core/platform/native_api.g.dart';
import 'package:callback_note/features/history/record_details.dart';
import 'package:callback_note/features/history/record_tile.dart';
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
      ];
  });

  testWidgets('from 840 dp History shows the list and details side by side', (
    tester,
  ) async {
    await pumpApp(tester, native, size: const Size(1280, 800));
    await openTab(tester, 'History');
    expect(find.text('Choose a call to see its details.'), findsOneWidget);

    await tester.tap(find.text('Ravi Shinde'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byType(RecordDetails), findsOneWidget);
    expect(find.text('No mobile signal.'), findsOneWidget);
    final tile = tester.widget<RecordTile>(
      find.ancestor(
        of: find.text('Ravi Shinde').first,
        matching: find.byType(RecordTile),
      ),
    );
    expect(tile.selected, isTrue);

    await tester.tap(find.text('Asha Kulkarni'));
    await tester.pumpAndSettle();
    expect(find.text('No mobile signal.'), findsNothing);
    expect(find.text('Add to blocked list'), findsOneWidget);
  });

  testWidgets('below 840 dp the details open in a sheet', (tester) async {
    await pumpApp(tester, native, size: const Size(800, 1280));
    await openTab(tester, 'History');
    expect(find.text('Choose a call to see its details.'), findsNothing);
    await tester.tap(find.text('Ravi Shinde'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
  });

  testWidgets('a call on Home opens next to the History list on tablets', (
    tester,
  ) async {
    await pumpApp(tester, native, size: const Size(1280, 800));
    await tester.tap(find.text('Ravi Shinde'));
    await tester.pumpAndSettle();
    expect(find.text('No mobile signal.'), findsOneWidget);
    expect(find.text('Show older calls'), findsNothing);
    expect(find.text('Choose a call to see its details.'), findsNothing);
  });

  testWidgets('clearing history clears the details', (tester) async {
    await pumpApp(tester, native, size: const Size(1280, 800));
    await openTab(tester, 'History');
    await tester.tap(find.text('Ravi Shinde'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear history'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a call to see its details.'), findsOneWidget);
  });

  testWidgets('with animations off, sheets open without animating', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpApp(tester, native);
    await openTab(tester, 'History');
    await tester.tap(find.text('Ravi Shinde'));
    // One frame is enough: there is no animation.
    await tester.pump();
    await tester.pump();
    final first = tester.getTopLeft(find.byType(BottomSheet));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byType(BottomSheet)), first);
  });
}
