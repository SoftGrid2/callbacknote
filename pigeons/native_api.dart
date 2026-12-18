// The typed contract between Flutter and Kotlin.
// After a change, run: dart run pigeon --input pigeons/native_api.dart
import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/core/platform/native_api.g.dart',
    dartPackageName: 'callback_note',
    kotlinOut:
        'android/app/src/main/kotlin/com/callbacknote/app/bridge/NativeApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.callbacknote.app.bridge'),
  ),
)
enum SimChoice { sameAsCall, sim1, sim2 }

enum WhatsAppApp { whatsapp, whatsappBusiness }

enum SendingMode { everyoneExceptBlocked, onlyCustomers }

enum AppThemeMode { system, light, dark }

enum SmsStatus {
  /// SMS was turned off in Settings when the call ended.
  off,
  skipped,
  sending,
  sent,
  failed,
}

enum WhatsAppStatus {
  /// WhatsApp was turned off in Settings when the call ended.
  off,
  skipped,

  /// The selected WhatsApp is not installed.
  notInstalled,

  /// The notification is waiting for a tap.
  notified,

  /// The chat was opened. The app cannot know if the user pressed Send.
  chatOpened,
}

enum SkipReason {
  invalidNumber,
  serviceNumber,
  landline,
  blocked,
  notCustomer,
  alreadyMessagedToday,
  dailyLimitReached,
}

enum SmsFailure {
  noSignal,
  noBalanceOrRejected,
  permissionMissing,
  airplaneMode,
  noSim,

  /// Android refused, usually after many SMS in a short time.
  blockedByAndroid,
  unknown,
}

enum EnableResult {
  enabled,
  disabled,
  needsBusinessName,
  needsMessage,
  needsPermission,
}

enum RecordFilter { all, sent, failed, skipped }

enum AppPermission { phone, callLog, sms, notifications, overlay }

enum PermissionStatus {
  granted,

  /// Not allowed yet. Asking again shows the Android dialog.
  denied,

  /// Can only be allowed in Android settings now.
  permanentlyDenied,

  /// Probably held back because the app was installed from an APK file.
  restricted,
}

enum PhoneBrand { xiaomi, vivo, oppo, realme, oneplus, other }

enum SystemPage { appInfo, notifications, overlay, simSettings }

enum BatteryPage { autostart, appInfo, none }

/// Tells the UI which data to read again.
enum DataChange { records, settings, numbers }

enum NumberList { blocked, customers }

enum AddNumberResult { added, invalid, duplicate }

enum TestSmsStatus {
  /// Every part was sent.
  sent,
  failed,
  invalidNumber,

  /// Android did not report a result within a minute.
  noResult,
}

enum ResendResult {
  /// The SMS is being sent. The record shows the result.
  started,
  limitReached,

  /// The record is not a failed SMS, or the number cannot get an SMS.
  notPossible,
}

enum OpenChatResult { opened, notInstalled, notPossible }

enum SaveFileResult { saved, cancelled }

class AppInfo {
  AppInfo({required this.name, required this.version});
  final String name;
  final String version;
}

class Settings {
  Settings({
    required this.automationEnabled,
    required this.businessName,
    required this.smsTemplate,
    required this.whatsAppTemplate,
    required this.smsEnabled,
    required this.whatsAppEnabled,
    required this.simChoice,
    required this.whatsAppApp,
    required this.openWhatsAppAutomatically,
    required this.sendingMode,
    required this.dailySmsLimit,
    required this.defaultCountry,
    required this.themeMode,
    required this.onboardingCompleted,
  });
  final bool automationEnabled;
  final String businessName;
  final String smsTemplate;
  final String whatsAppTemplate;
  final bool smsEnabled;
  final bool whatsAppEnabled;
  final SimChoice simChoice;
  final WhatsAppApp whatsAppApp;
  final bool openWhatsAppAutomatically;
  final SendingMode sendingMode;
  final int dailySmsLimit;

  /// ISO 3166 two-letter code, for example IN.
  final String defaultCountry;
  final AppThemeMode themeMode;
  final bool onboardingCompleted;
}

/// Only the fields that are not null are changed.
class SettingsPatch {
  SettingsPatch({
    this.businessName,
    this.smsTemplate,
    this.whatsAppTemplate,
    this.smsEnabled,
    this.whatsAppEnabled,
    this.simChoice,
    this.whatsAppApp,
    this.openWhatsAppAutomatically,
    this.sendingMode,
    this.dailySmsLimit,
    this.defaultCountry,
    this.themeMode,
    this.onboardingCompleted,
  });
  final String? businessName;
  final String? smsTemplate;
  final String? whatsAppTemplate;
  final bool? smsEnabled;
  final bool? whatsAppEnabled;
  final SimChoice? simChoice;
  final WhatsAppApp? whatsAppApp;
  final bool? openWhatsAppAutomatically;
  final SendingMode? sendingMode;
  final int? dailySmsLimit;
  final String? defaultCountry;
  final AppThemeMode? themeMode;
  final bool? onboardingCompleted;
}

class TodayStats {
  TodayStats({
    required this.unansweredCalls,
    required this.smsSent,
    required this.chatsOpened,
  });
  final int unansweredCalls;
  final int smsSent;
  final int chatsOpened;
}

class PermissionInfo {
  PermissionInfo({required this.permission, required this.status});
  final AppPermission permission;
  final PermissionStatus status;
}

/// What can stop the automation right now.
class AppHealth {
  AppHealth({
    required this.missingPermissions,
    required this.noSim,
    required this.smsPartsUsedToday,
    required this.dailySmsLimit,
    required this.notificationsBlocked,
    required this.whatsAppInstalled,
    required this.installedWhatsAppApps,
    required this.batteryUnrestricted,
  });

  /// Required permissions that are not allowed, in the order to fix them.
  final List<AppPermission> missingPermissions;
  final bool noSim;
  final int smsPartsUsedToday;
  final int dailySmsLimit;
  final bool notificationsBlocked;

  /// The WhatsApp selected in Settings.
  final bool whatsAppInstalled;
  final List<WhatsAppApp> installedWhatsAppApps;

  /// Android does not limit the app in the background.
  final bool batteryUnrestricted;
}

class CallRecord {
  CallRecord({
    required this.id,
    required this.number,
    required this.callTimeMillis,
    required this.smsStatus,
    required this.whatsAppStatus,
    required this.canMessage,
    required this.isBlocked,
    required this.isCustomer,
    this.name,
    this.skipReason,
    this.smsFailure,
  });
  final int id;
  final String number;
  final String? name;
  final int callTimeMillis;
  final SmsStatus smsStatus;
  final WhatsAppStatus whatsAppStatus;
  final SkipReason? skipReason;
  final SmsFailure? smsFailure;

  /// False for invalid, service and landline numbers.
  final bool canMessage;
  final bool isBlocked;
  final bool isCustomer;
}

class ListedNumber {
  ListedNumber({required this.number, required this.addedAtMillis, this.label});

  /// E.164
  final String number;
  final String? label;
  final int addedAtMillis;
}

class AddNumberResponse {
  AddNumberResponse({required this.result, this.number});
  final AddNumberResult result;

  /// The number as saved, in E.164.
  final String? number;
}

class TestSmsResult {
  TestSmsResult({required this.status, this.failure});
  final TestSmsStatus status;
  final SmsFailure? failure;
}

class SimCard {
  SimCard({required this.slot, required this.name});

  /// 0 for SIM 1.
  final int slot;

  /// The carrier or the name given in Android settings. May be empty.
  final String name;
}

class Country {
  Country({required this.code, required this.name, required this.callingCode});

  /// ISO 3166 two-letter code.
  final String code;
  final String name;
  final int callingCode;
}

class RecordQuery {
  RecordQuery({
    required this.filter,
    required this.search,
    required this.limit,
  });
  final RecordFilter filter;

  /// Matches part of a name or number. Empty matches everything.
  final String search;
  final int limit;
}

@HostApi()
abstract class NativeApi {
  AppInfo getAppInfo();

  @async
  Settings getSettings();

  @async
  Settings updateSettings(SettingsPatch patch);

  @async
  TodayStats getTodayStats();

  /// Turning on checks the business name, messages and permissions first.
  @async
  EnableResult setAutomationEnabled(bool enabled);

  @async
  List<PermissionInfo> getPermissions();

  /// Shows the Android dialogs. Overlay is not asked here; open its page instead.
  @async
  List<PermissionInfo> requestPermissions(List<AppPermission> permissions);

  /// Returns false when this phone has no such page.
  bool openSystemPage(SystemPage page);

  PhoneBrand getPhoneBrand();

  /// Opens the brand's autostart page, or App info. Never fails.
  BatteryPage openBatterySettings();

  @async
  AppHealth getHealth();

  /// Newest first.
  @async
  List<CallRecord> getRecords(RecordQuery query);

  @async
  CallRecord? getRecord(int id);

  /// Deletes the records. Counters and the once-a-day rule are kept.
  @async
  void clearHistory();

  /// Asks where to save the file with the system file picker.
  @async
  SaveFileResult saveTextFile(String suggestedName, String mimeType, String content);

  /// For "Send again" on a failed SMS. Uses the current SMS text and the same SIM.
  @async
  ResendResult resendSms(int recordId);

  /// Opens the WhatsApp chat with the message typed. The user presses Send.
  @async
  OpenChatResult openWhatsAppChat(int recordId);

  /// Opens the phone app with the number filled in. Does not call.
  bool openDialer(String number);

  /// Renders [template] like a real message and sends it from the SIM chosen in Settings.
  @async
  TestSmsResult sendTestSms(String number, String template);

  /// The time as {time} shows it in a message.
  String formatTime(int millis);

  @async
  List<ListedNumber> getNumbers(NumberList list, String search);

  @async
  AddNumberResponse addNumber(NumberList list, String number, String? label);

  @async
  void removeNumber(NumberList list, String number);

  /// Puts back a removed number, for Undo.
  @async
  void restoreNumber(NumberList list, ListedNumber entry);

  /// Active SIM cards. Empty without the phone permission.
  @async
  List<SimCard> getSimCards();

  /// Sorted by name in the phone's language.
  List<Country> getCountries();
}

@EventChannelApi()
abstract class NativeEvents {
  DataChange dataChanges();
}
