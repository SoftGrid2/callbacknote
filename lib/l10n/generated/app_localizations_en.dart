// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navHome => 'Home';

  @override
  String get navHistory => 'History';

  @override
  String get navMessages => 'Messages';

  @override
  String get navSettings => 'Settings';

  @override
  String get loading => 'Loading';

  @override
  String get loadError => 'This could not be loaded.';

  @override
  String get saveError => 'This could not be saved. Try again.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get homeRunningSms => 'Running. Unanswered calls will get an SMS.';

  @override
  String get homeRunningWhatsApp =>
      'Running. You will get a WhatsApp reminder after unanswered calls.';

  @override
  String get homeOff => 'Off. No messages will be sent.';

  @override
  String get homeAutomation => 'Automatic messages';

  @override
  String get enableNeedsBusinessName =>
      'Add your business name in Settings first.';

  @override
  String get enableNeedsMessage =>
      'Write your message on the Messages screen first.';

  @override
  String get enableNeedsPermission => 'Allow the missing access first.';

  @override
  String get homeToday => 'Today';

  @override
  String get statUnanswered => 'Unanswered calls';

  @override
  String get statSmsSent => 'SMS sent';

  @override
  String get statChatsOpened => 'WhatsApp chats opened';

  @override
  String get homeLatest => 'Latest calls';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get recordsEmpty =>
      'No unanswered calls yet. They will appear here after your next call.';

  @override
  String get historyToday => 'Today';

  @override
  String get historyYesterday => 'Yesterday';

  @override
  String get historyShowOlder => 'Show older calls';

  @override
  String get smsSending => 'Sending SMS';

  @override
  String get smsSent => 'SMS sent';

  @override
  String get smsFailed => 'SMS failed';

  @override
  String get smsSkipped => 'SMS skipped';

  @override
  String get whatsAppNotified => 'WhatsApp not opened yet';

  @override
  String get whatsAppChatOpened => 'Chat opened';

  @override
  String get whatsAppNotInstalled => 'WhatsApp not installed';

  @override
  String get whatsAppSkipped => 'WhatsApp skipped';

  @override
  String get skipInvalidNumber => 'Skipped: not a valid number';

  @override
  String get skipServiceNumber => 'Skipped: service number';

  @override
  String get skipLandline => 'Skipped: landline';

  @override
  String get skipBlocked => 'Skipped: blocked number';

  @override
  String get skipNotCustomer => 'Skipped: not in your customer list';

  @override
  String get skipAlreadyMessaged => 'Skipped: already messaged today';

  @override
  String get skipDailyLimit => 'SMS skipped: daily limit reached';

  @override
  String get messagesSms => 'SMS message';

  @override
  String get messagesWhatsApp => 'WhatsApp message';

  @override
  String get messagesHint =>
      '{business_name} and {time} are filled in for each call.';

  @override
  String get messagesEmpty => 'Write a message first.';

  @override
  String get messagesSave => 'Save messages';

  @override
  String get messagesSaved => 'Messages saved.';

  @override
  String get settingsBusiness => 'Business';

  @override
  String get settingsBusinessName => 'Business name';

  @override
  String get settingsBusinessNameEmpty =>
      'Not set. Customers need to know who called.';

  @override
  String get settingsApp => 'App';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'Same as phone';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsPrivacyNote => 'All data stays on this phone.';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsLicences => 'Open source licences';

  @override
  String onboardingStep(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get welcomeBody1 =>
      'When a customer does not answer your call, this app sends them an SMS from your SIM.';

  @override
  String get welcomeBody2 =>
      'It also reminds you to send a WhatsApp message. WhatsApp opens with the message already typed, and you only press Send.';

  @override
  String get welcomeBody3 =>
      'Everything stays on this phone. No account is needed.';

  @override
  String get welcomeStart => 'Get started';

  @override
  String get permissionsTitle => 'Allow access';

  @override
  String get permissionsIntro =>
      'Android asks about each one. You can change them later in Android settings.';

  @override
  String get permissionPhone => 'Phone';

  @override
  String get permissionPhoneWhy => 'To notice when a call ends.';

  @override
  String get permissionCallLog => 'Call logs';

  @override
  String get permissionCallLogWhy =>
      'To check if the customer answered your call.';

  @override
  String get permissionSms => 'SMS';

  @override
  String get permissionSmsWhy => 'To send the message from your SIM.';

  @override
  String get permissionNotifications => 'Notifications';

  @override
  String get permissionNotificationsWhy =>
      'To remind you to send the WhatsApp message.';

  @override
  String get permissionOverlay => 'Display over other apps (optional)';

  @override
  String get permissionOverlayWhy => 'To open WhatsApp by itself after a call.';

  @override
  String permissionOverlayHint(String appName) {
    return 'Android shows a list of apps. Tap $appName there and turn it on.';
  }

  @override
  String get permissionGranted => 'Allowed';

  @override
  String get permissionDenied => 'Not allowed yet';

  @override
  String get permissionPermanentlyDenied =>
      'Blocked. Allow it in Android settings.';

  @override
  String get permissionRestricted =>
      'Blocked by Android. Follow the steps below.';

  @override
  String get permissionOpenSettings => 'Open settings';

  @override
  String get permissionTurnOn => 'Turn on';

  @override
  String get permissionsAllow => 'Allow access';

  @override
  String get permissionsContinue => 'Continue';

  @override
  String get permissionsDone => 'Done';

  @override
  String get notNow => 'Not now';

  @override
  String get pageNotOpened => 'This page could not be opened on this phone.';

  @override
  String get restrictedTitle => 'Allow restricted settings';

  @override
  String get restrictedWhy =>
      'Android can block SMS and call log access for apps installed from an APK file.';

  @override
  String get restrictedStep1 => '1. Tap Open app info below.';

  @override
  String get restrictedStep2 =>
      '2. Tap the three dots in the top right corner, then Allow restricted settings. Confirm with your screen lock.';

  @override
  String get restrictedStep3 =>
      '3. Open Permissions and allow SMS and Call logs. Then come back here.';

  @override
  String get restrictedNote =>
      'The three-dot menu appears only after you have tried to allow access once.';

  @override
  String get restrictedOpenAppInfo => 'Open app info';

  @override
  String get batteryTitle => 'Keep the app running';

  @override
  String batteryBody(String brand) {
    return '$brand phones can stop apps that work in the background. Then no message is sent after a call.';
  }

  @override
  String get batteryStepsXiaomi =>
      'Open Security, then Permissions, then Autostart, and turn it on for this app. Then open App info, Battery saver, and choose No restrictions.';

  @override
  String get batteryStepsVivo =>
      'Open Settings, then Battery, then Background power consumption management, and allow this app. Then open i Manager, App manager, Autostart, and turn it on.';

  @override
  String get batteryStepsOppo =>
      'Open Settings, then Battery, then App battery management. Choose this app and allow background activity and auto launch.';

  @override
  String get batteryStepsOnePlus =>
      'Open Settings, then Battery, then Battery optimization. Choose this app and select Don\'t optimize.';

  @override
  String get batteryNamesDiffer =>
      'The names can differ a little between phone models.';

  @override
  String get batteryOpen => 'Open battery settings';

  @override
  String get onboardingMessagesTitle => 'Check your message';

  @override
  String get onboardingMessagesBody =>
      'Customers who do not answer get this message. Nothing is sent until you turn it on on the Home screen.';

  @override
  String get businessNameEmpty => 'Enter your business name.';

  @override
  String get onboardingFinish => 'Save and finish';

  @override
  String get alertPhoneMissing =>
      'Phone access is off. Calls cannot be checked.';

  @override
  String get alertCallLogMissing =>
      'Call log access is off. Unanswered calls cannot be found.';

  @override
  String get alertSmsMissing => 'SMS access is off. No SMS can be sent.';

  @override
  String get alertFix => 'Fix this';

  @override
  String get alertNoSim => 'No SIM card found. SMS cannot be sent.';

  @override
  String get alertOpenSimSettings => 'Open SIM settings';

  @override
  String alertLimitReached(int used, int limit) {
    return 'Daily SMS limit reached ($used of $limit). SMS starts again tomorrow.';
  }

  @override
  String get alertChangeLimit => 'Change limit';

  @override
  String get alertNotificationsOff =>
      'Notifications are off. WhatsApp reminders cannot be shown.';

  @override
  String get alertTurnOnNotifications => 'Turn on notifications';

  @override
  String get dailyLimitTitle => 'Daily SMS limit';

  @override
  String get dailyLimitHelp =>
      'Most Indian plans allow 100 SMS a day. A long message can count as more than one.';

  @override
  String get dailyLimitInvalid => 'Enter a number from 1 to 1000.';

  @override
  String get messagesInsertName => 'Business name';

  @override
  String get messagesInsertTime => 'Time';

  @override
  String messagesInsertSemantics(String field, String message) {
    return 'Insert $field into the $message';
  }

  @override
  String get messagesPreview => 'Preview';

  @override
  String get messagesNoBusinessName =>
      'Your business name is not set. Add it in Settings.';

  @override
  String smsCounter(int characters, int parts) {
    String _temp0 = intl.Intl.pluralLogic(
      parts,
      locale: localeName,
      other: '$parts SMS',
      one: '1 SMS',
      zero: 'no SMS',
    );
    return '$characters characters, $_temp0';
  }

  @override
  String get smsCounterUnicode =>
      'Marathi, Hindi and emoji allow 70 characters per SMS.';

  @override
  String smsCounterWarning(int parts) {
    return 'Longer than one SMS. Each customer uses $parts SMS from your plan.';
  }

  @override
  String get messagesSmsOff =>
      'SMS is off in Settings. This text is not sent now.';

  @override
  String get messagesWhatsAppOff =>
      'WhatsApp is off in Settings. This text is not used now.';

  @override
  String get messagesTestSms => 'Send test SMS';

  @override
  String get testSmsTitle => 'Send a test SMS';

  @override
  String get testSmsNumber => 'Phone number';

  @override
  String get testSmsHelp =>
      'Use your own number to see how the message arrives.';

  @override
  String get testSmsInvalid => 'Enter a mobile number.';

  @override
  String testSmsConfirm(String number) {
    return 'Send the SMS to $number? It uses your SIM plan.';
  }

  @override
  String get testSmsSend => 'Send';

  @override
  String get testSmsSending => 'Sending the test SMS';

  @override
  String get testSmsSent => 'Test SMS sent.';

  @override
  String testSmsFailed(String reason) {
    return 'Test SMS not sent. $reason';
  }

  @override
  String get testSmsNoResult =>
      'Android has not confirmed the SMS yet. Check the phone that should get it.';

  @override
  String get testSmsWrongNumber =>
      'This number cannot get an SMS. Use a mobile number.';

  @override
  String get failureNoSignal => 'No mobile signal.';

  @override
  String get failureNoBalance => 'No SMS balance, or the operator refused it.';

  @override
  String get failurePermission => 'SMS access is not allowed.';

  @override
  String get failureAirplane => 'Airplane mode was on.';

  @override
  String get failureNoSim => 'No SIM card was found.';

  @override
  String get failureBlockedByAndroid =>
      'Android stopped it. This can happen after many SMS in a short time.';

  @override
  String get failureUnknown => 'Android did not say why.';

  @override
  String get historySearch => 'Search name or number';

  @override
  String get filterAll => 'All';

  @override
  String get filterSent => 'Sent';

  @override
  String get filterFailed => 'Failed';

  @override
  String get filterSkipped => 'Skipped';

  @override
  String get historyNoMatch => 'No calls match. Try another filter or search.';

  @override
  String get moreOptions => 'More options';

  @override
  String get historyExport => 'Export to CSV';

  @override
  String get historyNothingToExport => 'There is nothing to export yet.';

  @override
  String get historyExported => 'History saved.';

  @override
  String get historyExportFailed => 'The file could not be saved.';

  @override
  String get historyClear => 'Clear history';

  @override
  String get historyClearTitle => 'Clear history?';

  @override
  String get historyClearBody =>
      'All call records are deleted from this phone. Today\'s counts and the once-a-day rule stay.';

  @override
  String get historyClearConfirm => 'Clear';

  @override
  String get historyCleared => 'History cleared.';

  @override
  String get detailNumber => 'Number';

  @override
  String get detailCallTime => 'Call time';

  @override
  String get detailSms => 'SMS';

  @override
  String get detailWhatsApp => 'WhatsApp';

  @override
  String get detailReason => 'Reason';

  @override
  String get detailGone => 'This record was deleted.';

  @override
  String get detailInBlocked => 'In your blocked list';

  @override
  String get detailInCustomers => 'In your customer list';

  @override
  String get actionCall => 'Call';

  @override
  String get actionSendAgain => 'Send SMS again';

  @override
  String get actionOpenWhatsApp => 'Open WhatsApp';

  @override
  String get actionBlock => 'Add to blocked list';

  @override
  String get actionCustomer => 'Add to customer list';

  @override
  String get whatsAppSendNote =>
      'WhatsApp opens with the message typed. You press Send.';

  @override
  String get resendStarted => 'Sending the SMS again.';

  @override
  String get resendLimit =>
      'Daily SMS limit reached. Try tomorrow or raise the limit in Settings.';

  @override
  String get resendNotPossible => 'This SMS cannot be sent again.';

  @override
  String chatNotInstalled(String app) {
    return '$app is not installed on this phone.';
  }

  @override
  String get chatNotPossible => 'This number cannot get WhatsApp messages.';

  @override
  String get addedToBlocked => 'Added to your blocked list.';

  @override
  String get addedToCustomers => 'Added to your customer list.';

  @override
  String get csvDate => 'Date';

  @override
  String get csvTime => 'Time';

  @override
  String get csvName => 'Name';

  @override
  String get csvNumber => 'Number';

  @override
  String get csvSms => 'SMS';

  @override
  String get csvWhatsApp => 'WhatsApp';

  @override
  String get csvReason => 'Reason';

  @override
  String get numbersTitle => 'Numbers';

  @override
  String get numbersBlocked => 'Blocked';

  @override
  String get numbersCustomers => 'Customers';

  @override
  String get numbersBlockedHelp => 'These numbers never get a message.';

  @override
  String get numbersCustomersHelp =>
      'When Who gets messages is set to Only my customers, only these numbers get a message.';

  @override
  String get numbersCustomersUnused =>
      'Who gets messages is set to Everyone except blocked numbers, so this list is not used now.';

  @override
  String get numbersSearch => 'Search name or number';

  @override
  String get numbersAdd => 'Add number';

  @override
  String get numbersEmptyBlocked =>
      'No blocked numbers. Add one to stop messages to it.';

  @override
  String get numbersEmptyCustomers =>
      'No customers yet. Add the numbers that should get messages.';

  @override
  String get numbersNoMatch => 'No numbers match your search.';

  @override
  String numbersRemove(String number) {
    return 'Remove $number';
  }

  @override
  String get numbersRemoved => 'Number removed.';

  @override
  String get undo => 'Undo';

  @override
  String get addBlockedTitle => 'Add a blocked number';

  @override
  String get addCustomerTitle => 'Add a customer';

  @override
  String get addNumberNumber => 'Phone number';

  @override
  String get addNumberName => 'Name (optional)';

  @override
  String addNumberHelp(String country) {
    return 'Numbers without a country code are read as $country numbers.';
  }

  @override
  String get addNumberInvalid => 'This is not a valid phone number.';

  @override
  String get addNumberDuplicate => 'This number is already in the list.';

  @override
  String get add => 'Add';

  @override
  String get settingsMessages => 'Messages';

  @override
  String get settingsSms => 'Send SMS';

  @override
  String get settingsSmsHelp => 'Unanswered calls get an SMS from your SIM.';

  @override
  String get settingsWhatsApp => 'WhatsApp reminder';

  @override
  String get settingsWhatsAppHelp =>
      'A notification opens the chat with the message typed.';

  @override
  String get settingsNeedOneChannel =>
      'Keep SMS or WhatsApp on, or turn off automatic messages on Home first.';

  @override
  String get settingsSim => 'SIM for SMS';

  @override
  String get simSameAsCall => 'Same SIM as the call';

  @override
  String simSlot(int slot) {
    return 'SIM $slot';
  }

  @override
  String simSlotNamed(int slot, String name) {
    return 'SIM $slot: $name';
  }

  @override
  String get simNotInPhone => 'Not in this phone now';

  @override
  String get simNeedsPhone => 'SIM names show after Phone access is allowed.';

  @override
  String get settingsWhatsAppApp => 'WhatsApp app';

  @override
  String get whatsAppName => 'WhatsApp';

  @override
  String get whatsAppBusinessName => 'WhatsApp Business';

  @override
  String get notInstalled => 'Not installed';

  @override
  String settingsWhatsAppMissing(String app) {
    return '$app is not installed. SMS still works.';
  }

  @override
  String get settingsOpenWhatsApp => 'Open WhatsApp by itself';

  @override
  String get settingsOpenWhatsAppHelp =>
      'Only when the phone is unlocked. Otherwise you get the notification.';

  @override
  String get settingsOpenWhatsAppNeeds => 'Needs Display over other apps.';

  @override
  String get settingsSendingMode => 'Who gets messages';

  @override
  String get modeEveryone => 'Everyone except blocked numbers';

  @override
  String get modeCustomers => 'Only my customers';

  @override
  String settingsDailyLimitValue(int limit) {
    return '$limit SMS a day';
  }

  @override
  String get settingsCountry => 'Default country';

  @override
  String settingsCountryValue(String name, int code) {
    return '$name (+$code)';
  }

  @override
  String get countrySearch => 'Search country';

  @override
  String get countryNoMatch => 'No country matches.';

  @override
  String get settingsPhone => 'Phone';

  @override
  String get settingsGroupNumbers => 'Numbers';

  @override
  String get settingsPermissions => 'Permissions';

  @override
  String get permissionsAllAllowed => 'All needed access is allowed.';

  @override
  String get permissionsSomeMissing => 'Some access is missing. Tap to fix.';

  @override
  String get settingsBattery => 'Battery';

  @override
  String get batteryUnrestricted => 'Android does not limit the app.';

  @override
  String get batteryRestricted =>
      'Android may stop the app in the background. Tap to change.';

  @override
  String get settingsNumbers => 'Blocked and customer numbers';

  @override
  String get settingsHowItWorks => 'How it works';

  @override
  String get howItWorksIntro =>
      'After an outgoing call that was not answered, the app sends your SMS and shows a WhatsApp reminder.';

  @override
  String get howItWorksLimits => 'Good to know';

  @override
  String get howBusy =>
      'A call also counts as not answered if the customer is busy, the phone is switched off, or you cut the call early.';

  @override
  String get howSimPlan =>
      'SMS uses your SIM plan, and the plan\'s daily limit applies.';

  @override
  String get howConfirm =>
      'Android may ask you to confirm if many SMS are sent in a short time.';

  @override
  String get howForceStop =>
      'If you force-stop the app, it does not work until you open it again.';

  @override
  String get howWhatsApp =>
      'WhatsApp messages need you to press Send. The app never sends them by itself.';

  @override
  String get howOncePerDay => 'Each number gets at most one message a day.';

  @override
  String get historySelectHint => 'Choose a call to see its details.';
}
