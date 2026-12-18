import 'dart:async';

import 'package:callback_note/core/widgets/app_icon.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Layout tests need the real font, because the test font is much wider.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  WidgetController.hitTestWarningShouldBeFatal = true;
  final mukta = FontLoader('Mukta');
  for (final weight in ['Regular', 'Medium', 'SemiBold']) {
    mukta.addFont(rootBundle.load('assets/fonts/Mukta-$weight.ttf'));
  }
  await mukta.load();
  await AppIconCache.load();
  await testMain();
}
