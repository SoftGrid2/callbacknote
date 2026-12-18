import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get navMessages;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @loadError.
  ///
  /// In en, this message translates to:
  /// **'This could not be loaded.'**
  String get loadError;

  /// No description provided for @saveError.
  ///
  /// In en, this message translates to:
  /// **'This could not be saved. Try again.'**
  String get saveError;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @homeRunningSms.
  ///
  /// In en, this message translates to:
  /// **'Running. Unanswered calls will get an SMS.'**
  String get homeRunningSms;

  /// No description provided for @homeRunningWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Running. You will get a WhatsApp reminder after unanswered calls.'**
  String get homeRunningWhatsApp;

  /// No description provided for @homeOff.
  ///
  /// In en, this message translates to:
  /// **'Off. No messages will be sent.'**
  String get homeOff;

  /// No description provided for @homeAutomation.
  ///
  /// In en, this message translates to:
  /// **'Automatic messages'**
  String get homeAutomation;

  /// No description provided for @enableNeedsBusinessName.
  ///
  /// In en, this message translates to:
  /// **'Add your business name in Settings first.'**
  String get enableNeedsBusinessName;

  /// No description provided for @enableNeedsMessage.
  ///
  /// In en, this message translates to:
  /// **'Write your message on the Messages screen first.'**
  String get enableNeedsMessage;

  /// No description provided for @enableNeedsPermission.
  ///
  /// In en, this message translates to:
  /// **'Allow the missing access first.'**
  String get enableNeedsPermission;

  /// No description provided for @homeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get homeToday;

  /// No description provided for @statUnanswered.
  ///
  /// In en, this message translates to:
  /// **'Unanswered calls'**
  String get statUnanswered;

  /// No description provided for @statSmsSent.
  ///
  /// In en, this message translates to:
  /// **'SMS sent'**
  String get statSmsSent;

  /// No description provided for @statChatsOpened.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp chats opened'**
  String get statChatsOpened;

  /// No description provided for @homeLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest calls'**
  String get homeLatest;

  /// No description provided for @homeSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get homeSeeAll;

  /// No description provided for @recordsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No unanswered calls yet. They will appear here after your next call.'**
  String get recordsEmpty;

  /// No description provided for @historyToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get historyToday;

  /// No description provided for @historyYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get historyYesterday;

  /// No description provided for @historyShowOlder.
  ///
  /// In en, this message translates to:
  /// **'Show older calls'**
  String get historyShowOlder;

  /// No description provided for @smsSending.
  ///
  /// In en, this message translates to:
  /// **'Sending SMS'**
  String get smsSending;

  /// No description provided for @smsSent.
  ///
  /// In en, this message translates to:
  /// **'SMS sent'**
  String get smsSent;

  /// No description provided for @smsFailed.
  ///
  /// In en, this message translates to:
  /// **'SMS failed'**
  String get smsFailed;

  /// No description provided for @smsSkipped.
  ///
  /// In en, this message translates to:
  /// **'SMS skipped'**
  String get smsSkipped;

  /// No description provided for @whatsAppNotified.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp not opened yet'**
  String get whatsAppNotified;

  /// No description provided for @whatsAppChatOpened.
  ///
  /// In en, this message translates to:
  /// **'Chat opened'**
  String get whatsAppChatOpened;

  /// No description provided for @whatsAppNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp not installed'**
  String get whatsAppNotInstalled;

  /// No description provided for @whatsAppSkipped.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp skipped'**
  String get whatsAppSkipped;

  /// No description provided for @skipInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Skipped: not a valid number'**
  String get skipInvalidNumber;

  /// No description provided for @skipServiceNumber.
  ///
  /// In en, this message translates to:
  /// **'Skipped: service number'**
  String get skipServiceNumber;

  /// No description provided for @skipLandline.
  ///
  /// In en, this message translates to:
  /// **'Skipped: landline'**
  String get skipLandline;

  /// No description provided for @skipBlocked.
  ///
  /// In en, this message translates to:
  /// **'Skipped: blocked number'**
  String get skipBlocked;

  /// No description provided for @skipNotCustomer.
  ///
  /// In en, this message translates to:
  /// **'Skipped: not in your customer list'**
  String get skipNotCustomer;

  /// No description provided for @skipAlreadyMessaged.
  ///
  /// In en, this message translates to:
  /// **'Skipped: already messaged today'**
  String get skipAlreadyMessaged;

  /// No description provided for @skipDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'SMS skipped: daily limit reached'**
  String get skipDailyLimit;

  /// No description provided for @messagesSms.
  ///
  /// In en, this message translates to:
  /// **'SMS message'**
  String get messagesSms;

  /// No description provided for @messagesWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp message'**
  String get messagesWhatsApp;

  /// No description provided for @messagesHint.
  ///
  /// In en, this message translates to:
  /// **'\'{business_name}\' and \'{time}\' are filled in for each call.'**
  String get messagesHint;

  /// No description provided for @messagesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Write a message first.'**
  String get messagesEmpty;

  /// No description provided for @messagesSave.
  ///
  /// In en, this message translates to:
  /// **'Save messages'**
  String get messagesSave;

  /// No description provided for @messagesSaved.
  ///
  /// In en, this message translates to:
  /// **'Messages saved.'**
  String get messagesSaved;

  /// No description provided for @settingsBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get settingsBusiness;

  /// No description provided for @settingsBusinessName.
  ///
  /// In en, this message translates to:
  /// **'Business name'**
  String get settingsBusinessName;

  /// No description provided for @settingsBusinessNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Not set. Customers need to know who called.'**
  String get settingsBusinessNameEmpty;

  /// No description provided for @settingsApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get settingsApp;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Same as phone'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacy;

  /// No description provided for @settingsPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'All data stays on this phone.'**
  String get settingsPrivacyNote;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// No description provided for @settingsLicences.
  ///
  /// In en, this message translates to:
  /// **'Open source licences'**
  String get settingsLicences;

  /// No description provided for @onboardingStep.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String onboardingStep(int step, int total);

  /// No description provided for @welcomeBody1.
  ///
  /// In en, this message translates to:
  /// **'When a customer does not answer your call, this app sends them an SMS from your SIM.'**
  String get welcomeBody1;

  /// No description provided for @welcomeBody2.
  ///
  /// In en, this message translates to:
  /// **'It also reminds you to send a WhatsApp message. WhatsApp opens with the message already typed, and you only press Send.'**
  String get welcomeBody2;

  /// No description provided for @welcomeBody3.
  ///
  /// In en, this message translates to:
  /// **'Everything stays on this phone. No account is needed.'**
  String get welcomeBody3;

  /// No description provided for @welcomeStart.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get welcomeStart;

  /// No description provided for @permissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow access'**
  String get permissionsTitle;

  /// No description provided for @permissionsIntro.
  ///
  /// In en, this message translates to:
  /// **'Android asks about each one. You can change them later in Android settings.'**
  String get permissionsIntro;

  /// No description provided for @permissionPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get permissionPhone;

  /// No description provided for @permissionPhoneWhy.
  ///
  /// In en, this message translates to:
  /// **'To notice when a call ends.'**
  String get permissionPhoneWhy;

  /// No description provided for @permissionCallLog.
  ///
  /// In en, this message translates to:
  /// **'Call logs'**
  String get permissionCallLog;

  /// No description provided for @permissionCallLogWhy.
  ///
  /// In en, this message translates to:
  /// **'To check if the customer answered your call.'**
  String get permissionCallLogWhy;

  /// No description provided for @permissionSms.
  ///
  /// In en, this message translates to:
  /// **'SMS'**
  String get permissionSms;

  /// No description provided for @permissionSmsWhy.
  ///
  /// In en, this message translates to:
  /// **'To send the message from your SIM.'**
  String get permissionSmsWhy;

  /// No description provided for @permissionNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get permissionNotifications;

  /// No description provided for @permissionNotificationsWhy.
  ///
  /// In en, this message translates to:
  /// **'To remind you to send the WhatsApp message.'**
  String get permissionNotificationsWhy;

  /// No description provided for @permissionOverlay.
  ///
  /// In en, this message translates to:
  /// **'Display over other apps (optional)'**
  String get permissionOverlay;

  /// No description provided for @permissionOverlayWhy.
  ///
  /// In en, this message translates to:
  /// **'To open WhatsApp by itself after a call.'**
  String get permissionOverlayWhy;

  /// No description provided for @permissionOverlayHint.
  ///
  /// In en, this message translates to:
  /// **'Android shows a list of apps. Tap {appName} there and turn it on.'**
  String permissionOverlayHint(String appName);

  /// No description provided for @permissionGranted.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get permissionGranted;

  /// No description provided for @permissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Not allowed yet'**
  String get permissionDenied;

  /// No description provided for @permissionPermanentlyDenied.
  ///
  /// In en, this message translates to:
  /// **'Blocked. Allow it in Android settings.'**
  String get permissionPermanentlyDenied;

  /// No description provided for @permissionRestricted.
  ///
  /// In en, this message translates to:
  /// **'Blocked by Android. Follow the steps below.'**
  String get permissionRestricted;

  /// No description provided for @permissionOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get permissionOpenSettings;

  /// No description provided for @permissionTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get permissionTurnOn;

  /// No description provided for @permissionsAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow access'**
  String get permissionsAllow;

  /// No description provided for @permissionsContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get permissionsContinue;

  /// No description provided for @permissionsDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get permissionsDone;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @pageNotOpened.
  ///
  /// In en, this message translates to:
  /// **'This page could not be opened on this phone.'**
  String get pageNotOpened;

  /// No description provided for @restrictedTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow restricted settings'**
  String get restrictedTitle;

  /// No description provided for @restrictedWhy.
  ///
  /// In en, this message translates to:
  /// **'Android can block SMS and call log access for apps installed from an APK file.'**
  String get restrictedWhy;

  /// No description provided for @restrictedStep1.
  ///
  /// In en, this message translates to:
  /// **'1. Tap Open app info below.'**
  String get restrictedStep1;

  /// No description provided for @restrictedStep2.
  ///
  /// In en, this message translates to:
  /// **'2. Tap the three dots in the top right corner, then Allow restricted settings. Confirm with your screen lock.'**
  String get restrictedStep2;

  /// No description provided for @restrictedStep3.
  ///
  /// In en, this message translates to:
  /// **'3. Open Permissions and allow SMS and Call logs. Then come back here.'**
  String get restrictedStep3;

  /// No description provided for @restrictedNote.
  ///
  /// In en, this message translates to:
  /// **'The three-dot menu appears only after you have tried to allow access once.'**
  String get restrictedNote;

  /// No description provided for @restrictedOpenAppInfo.
  ///
  /// In en, this message translates to:
  /// **'Open app info'**
  String get restrictedOpenAppInfo;

  /// No description provided for @batteryTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep the app running'**
  String get batteryTitle;

  /// No description provided for @batteryBody.
  ///
  /// In en, this message translates to:
  /// **'{brand} phones can stop apps that work in the background. Then no message is sent after a call.'**
  String batteryBody(String brand);

  /// No description provided for @batteryStepsXiaomi.
  ///
  /// In en, this message translates to:
  /// **'Open Security, then Permissions, then Autostart, and turn it on for this app. Then open App info, Battery saver, and choose No restrictions.'**
  String get batteryStepsXiaomi;

  /// No description provided for @batteryStepsVivo.
  ///
  /// In en, this message translates to:
  /// **'Open Settings, then Battery, then Background power consumption management, and allow this app. Then open i Manager, App manager, Autostart, and turn it on.'**
  String get batteryStepsVivo;

  /// No description provided for @batteryStepsOppo.
  ///
  /// In en, this message translates to:
  /// **'Open Settings, then Battery, then App battery management. Choose this app and allow background activity and auto launch.'**
  String get batteryStepsOppo;

  /// No description provided for @batteryStepsOnePlus.
  ///
  /// In en, this message translates to:
  /// **'Open Settings, then Battery, then Battery optimization. Choose this app and select Don\'\'t optimize.'**
  String get batteryStepsOnePlus;

  /// No description provided for @batteryNamesDiffer.
  ///
  /// In en, this message translates to:
  /// **'The names can differ a little between phone models.'**
  String get batteryNamesDiffer;

  /// No description provided for @batteryOpen.
  ///
  /// In en, this message translates to:
  /// **'Open battery settings'**
  String get batteryOpen;

  /// No description provided for @onboardingMessagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your message'**
  String get onboardingMessagesTitle;

  /// No description provided for @onboardingMessagesBody.
  ///
  /// In en, this message translates to:
  /// **'Customers who do not answer get this message. Nothing is sent until you turn it on on the Home screen.'**
  String get onboardingMessagesBody;

  /// No description provided for @businessNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter your business name.'**
  String get businessNameEmpty;

  /// No description provided for @onboardingFinish.
  ///
  /// In en, this message translates to:
  /// **'Save and finish'**
  String get onboardingFinish;

  /// No description provided for @alertPhoneMissing.
  ///
  /// In en, this message translates to:
  /// **'Phone access is off. Calls cannot be checked.'**
  String get alertPhoneMissing;

  /// No description provided for @alertCallLogMissing.
  ///
  /// In en, this message translates to:
  /// **'Call log access is off. Unanswered calls cannot be found.'**
  String get alertCallLogMissing;

  /// No description provided for @alertSmsMissing.
  ///
  /// In en, this message translates to:
  /// **'SMS access is off. No SMS can be sent.'**
  String get alertSmsMissing;

  /// No description provided for @alertFix.
  ///
  /// In en, this message translates to:
  /// **'Fix this'**
  String get alertFix;

  /// No description provided for @alertNoSim.
  ///
  /// In en, this message translates to:
  /// **'No SIM card found. SMS cannot be sent.'**
  String get alertNoSim;

  /// No description provided for @alertOpenSimSettings.
  ///
  /// In en, this message translates to:
  /// **'Open SIM settings'**
  String get alertOpenSimSettings;

  /// No description provided for @alertLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Daily SMS limit reached ({used} of {limit}). SMS starts again tomorrow.'**
  String alertLimitReached(int used, int limit);

  /// No description provided for @alertChangeLimit.
  ///
  /// In en, this message translates to:
  /// **'Change limit'**
  String get alertChangeLimit;

  /// No description provided for @alertNotificationsOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off. WhatsApp reminders cannot be shown.'**
  String get alertNotificationsOff;

  /// No description provided for @alertTurnOnNotifications.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications'**
  String get alertTurnOnNotifications;

  /// No description provided for @dailyLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily SMS limit'**
  String get dailyLimitTitle;

  /// No description provided for @dailyLimitHelp.
  ///
  /// In en, this message translates to:
  /// **'Most Indian plans allow 100 SMS a day. A long message can count as more than one.'**
  String get dailyLimitHelp;

  /// No description provided for @dailyLimitInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number from 1 to 1000.'**
  String get dailyLimitInvalid;

  /// No description provided for @messagesInsertName.
  ///
  /// In en, this message translates to:
  /// **'Business name'**
  String get messagesInsertName;

  /// No description provided for @messagesInsertTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get messagesInsertTime;

  /// No description provided for @messagesInsertSemantics.
  ///
  /// In en, this message translates to:
  /// **'Insert {field} into the {message}'**
  String messagesInsertSemantics(String field, String message);

  /// No description provided for @messagesPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get messagesPreview;

  /// No description provided for @messagesNoBusinessName.
  ///
  /// In en, this message translates to:
  /// **'Your business name is not set. Add it in Settings.'**
  String get messagesNoBusinessName;

  /// No description provided for @smsCounter.
  ///
  /// In en, this message translates to:
  /// **'{characters} characters, {parts, plural, =0{no SMS} =1{1 SMS} other{{parts} SMS}}'**
  String smsCounter(int characters, int parts);

  /// No description provided for @smsCounterUnicode.
  ///
  /// In en, this message translates to:
  /// **'Marathi, Hindi and emoji allow 70 characters per SMS.'**
  String get smsCounterUnicode;

  /// No description provided for @smsCounterWarning.
  ///
  /// In en, this message translates to:
  /// **'Longer than one SMS. Each customer uses {parts} SMS from your plan.'**
  String smsCounterWarning(int parts);

  /// No description provided for @messagesSmsOff.
  ///
  /// In en, this message translates to:
  /// **'SMS is off in Settings. This text is not sent now.'**
  String get messagesSmsOff;

  /// No description provided for @messagesWhatsAppOff.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp is off in Settings. This text is not used now.'**
  String get messagesWhatsAppOff;

  /// No description provided for @messagesTestSms.
  ///
  /// In en, this message translates to:
  /// **'Send test SMS'**
  String get messagesTestSms;

  /// No description provided for @testSmsTitle.
  ///
  /// In en, this message translates to:
  /// **'Send a test SMS'**
  String get testSmsTitle;

  /// No description provided for @testSmsNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get testSmsNumber;

  /// No description provided for @testSmsHelp.
  ///
  /// In en, this message translates to:
  /// **'Use your own number to see how the message arrives.'**
  String get testSmsHelp;

  /// No description provided for @testSmsInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a mobile number.'**
  String get testSmsInvalid;

  /// No description provided for @testSmsConfirm.
  ///
  /// In en, this message translates to:
  /// **'Send the SMS to {number}? It uses your SIM plan.'**
  String testSmsConfirm(String number);

  /// No description provided for @testSmsSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get testSmsSend;

  /// No description provided for @testSmsSending.
  ///
  /// In en, this message translates to:
  /// **'Sending the test SMS'**
  String get testSmsSending;

  /// No description provided for @testSmsSent.
  ///
  /// In en, this message translates to:
  /// **'Test SMS sent.'**
  String get testSmsSent;

  /// No description provided for @testSmsFailed.
  ///
  /// In en, this message translates to:
  /// **'Test SMS not sent. {reason}'**
  String testSmsFailed(String reason);

  /// No description provided for @testSmsNoResult.
  ///
  /// In en, this message translates to:
  /// **'Android has not confirmed the SMS yet. Check the phone that should get it.'**
  String get testSmsNoResult;

  /// No description provided for @testSmsWrongNumber.
  ///
  /// In en, this message translates to:
  /// **'This number cannot get an SMS. Use a mobile number.'**
  String get testSmsWrongNumber;

  /// No description provided for @failureNoSignal.
  ///
  /// In en, this message translates to:
  /// **'No mobile signal.'**
  String get failureNoSignal;

  /// No description provided for @failureNoBalance.
  ///
  /// In en, this message translates to:
  /// **'No SMS balance, or the operator refused it.'**
  String get failureNoBalance;

  /// No description provided for @failurePermission.
  ///
  /// In en, this message translates to:
  /// **'SMS access is not allowed.'**
  String get failurePermission;

  /// No description provided for @failureAirplane.
  ///
  /// In en, this message translates to:
  /// **'Airplane mode was on.'**
  String get failureAirplane;

  /// No description provided for @failureNoSim.
  ///
  /// In en, this message translates to:
  /// **'No SIM card was found.'**
  String get failureNoSim;

  /// No description provided for @failureBlockedByAndroid.
  ///
  /// In en, this message translates to:
  /// **'Android stopped it. This can happen after many SMS in a short time.'**
  String get failureBlockedByAndroid;

  /// No description provided for @failureUnknown.
  ///
  /// In en, this message translates to:
  /// **'Android did not say why.'**
  String get failureUnknown;

  /// No description provided for @historySearch.
  ///
  /// In en, this message translates to:
  /// **'Search name or number'**
  String get historySearch;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get filterSent;

  /// No description provided for @filterFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get filterFailed;

  /// No description provided for @filterSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get filterSkipped;

  /// No description provided for @historyNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No calls match. Try another filter or search.'**
  String get historyNoMatch;

  /// No description provided for @moreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get moreOptions;

  /// No description provided for @historyExport.
  ///
  /// In en, this message translates to:
  /// **'Export to CSV'**
  String get historyExport;

  /// No description provided for @historyNothingToExport.
  ///
  /// In en, this message translates to:
  /// **'There is nothing to export yet.'**
  String get historyNothingToExport;

  /// No description provided for @historyExported.
  ///
  /// In en, this message translates to:
  /// **'History saved.'**
  String get historyExported;

  /// No description provided for @historyExportFailed.
  ///
  /// In en, this message translates to:
  /// **'The file could not be saved.'**
  String get historyExportFailed;

  /// No description provided for @historyClear.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get historyClear;

  /// No description provided for @historyClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear history?'**
  String get historyClearTitle;

  /// No description provided for @historyClearBody.
  ///
  /// In en, this message translates to:
  /// **'All call records are deleted from this phone. Today\'\'s counts and the once-a-day rule stay.'**
  String get historyClearBody;

  /// No description provided for @historyClearConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get historyClearConfirm;

  /// No description provided for @historyCleared.
  ///
  /// In en, this message translates to:
  /// **'History cleared.'**
  String get historyCleared;

  /// No description provided for @detailNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get detailNumber;

  /// No description provided for @detailCallTime.
  ///
  /// In en, this message translates to:
  /// **'Call time'**
  String get detailCallTime;

  /// No description provided for @detailSms.
  ///
  /// In en, this message translates to:
  /// **'SMS'**
  String get detailSms;

  /// No description provided for @detailWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get detailWhatsApp;

  /// No description provided for @detailReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get detailReason;

  /// No description provided for @detailGone.
  ///
  /// In en, this message translates to:
  /// **'This record was deleted.'**
  String get detailGone;

  /// No description provided for @detailInBlocked.
  ///
  /// In en, this message translates to:
  /// **'In your blocked list'**
  String get detailInBlocked;

  /// No description provided for @detailInCustomers.
  ///
  /// In en, this message translates to:
  /// **'In your customer list'**
  String get detailInCustomers;

  /// No description provided for @actionCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get actionCall;

  /// No description provided for @actionSendAgain.
  ///
  /// In en, this message translates to:
  /// **'Send SMS again'**
  String get actionSendAgain;

  /// No description provided for @actionOpenWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Open WhatsApp'**
  String get actionOpenWhatsApp;

  /// No description provided for @actionBlock.
  ///
  /// In en, this message translates to:
  /// **'Add to blocked list'**
  String get actionBlock;

  /// No description provided for @actionCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add to customer list'**
  String get actionCustomer;

  /// No description provided for @whatsAppSendNote.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp opens with the message typed. You press Send.'**
  String get whatsAppSendNote;

  /// No description provided for @resendStarted.
  ///
  /// In en, this message translates to:
  /// **'Sending the SMS again.'**
  String get resendStarted;

  /// No description provided for @resendLimit.
  ///
  /// In en, this message translates to:
  /// **'Daily SMS limit reached. Try tomorrow or raise the limit in Settings.'**
  String get resendLimit;

  /// No description provided for @resendNotPossible.
  ///
  /// In en, this message translates to:
  /// **'This SMS cannot be sent again.'**
  String get resendNotPossible;

  /// No description provided for @chatNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'{app} is not installed on this phone.'**
  String chatNotInstalled(String app);

  /// No description provided for @chatNotPossible.
  ///
  /// In en, this message translates to:
  /// **'This number cannot get WhatsApp messages.'**
  String get chatNotPossible;

  /// No description provided for @addedToBlocked.
  ///
  /// In en, this message translates to:
  /// **'Added to your blocked list.'**
  String get addedToBlocked;

  /// No description provided for @addedToCustomers.
  ///
  /// In en, this message translates to:
  /// **'Added to your customer list.'**
  String get addedToCustomers;

  /// No description provided for @csvDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get csvDate;

  /// No description provided for @csvTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get csvTime;

  /// No description provided for @csvName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get csvName;

  /// No description provided for @csvNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get csvNumber;

  /// No description provided for @csvSms.
  ///
  /// In en, this message translates to:
  /// **'SMS'**
  String get csvSms;

  /// No description provided for @csvWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get csvWhatsApp;

  /// No description provided for @csvReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get csvReason;

  /// No description provided for @numbersTitle.
  ///
  /// In en, this message translates to:
  /// **'Numbers'**
  String get numbersTitle;

  /// No description provided for @numbersBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get numbersBlocked;

  /// No description provided for @numbersCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get numbersCustomers;

  /// No description provided for @numbersBlockedHelp.
  ///
  /// In en, this message translates to:
  /// **'These numbers never get a message.'**
  String get numbersBlockedHelp;

  /// No description provided for @numbersCustomersHelp.
  ///
  /// In en, this message translates to:
  /// **'When Who gets messages is set to Only my customers, only these numbers get a message.'**
  String get numbersCustomersHelp;

  /// No description provided for @numbersCustomersUnused.
  ///
  /// In en, this message translates to:
  /// **'Who gets messages is set to Everyone except blocked numbers, so this list is not used now.'**
  String get numbersCustomersUnused;

  /// No description provided for @numbersSearch.
  ///
  /// In en, this message translates to:
  /// **'Search name or number'**
  String get numbersSearch;

  /// No description provided for @numbersAdd.
  ///
  /// In en, this message translates to:
  /// **'Add number'**
  String get numbersAdd;

  /// No description provided for @numbersEmptyBlocked.
  ///
  /// In en, this message translates to:
  /// **'No blocked numbers. Add one to stop messages to it.'**
  String get numbersEmptyBlocked;

  /// No description provided for @numbersEmptyCustomers.
  ///
  /// In en, this message translates to:
  /// **'No customers yet. Add the numbers that should get messages.'**
  String get numbersEmptyCustomers;

  /// No description provided for @numbersNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No numbers match your search.'**
  String get numbersNoMatch;

  /// No description provided for @numbersRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {number}'**
  String numbersRemove(String number);

  /// No description provided for @numbersRemoved.
  ///
  /// In en, this message translates to:
  /// **'Number removed.'**
  String get numbersRemoved;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @addBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a blocked number'**
  String get addBlockedTitle;

  /// No description provided for @addCustomerTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a customer'**
  String get addCustomerTitle;

  /// No description provided for @addNumberNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get addNumberNumber;

  /// No description provided for @addNumberName.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get addNumberName;

  /// No description provided for @addNumberHelp.
  ///
  /// In en, this message translates to:
  /// **'Numbers without a country code are read as {country} numbers.'**
  String addNumberHelp(String country);

  /// No description provided for @addNumberInvalid.
  ///
  /// In en, this message translates to:
  /// **'This is not a valid phone number.'**
  String get addNumberInvalid;

  /// No description provided for @addNumberDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This number is already in the list.'**
  String get addNumberDuplicate;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @settingsMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get settingsMessages;

  /// No description provided for @settingsSms.
  ///
  /// In en, this message translates to:
  /// **'Send SMS'**
  String get settingsSms;

  /// No description provided for @settingsSmsHelp.
  ///
  /// In en, this message translates to:
  /// **'Unanswered calls get an SMS from your SIM.'**
  String get settingsSmsHelp;

  /// No description provided for @settingsWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp reminder'**
  String get settingsWhatsApp;

  /// No description provided for @settingsWhatsAppHelp.
  ///
  /// In en, this message translates to:
  /// **'A notification opens the chat with the message typed.'**
  String get settingsWhatsAppHelp;

  /// No description provided for @settingsNeedOneChannel.
  ///
  /// In en, this message translates to:
  /// **'Keep SMS or WhatsApp on, or turn off automatic messages on Home first.'**
  String get settingsNeedOneChannel;

  /// No description provided for @settingsSim.
  ///
  /// In en, this message translates to:
  /// **'SIM for SMS'**
  String get settingsSim;

  /// No description provided for @simSameAsCall.
  ///
  /// In en, this message translates to:
  /// **'Same SIM as the call'**
  String get simSameAsCall;

  /// No description provided for @simSlot.
  ///
  /// In en, this message translates to:
  /// **'SIM {slot}'**
  String simSlot(int slot);

  /// No description provided for @simSlotNamed.
  ///
  /// In en, this message translates to:
  /// **'SIM {slot}: {name}'**
  String simSlotNamed(int slot, String name);

  /// No description provided for @simNotInPhone.
  ///
  /// In en, this message translates to:
  /// **'Not in this phone now'**
  String get simNotInPhone;

  /// No description provided for @simNeedsPhone.
  ///
  /// In en, this message translates to:
  /// **'SIM names show after Phone access is allowed.'**
  String get simNeedsPhone;

  /// No description provided for @settingsWhatsAppApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp app'**
  String get settingsWhatsAppApp;

  /// No description provided for @whatsAppName.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get whatsAppName;

  /// No description provided for @whatsAppBusinessName.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp Business'**
  String get whatsAppBusinessName;

  /// No description provided for @notInstalled.
  ///
  /// In en, this message translates to:
  /// **'Not installed'**
  String get notInstalled;

  /// No description provided for @settingsWhatsAppMissing.
  ///
  /// In en, this message translates to:
  /// **'{app} is not installed. SMS still works.'**
  String settingsWhatsAppMissing(String app);

  /// No description provided for @settingsOpenWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Open WhatsApp by itself'**
  String get settingsOpenWhatsApp;

  /// No description provided for @settingsOpenWhatsAppHelp.
  ///
  /// In en, this message translates to:
  /// **'Only when the phone is unlocked. Otherwise you get the notification.'**
  String get settingsOpenWhatsAppHelp;

  /// No description provided for @settingsOpenWhatsAppNeeds.
  ///
  /// In en, this message translates to:
  /// **'Needs Display over other apps.'**
  String get settingsOpenWhatsAppNeeds;

  /// No description provided for @settingsSendingMode.
  ///
  /// In en, this message translates to:
  /// **'Who gets messages'**
  String get settingsSendingMode;

  /// No description provided for @modeEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone except blocked numbers'**
  String get modeEveryone;

  /// No description provided for @modeCustomers.
  ///
  /// In en, this message translates to:
  /// **'Only my customers'**
  String get modeCustomers;

  /// No description provided for @settingsDailyLimitValue.
  ///
  /// In en, this message translates to:
  /// **'{limit} SMS a day'**
  String settingsDailyLimitValue(int limit);

  /// No description provided for @settingsCountry.
  ///
  /// In en, this message translates to:
  /// **'Default country'**
  String get settingsCountry;

  /// No description provided for @settingsCountryValue.
  ///
  /// In en, this message translates to:
  /// **'{name} (+{code})'**
  String settingsCountryValue(String name, int code);

  /// No description provided for @countrySearch.
  ///
  /// In en, this message translates to:
  /// **'Search country'**
  String get countrySearch;

  /// No description provided for @countryNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No country matches.'**
  String get countryNoMatch;

  /// No description provided for @settingsPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get settingsPhone;

  /// No description provided for @settingsGroupNumbers.
  ///
  /// In en, this message translates to:
  /// **'Numbers'**
  String get settingsGroupNumbers;

  /// No description provided for @settingsPermissions.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get settingsPermissions;

  /// No description provided for @permissionsAllAllowed.
  ///
  /// In en, this message translates to:
  /// **'All needed access is allowed.'**
  String get permissionsAllAllowed;

  /// No description provided for @permissionsSomeMissing.
  ///
  /// In en, this message translates to:
  /// **'Some access is missing. Tap to fix.'**
  String get permissionsSomeMissing;

  /// No description provided for @settingsBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get settingsBattery;

  /// No description provided for @batteryUnrestricted.
  ///
  /// In en, this message translates to:
  /// **'Android does not limit the app.'**
  String get batteryUnrestricted;

  /// No description provided for @batteryRestricted.
  ///
  /// In en, this message translates to:
  /// **'Android may stop the app in the background. Tap to change.'**
  String get batteryRestricted;

  /// No description provided for @settingsNumbers.
  ///
  /// In en, this message translates to:
  /// **'Blocked and customer numbers'**
  String get settingsNumbers;

  /// No description provided for @settingsHowItWorks.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get settingsHowItWorks;

  /// No description provided for @howItWorksIntro.
  ///
  /// In en, this message translates to:
  /// **'After an outgoing call that was not answered, the app sends your SMS and shows a WhatsApp reminder.'**
  String get howItWorksIntro;

  /// No description provided for @howItWorksLimits.
  ///
  /// In en, this message translates to:
  /// **'Good to know'**
  String get howItWorksLimits;

  /// No description provided for @howBusy.
  ///
  /// In en, this message translates to:
  /// **'A call also counts as not answered if the customer is busy, the phone is switched off, or you cut the call early.'**
  String get howBusy;

  /// No description provided for @howSimPlan.
  ///
  /// In en, this message translates to:
  /// **'SMS uses your SIM plan, and the plan\'\'s daily limit applies.'**
  String get howSimPlan;

  /// No description provided for @howConfirm.
  ///
  /// In en, this message translates to:
  /// **'Android may ask you to confirm if many SMS are sent in a short time.'**
  String get howConfirm;

  /// No description provided for @howForceStop.
  ///
  /// In en, this message translates to:
  /// **'If you force-stop the app, it does not work until you open it again.'**
  String get howForceStop;

  /// No description provided for @howWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp messages need you to press Send. The app never sends them by itself.'**
  String get howWhatsApp;

  /// No description provided for @howOncePerDay.
  ///
  /// In en, this message translates to:
  /// **'Each number gets at most one message a day.'**
  String get howOncePerDay;

  /// No description provided for @historySelectHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a call to see its details.'**
  String get historySelectHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
