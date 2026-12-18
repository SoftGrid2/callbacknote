# CallBack Note

An Android app for small businesses. When you call a customer and they do not answer, CallBack Note
sends them an SMS from your own SIM, then shows a notification that opens WhatsApp with the same
message already typed. You press Send in WhatsApp yourself.

- Android only, Android 8.0 (API 26) or newer.
- The UI is Flutter. Everything that has to work in the background (call detection, rules, SMS,
  notifications, WhatsApp opening) is Kotlin and runs even when the app is closed.
- No server, no account, no Firebase, no ads, no analytics. The release app has no INTERNET
  permission. All data stays on the phone.
- No WhatsApp Business API, no SMS gateway, no paid service. SMS uses the SIM's own plan.
- No Accessibility Service. The app never presses Send in WhatsApp, because automated sending can
  get the number banned.

## Contents

1. [Setup](#setup)
2. [Build and run](#build-and-run)
3. [Release build and signing](#release-build-and-signing)
4. [Permissions](#permissions)
5. [Google Play](#google-play)
6. [Tests](#tests)
7. [Manual test list](#manual-test-list)
8. [How the automation works](#how-the-automation-works)
9. [Where to change things](#where-to-change-things)

## Setup

You need:

- Flutter 3.38.7 (Dart 3.10.7). Newer 3.x versions should work but were not tried.
- Android SDK with platform 36 and build tools. Android Studio installs both.
- JDK 17 or newer for Gradle. The JDK that comes with Android Studio (21) works; point
  `JAVA_HOME` at it if `java` is not on your PATH, for example
  `C:\Program Files\Android\Android Studio\jbr` on Windows.

Then, in the project folder:

```
flutter pub get
flutter doctor
```

`flutter doctor` should show no problems under "Android toolchain".

## Build and run

Connect a phone with USB debugging on (Settings > About phone > tap Build number seven times, then
Developer options > USB debugging), then:

```
flutter run
```

Debug builds include the INTERNET permission. Flutter needs it for hot reload. Release builds
remove it (see below).

The emulator can place calls and send SMS to itself, but a real phone with a SIM is the only true
test. See the [manual test list](#manual-test-list).

Logs use the tag `CallBackNote` and never contain phone numbers or message text:

```
adb logcat -s CallBackNote
```

## Release build and signing

Release builds are signed with your own upload key. The key and its passwords are read from
`android/key.properties`. That file, and every `.jks` and `.keystore` file, is listed in
`.gitignore` and must never be committed. If `key.properties` is missing, the release build stops
with a message instead of quietly signing with the debug key.

### 1. Create a key (once)

Keep the key file outside the project folder.

```
keytool -genkeypair -v -keystore C:\keys\callbacknote-upload.jks -storetype PKCS12 ^
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

On macOS or Linux, use `~/keys/callbacknote-upload.jks` and `\` instead of `^`. `keytool` is in
the JDK's `bin` folder. It asks for a password and your name or company.

Back the key file and the password up somewhere safe, away from this computer. If you lose them you
cannot update the app on phones that already have it installed outside Google Play. If you
use Google Play App Signing, Google can reset a lost upload key.

### 2. Create `android/key.properties`

```
storePassword=your-key-password
keyPassword=your-key-password
keyAlias=upload
storeFile=C:/keys/callbacknote-upload.jks
```

Use forward slashes in `storeFile`, even on Windows. A relative path is read from the `android`
folder. For a PKCS12 key both passwords are the same.

### 3. Build

For Google Play (an App Bundle):

```
flutter build appbundle --release
```

Output: `build/app/outputs/bundle/release/app-release.aab`

For installing directly on phones (APKs):

```
flutter build apk --release --split-per-abi
```

Output: `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` (almost all current phones),
`app-armeabi-v7a-release.apk` (old 32-bit phones) and `app-x86_64-release.apk` (emulators).
Without `--split-per-abi` you get one larger `app-release.apk` that works on all of them.

Check the signature:

```
apksigner verify --print-certs build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

`apksigner` is in the Android SDK's `build-tools/<version>` folder.

### No INTERNET permission in release

Two things keep the release app offline:

- `android/app/src/release/AndroidManifest.xml` removes INTERNET, even if a library asks for it.
- The Gradle task `checkReleaseNoInternet` reads the final merged release manifest and stops the
  build if INTERNET is still in it. It runs before every release APK and App Bundle.

### Version number

Change `version:` in `pubspec.yaml`. `1.0.1+2` means version name 1.0.1, version code 2. Every
upload to Google Play needs a higher version code.

## Permissions

| Permission | Why | When it is asked |
|---|---|---|
| Phone (READ_PHONE_STATE) | To notice when a call ends. | Setup |
| Call logs (READ_CALL_LOG) | To see if the outgoing call was answered (a call with 0 seconds of talk time was not answered) and which SIM it used. | Setup |
| SMS (SEND_SMS) | To send the SMS from your SIM. The app cannot read your messages. | Setup |
| Notifications (POST_NOTIFICATIONS) | For the WhatsApp reminder and problem alerts. Android 13 and newer. | Setup |
| Display over other apps (SYSTEM_ALERT_WINDOW) | Optional. Only for "Open WhatsApp by itself". Android does not allow an app in the background to open another app without it. | Settings, when you turn that option on |
| Battery: Unrestricted | Optional but recommended. Some phones (Xiaomi, Realme, Oppo, Vivo, Samsung and others) stop background work to save battery. | Setup, and the Settings page shows the status |
| FOREGROUND_SERVICE | Granted automatically. On Android 11 and older, urgent background work runs as a short foreground service. | Never asked |
| RECEIVE_BOOT_COMPLETED, WAKE_LOCK, ACCESS_NETWORK_STATE | Granted automatically. The WorkManager library adds them so queued work survives a restart. ACCESS_NETWORK_STATE only reads whether a network exists. It cannot use the internet. | Never asked |

If you install the APK directly (not from Google Play) on Android 13 or newer, Android may block the
SMS and Call log permissions as "restricted settings". The setup screen detects this and shows the
steps: App info > three-dot menu > Allow restricted settings, then grant the permissions.

If a permission is removed later, the automation stops without crashing, and Home shows which
permission is missing with a button that opens the right settings page.

## Google Play

SMS and Call Log are restricted permissions on Google Play. An app that uses them has to fill in
the Permissions Declaration Form in Play Console, and Google must approve it before the app can be
published. Google mostly approves these permissions for default SMS or phone apps and a short list
of exceptions. **Google may refuse CallBack Note**, and it can also remove an approved app if the
policy changes. Read Google Play's "Use of SMS or Call Log permission groups" policy before you pay
for anything or plan a launch around Google Play.

If Google refuses, the app still works when installed directly from the APK file (see
[Release build](#release-build-and-signing)). Phones may then show a Play Protect warning while
installing, and Android 13+ needs the "Allow restricted settings" step described above.

Google Play also needs a 512 x 512 px app icon and a privacy policy URL. The icon can be exported
from Android Studio (File > New > Image Asset) using
`android/app/src/main/res/drawable/ic_launcher_foreground.xml` on the colour `#0F4C5C`. The privacy
policy can truthfully say that the app collects no data and sends nothing to any server. The SMS
goes from the user's own SIM to the customer.

## Tests

```
flutter analyze
flutter test
cd android && ./gradlew :app:testDebugUnitTest
```

The Kotlin tests use Robolectric and need no phone or emulator.

Kotlin unit tests (`android/app/src/test`) cover:

- the unanswered call rule (outgoing and 0 seconds), answered and incoming calls
- number conversion to +91 format, landlines, toll-free, short and emergency numbers
- one message per number per day, and duplicate broadcasts for the same call
- the daily SMS limit, which counts SMS parts
- blocked numbers, and customer-only mode
- multi-part SMS that count as sent only when every part is sent, with failure reasons
- Send again, test SMS, first-time turn-on ignoring old calls, the database upgrade, settings,
  permission states and phone brand battery pages

Flutter tests (`test/`) cover:

- the main switch, including staying off and explaining what is missing
- the SMS counter for English (160/153) and Marathi, Hindi or emoji (70/67)
- the missing permission alert on Home
- every screen at 320, 412 and 840 dp wide with 100% and 200% text, without overflow
- 48 dp touch targets, labels and 4.5:1 text contrast, in light and dark themes
- History, Messages, Numbers and Settings behaviour, CSV export, the tablet two-pane layout and
  turning animations off

## Manual test list

Do these on a real phone with a SIM, using the release build. You need a second phone (or a friend)
to call. Turn the automation on in the app first, set the business name, and keep WhatsApp
installed. For each test, check the result in History.

| # | Test | Expected result |
|---|---|---|
| 1 | Close the app (swipe it away from recent apps). Call the second phone and let it ring until it stops, or have it rejected. | One SMS arrives on the second phone, and the WhatsApp notification appears. Tapping it opens WhatsApp with the message typed. Nothing is sent until you press Send. |
| 2 | Call the second phone and have it answered, even for a few seconds. | Nothing is sent. Nothing new in History. |
| 3 | Receive a call from the second phone, once answered and once missed. | Nothing is sent. |
| 4 | Call the same number again the same day and let it go unanswered. | No second SMS. History shows "Skipped: already messaged today". |
| 5 | Add the second phone to Blocked numbers, then call it unanswered. | Nothing is sent. History shows it was skipped as blocked. |
| 6 | Dual SIM phone: in Settings > SIM for SMS choose "Same SIM as the call", call from SIM 1, then from SIM 2 (use a new number or wait a day). Then choose SIM 2 and call from SIM 1. | The SMS goes from the SIM that was chosen. The second phone shows which number it came from. |
| 7 | Turn off mobile data and Wi-Fi, then make an unanswered call. | The SMS still goes. WhatsApp opens but cannot send until the internet is back. |
| 8 | Make an unanswered call, then turn on airplane mode straight after hanging up. | History shows the SMS as failed with a reason. After airplane mode is off, "Send SMS again" in the record sends it. |
| 9 | Restart the phone and do not open the app. Make an unanswered call. | The SMS and the notification still come. |
| 10 | In Android settings, remove the Call logs or SMS permission. Make an unanswered call, then open the app. | No crash. Home shows the missing permission and a button that opens the settings page to fix it. |
| 11 | Before turning the automation on for the first time, make a few unanswered calls. Then turn it on. | Those old calls get no message. Only calls after turning it on count. |

Also worth checking:

- "Open WhatsApp by itself" on, with "Display over other apps" allowed: after an unanswered call
  with the phone unlocked, WhatsApp opens by itself. With the phone locked, only the notification
  comes.
- A long message or one in Marathi or Hindi: the counter in Messages matches the number of SMS
  the operator charges.
- Settings > Battery on Xiaomi, Realme, Oppo, Vivo or Samsung: the page that opens is the right
  one for that phone.
- Large text (Settings > Display > Font size at maximum) and dark mode on every screen.

## How the automation works

1. `CallStateReceiver` (in the manifest, so it works with the app closed) hears that a call ended
   and queues `CallWorker` with WorkManager.
2. `CallProcessor` reads new call log entries. An outgoing call with 0 seconds of talk time was not
   answered. This also counts a busy line, a switched-off phone, or a call you cut early.
3. The rules in `rules/Rules.kt` decide what to send. Room keeps one record per call log entry and
   one contact per number per day, so repeated broadcasts never send twice.
4. `AndroidSmsGateway` sends the SMS with `sendMultipartTextMessage`. `SmsSentReceiver` collects
   the result of every part. The SMS counts as sent only when every part is sent.
5. `AndroidWhatsAppGateway` posts the notification. `OpenWhatsAppActivity` opens the chat through
   a `wa.me` link with the text filled in.
6. Because `CallStateReceiver` is declared in the manifest and WorkManager restores its queue,
   this keeps working after a restart without opening the app. If the user force-stops the app,
   Android stops all of this until the app is opened again. Settings > How it works lists the known
   limits for users.

The Flutter UI and Kotlin talk through a Pigeon API (`pigeons/native_api.dart`). After changing it,
run:

```
dart run pigeon --input pigeons/native_api.dart
```

## Where to change things

- App name: `android/app/src/main/res/values/app_config.xml`
- Colours, text styles, spacing, motion: `lib/core/theme/app_theme.dart`
- App icon and splash: `android/app/src/main/res/drawable/ic_launcher_foreground.xml`,
  `splash_logo.xml`, `launch_background.xml` and `values/colors.xml`
- Notification icon: `android/app/src/main/res/drawable/ic_notification.xml`
- UI icons: SVG files from Lucide (ISC licence) in `assets/icons/`, listed in
  `lib/core/widgets/app_icon.dart`. To add one, put the SVG in that folder and add a line to
  `AppIcons`. The icons are decoded once during the splash screen, so they never pop in late.
- Shared UI parts (cards, icon badges, status labels, loaders): `lib/core/widgets/surfaces.dart`
  and `lib/core/widgets/async_states.dart`
- UI text: `lib/l10n/app_en.arb`
- Adding Marathi or Hindi: copy `app_en.arb` to `app_mr.arb` or `app_hi.arb`, translate the values
  (keep the keys and `{placeholders}`), and run `flutter gen-l10n`. Every UI text is already in
  the ARB file, and the SMS counter already handles Devanagari. No translations are included yet.
- Default message (used until the user edits it): `default_message` in
  `android/app/src/main/res/values/strings.xml`
#   c a l l b a c k n o t e  
 