import '../../core/platform/native_api.g.dart';
import '../../l10n/generated/app_localizations.dart';

/// Texts for a record, shared by the list, the details and the CSV file.
extension RecordTexts on AppLocalizations {
  String skipReason(SkipReason reason) => switch (reason) {
    SkipReason.invalidNumber => skipInvalidNumber,
    SkipReason.serviceNumber => skipServiceNumber,
    SkipReason.landline => skipLandline,
    SkipReason.blocked => skipBlocked,
    SkipReason.notCustomer => skipNotCustomer,
    SkipReason.alreadyMessagedToday => skipAlreadyMessaged,
    SkipReason.dailyLimitReached => skipDailyLimit,
  };

  String smsFailure(SmsFailure failure) => switch (failure) {
    SmsFailure.noSignal => failureNoSignal,
    SmsFailure.noBalanceOrRejected => failureNoBalance,
    SmsFailure.permissionMissing => failurePermission,
    SmsFailure.airplaneMode => failureAirplane,
    SmsFailure.noSim => failureNoSim,
    SmsFailure.blockedByAndroid => failureBlockedByAndroid,
    SmsFailure.unknown => failureUnknown,
  };

  /// Null when SMS was off.
  String? smsStatus(SmsStatus status) => switch (status) {
    SmsStatus.off => null,
    SmsStatus.skipped => smsSkipped,
    SmsStatus.sending => smsSending,
    SmsStatus.sent => smsSent,
    SmsStatus.failed => smsFailed,
  };

  /// Null when WhatsApp was off.
  String? whatsAppStatus(WhatsAppStatus status) => switch (status) {
    WhatsAppStatus.off => null,
    WhatsAppStatus.skipped => whatsAppSkipped,
    WhatsAppStatus.notInstalled => whatsAppNotInstalled,
    WhatsAppStatus.notified => whatsAppNotified,
    WhatsAppStatus.chatOpened => whatsAppChatOpened,
  };

  /// Why nothing was sent, or why the SMS failed.
  String? recordReason(CallRecord record) {
    final skip = record.skipReason;
    if (skip != null) return skipReason(skip);
    final failure = record.smsFailure;
    if (record.smsStatus == SmsStatus.failed && failure != null) {
      return smsFailure(failure);
    }
    return null;
  }

  String whatsAppAppName(WhatsAppApp app) => switch (app) {
    WhatsAppApp.whatsapp => whatsAppName,
    WhatsAppApp.whatsappBusiness => whatsAppBusinessName,
  };
}
