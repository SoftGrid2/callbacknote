import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/platform/providers.dart';
import 'core/widgets/app_icon.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Mukta',
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
    yield LicenseEntryWithLineBreaks([
      'Lucide icons',
    ], await rootBundle.loadString('assets/icons/LICENSE.txt'));
  });

  // Bundled with the app, so this cannot fail unless the build is broken.
  await AppIconCache.load();

  // Screens have their own "Try again" button.
  final container = ProviderContainer(retry: (_, _) => null);
  // The splash stays until the theme and name are known, so nothing flashes.
  try {
    await Future.wait([
      container.read(settingsProvider.future),
      container.read(appInfoProvider.future),
    ]);
  } on Exception catch (error) {
    // The screens show the error with a retry button.
    debugPrint('Startup data could not be read: $error');
  }
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const CallBackNoteApp(),
    ),
  );
}
