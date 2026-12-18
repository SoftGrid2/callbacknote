import 'dart:async';

import 'package:callback_note/app.dart';
import 'package:callback_note/core/platform/native_api.g.dart';
import 'package:callback_note/core/platform/providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Settings testSettings({
  bool automationEnabled = false,
  String businessName = 'Patil Motors',
  String smsTemplate = 'SMS text',
  String whatsAppTemplate = 'WhatsApp text',
  bool smsEnabled = true,
  bool whatsAppEnabled = true,
  int dailySmsLimit = 90,
  AppThemeMode themeMode = AppThemeMode.light,
  bool onboardingCompleted = true,
  SimChoice simChoice = SimChoice.sameAsCall,
  WhatsAppApp whatsAppApp = WhatsAppApp.whatsapp,
  bool openWhatsAppAutomatically = false,
  SendingMode sendingMode = SendingMode.everyoneExceptBlocked,
  String defaultCountry = 'IN',
}) => Settings(
  automationEnabled: automationEnabled,
  businessName: businessName,
  smsTemplate: smsTemplate,
  whatsAppTemplate: whatsAppTemplate,
  smsEnabled: smsEnabled,
  whatsAppEnabled: whatsAppEnabled,
  simChoice: simChoice,
  whatsAppApp: whatsAppApp,
  openWhatsAppAutomatically: openWhatsAppAutomatically,
  sendingMode: sendingMode,
  dailySmsLimit: dailySmsLimit,
  defaultCountry: defaultCountry,
  themeMode: themeMode,
  onboardingCompleted: onboardingCompleted,
);

Settings _copy(Settings s, {bool? automationEnabled, SettingsPatch? patch}) =>
    testSettings(
      automationEnabled: automationEnabled ?? s.automationEnabled,
      businessName: patch?.businessName ?? s.businessName,
      smsTemplate: patch?.smsTemplate ?? s.smsTemplate,
      whatsAppTemplate: patch?.whatsAppTemplate ?? s.whatsAppTemplate,
      smsEnabled: patch?.smsEnabled ?? s.smsEnabled,
      whatsAppEnabled: patch?.whatsAppEnabled ?? s.whatsAppEnabled,
      dailySmsLimit: patch?.dailySmsLimit ?? s.dailySmsLimit,
      themeMode: patch?.themeMode ?? s.themeMode,
      onboardingCompleted: patch?.onboardingCompleted ?? s.onboardingCompleted,
      simChoice: patch?.simChoice ?? s.simChoice,
      whatsAppApp: patch?.whatsAppApp ?? s.whatsAppApp,
      openWhatsAppAutomatically:
          patch?.openWhatsAppAutomatically ?? s.openWhatsAppAutomatically,
      sendingMode: patch?.sendingMode ?? s.sendingMode,
      defaultCountry: patch?.defaultCountry ?? s.defaultCountry,
    );

CallRecord testRecord(
  int id, {
  String? name,
  DateTime? time,
  SmsStatus sms = SmsStatus.sent,
  WhatsAppStatus whatsApp = WhatsAppStatus.notified,
  SkipReason? skip,
  SmsFailure? failure,
  bool canMessage = true,
  bool isBlocked = false,
  bool isCustomer = false,
}) => CallRecord(
  id: id,
  number: '+91980000${id.toString().padLeft(4, '0')}',
  name: name,
  callTimeMillis: (time ?? DateTime.now()).millisecondsSinceEpoch,
  smsStatus: sms,
  whatsAppStatus: whatsApp,
  skipReason: skip,
  smsFailure: failure,
  canMessage: canMessage,
  isBlocked: isBlocked,
  isCustomer: isCustomer,
);

/// Stands in for the Kotlin side in widget tests.
class FakeNative extends NativeApi {
  Settings settings = testSettings();
  TodayStats stats = TodayStats(unansweredCalls: 0, smsSent: 0, chatsOpened: 0);
  List<CallRecord> records = [];
  bool failRecords = false;
  PhoneBrand brand = PhoneBrand.other;
  bool noSim = false;
  int smsPartsUsedToday = 0;
  final changes = StreamController<DataChange>.broadcast();
  List<WhatsAppApp> installedWhatsApp = [WhatsAppApp.whatsapp];
  bool batteryUnrestricted = true;
  List<SimCard> sims = [SimCard(slot: 0, name: 'Jio')];

  /// What the next "Send again" answers.
  ResendResult resendResult = ResendResult.started;
  final resent = <int>[];
  OpenChatResult chatResult = OpenChatResult.opened;
  final openedChats = <int>[];
  final dialled = <String>[];
  TestSmsResult testSmsResult = TestSmsResult(status: TestSmsStatus.sent);
  final testSms = <(String, String)>[];

  /// Completes the test SMS when set, to see the dialog while it waits.
  Completer<void>? testSmsGate;
  SaveFileResult saveResult = SaveFileResult.saved;
  final savedFiles = <(String, String)>[];
  final numbers = {
    for (final list in NumberList.values) list: <ListedNumber>[],
  };
  final openedPages = <Object>[];

  final permissions = {
    for (final p in AppPermission.values) p: PermissionStatus.granted,
  };

  /// What a denied permission becomes when the Android dialog is answered.
  PermissionStatus answer = PermissionStatus.granted;

  void denyAll([PermissionStatus status = PermissionStatus.denied]) {
    for (final p in AppPermission.values) {
      permissions[p] = status;
    }
  }

  List<PermissionInfo> get _permissionList => [
    for (final entry in permissions.entries)
      PermissionInfo(permission: entry.key, status: entry.value),
  ];

  @override
  Future<AppInfo> getAppInfo() async =>
      AppInfo(name: 'CallBack Note', version: '1.0.0');

  @override
  Future<Settings> getSettings() async => settings;

  @override
  Future<Settings> updateSettings(SettingsPatch patch) async {
    settings = _copy(settings, patch: patch);
    // Like DataStore on the phone.
    changes.add(DataChange.settings);
    return settings;
  }

  @override
  Future<EnableResult> setAutomationEnabled(bool enabled) async {
    if (enabled && settings.businessName.trim().isEmpty) {
      return EnableResult.needsBusinessName;
    }
    final missing = (await getHealth()).missingPermissions;
    if (enabled && missing.isNotEmpty) return EnableResult.needsPermission;
    settings = _copy(settings, automationEnabled: enabled);
    changes.add(DataChange.settings);
    return enabled ? EnableResult.enabled : EnableResult.disabled;
  }

  @override
  Future<List<PermissionInfo>> getPermissions() async => _permissionList;

  @override
  Future<List<PermissionInfo>> requestPermissions(
    List<AppPermission> asked,
  ) async {
    for (final p in asked) {
      if (permissions[p] == PermissionStatus.denied) permissions[p] = answer;
    }
    return _permissionList;
  }

  @override
  Future<bool> openSystemPage(SystemPage page) async {
    openedPages.add(page);
    return true;
  }

  @override
  Future<PhoneBrand> getPhoneBrand() async => brand;

  @override
  Future<BatteryPage> openBatterySettings() async {
    openedPages.add(BatteryPage.autostart);
    return BatteryPage.autostart;
  }

  @override
  Future<AppHealth> getHealth() async => AppHealth(
    missingPermissions: [
      for (final p in [
        AppPermission.phone,
        AppPermission.callLog,
        if (settings.smsEnabled) AppPermission.sms,
      ])
        if (permissions[p] != PermissionStatus.granted) p,
    ],
    noSim: noSim,
    smsPartsUsedToday: smsPartsUsedToday,
    dailySmsLimit: settings.dailySmsLimit,
    notificationsBlocked:
        permissions[AppPermission.notifications] != PermissionStatus.granted,
    whatsAppInstalled: installedWhatsApp.contains(settings.whatsAppApp),
    installedWhatsAppApps: installedWhatsApp,
    batteryUnrestricted: batteryUnrestricted,
  );

  @override
  Future<TodayStats> getTodayStats() async => stats;

  @override
  Future<List<CallRecord>> getRecords(RecordQuery query) async {
    if (failRecords) throw Exception('database error');
    final search = query.search.toLowerCase();
    return records
        .where(
          (r) => switch (query.filter) {
            RecordFilter.all => true,
            RecordFilter.sent => r.smsStatus == SmsStatus.sent,
            RecordFilter.failed => r.smsStatus == SmsStatus.failed,
            RecordFilter.skipped => r.skipReason != null,
          },
        )
        .where(
          (r) =>
              search.isEmpty ||
              r.number.contains(search) ||
              (r.name ?? '').toLowerCase().contains(search),
        )
        .take(query.limit)
        .toList();
  }

  @override
  Future<CallRecord?> getRecord(int id) async {
    if (failRecords) throw Exception('database error');
    return records.where((r) => r.id == id).firstOrNull;
  }

  @override
  Future<void> clearHistory() async {
    records = [];
    changes.add(DataChange.records);
  }

  @override
  Future<SaveFileResult> saveTextFile(
    String suggestedName,
    String mimeType,
    String content,
  ) async {
    if (saveResult == SaveFileResult.saved) {
      savedFiles.add((suggestedName, content));
    }
    return saveResult;
  }

  @override
  Future<ResendResult> resendSms(int recordId) async {
    resent.add(recordId);
    if (resendResult == ResendResult.started) {
      records = [
        for (final r in records)
          r.id == recordId ? _withSms(r, SmsStatus.sending) : r,
      ];
      changes.add(DataChange.records);
    }
    return resendResult;
  }

  CallRecord _withSms(CallRecord r, SmsStatus status) => CallRecord(
    id: r.id,
    number: r.number,
    name: r.name,
    callTimeMillis: r.callTimeMillis,
    smsStatus: status,
    whatsAppStatus: r.whatsAppStatus,
    skipReason: r.skipReason,
    canMessage: r.canMessage,
    isBlocked: r.isBlocked,
    isCustomer: r.isCustomer,
  );

  @override
  Future<OpenChatResult> openWhatsAppChat(int recordId) async {
    openedChats.add(recordId);
    return chatResult;
  }

  @override
  Future<bool> openDialer(String number) async {
    dialled.add(number);
    return true;
  }

  @override
  Future<TestSmsResult> sendTestSms(String number, String template) async {
    testSms.add((number, template));
    await testSmsGate?.future;
    return testSmsResult;
  }

  @override
  Future<String> formatTime(int millis) async => '10:30 am';

  /// Like the phone: ten digits are an Indian mobile number.
  String? _e164(String number) {
    final digits = number.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10) return null;
    return '+91${digits.substring(digits.length - 10)}';
  }

  @override
  Future<List<ListedNumber>> getNumbers(NumberList list, String search) async {
    final query = search.toLowerCase();
    final digits = search.replaceAll(RegExp(r'\D'), '');
    return [
      for (final entry in numbers[list]!)
        if (query.isEmpty ||
            (entry.label ?? '').toLowerCase().contains(query) ||
            (digits.isNotEmpty && entry.number.contains(digits)))
          entry,
    ];
  }

  @override
  Future<AddNumberResponse> addNumber(
    NumberList list,
    String number,
    String? label,
  ) async {
    final e164 = _e164(number);
    if (e164 == null) return AddNumberResponse(result: AddNumberResult.invalid);
    if (numbers[list]!.any((entry) => entry.number == e164)) {
      return AddNumberResponse(result: AddNumberResult.duplicate, number: e164);
    }
    numbers[list]!.insert(
      0,
      ListedNumber(
        number: e164,
        label: (label?.trim().isEmpty ?? true) ? null : label!.trim(),
        addedAtMillis: DateTime.now().millisecondsSinceEpoch,
      ),
    );
    changes.add(DataChange.numbers);
    return AddNumberResponse(result: AddNumberResult.added, number: e164);
  }

  @override
  Future<void> removeNumber(NumberList list, String number) async {
    numbers[list]!.removeWhere((entry) => entry.number == number);
    changes.add(DataChange.numbers);
  }

  @override
  Future<void> restoreNumber(NumberList list, ListedNumber entry) async {
    numbers[list]!
      ..add(entry)
      ..sort((a, b) => b.addedAtMillis.compareTo(a.addedAtMillis));
    changes.add(DataChange.numbers);
  }

  @override
  Future<List<SimCard>> getSimCards() async => sims;

  @override
  Future<List<Country>> getCountries() async => [
    Country(code: 'IN', name: 'India', callingCode: 91),
    Country(code: 'NP', name: 'Nepal', callingCode: 977),
    Country(code: 'AE', name: 'United Arab Emirates', callingCode: 971),
  ];
}

Future<void> pumpApp(
  WidgetTester tester,
  FakeNative native, {
  Size size = const Size(412, 892),
  double textScale = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      nativeApiProvider.overrideWithValue(native),
      dataChangesProvider.overrideWithValue(native.changes.stream),
    ],
  );
  addTearDown(container.dispose);
  // Like main(): the first screen depends on the saved settings.
  await container.read(settingsProvider.future);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      key: UniqueKey(),
      container: container,
      child: const CallBackNoteApp(),
    ),
  );
  await tester.pumpAndSettle();
}
