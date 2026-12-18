import '../../core/platform/native_api.g.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/surfaces.dart';

(String name, String why) permissionTexts(
  AppLocalizations l10n,
  AppPermission permission,
) => switch (permission) {
  AppPermission.phone => (l10n.permissionPhone, l10n.permissionPhoneWhy),
  AppPermission.callLog => (l10n.permissionCallLog, l10n.permissionCallLogWhy),
  AppPermission.sms => (l10n.permissionSms, l10n.permissionSmsWhy),
  AppPermission.notifications => (
    l10n.permissionNotifications,
    l10n.permissionNotificationsWhy,
  ),
  AppPermission.overlay => (l10n.permissionOverlay, l10n.permissionOverlayWhy),
};

AppIcons permissionIcon(AppPermission permission) => switch (permission) {
  AppPermission.phone => AppIcons.phoneCall,
  AppPermission.callLog => AppIcons.history,
  AppPermission.sms => AppIcons.messages,
  AppPermission.notifications => AppIcons.notification,
  AppPermission.overlay => AppIcons.phone,
};

(AppIcons, Tone, String) permissionStatusLook(
  AppLocalizations l10n,
  PermissionStatus status,
) => switch (status) {
  PermissionStatus.granted => (
    AppIcons.success,
    Tone.success,
    l10n.permissionGranted,
  ),
  PermissionStatus.denied => (
    AppIcons.notDone,
    Tone.neutral,
    l10n.permissionDenied,
  ),
  PermissionStatus.permanentlyDenied => (
    AppIcons.blocked,
    Tone.error,
    l10n.permissionPermanentlyDenied,
  ),
  PermissionStatus.restricted => (
    AppIcons.blocked,
    Tone.error,
    l10n.permissionRestricted,
  ),
};
