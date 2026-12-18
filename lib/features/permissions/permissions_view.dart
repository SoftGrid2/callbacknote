import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/platform/native_api.g.dart';
import '../../core/platform/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/async_states.dart';
import '../../core/widgets/surfaces.dart';
import '../../core/widgets/step_page.dart';
import '../../l10n/generated/app_localizations.dart';
import 'permission_texts.dart';
import 'restricted_steps.dart';

/// The permissions list, used in onboarding and opened from Home.
class PermissionsView extends ConsumerStatefulWidget {
  const PermissionsView({
    super.key,
    required this.onContinue,
    this.step,
    this.onSkip,
    this.showBack = false,
  });

  final VoidCallback onContinue;
  final VoidCallback? onSkip;
  final ({int step, int total})? step;
  final bool showBack;

  @override
  ConsumerState<PermissionsView> createState() => _PermissionsViewState();
}

class _PermissionsViewState extends ConsumerState<PermissionsView>
    with WidgetsBindingObserver {
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// The user may have changed something in Android settings.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) ref.invalidate(permissionsProvider);
  }

  Future<void> _ask(List<AppPermission> missing) async {
    setState(() => _asking = true);
    try {
      await ref.read(nativeApiProvider).requestPermissions(missing);
    } on Exception {
      if (mounted) showMessage(context, AppLocalizations.of(context).saveError);
    }
    ref
      ..invalidate(permissionsProvider)
      ..invalidate(healthProvider);
    if (mounted) setState(() => _asking = false);
  }

  void _open(SystemPage page) {
    final opened = ref.read(nativeApiProvider).openSystemPage(page);
    opened.then((ok) {
      if (!ok && mounted) {
        showMessage(context, AppLocalizations.of(context).pageNotOpened);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final permissions = ref.watch(permissionsProvider);
    final smsEnabled = ref.watch(settingsProvider).value?.smsEnabled ?? true;
    final list = permissions.value ?? const <PermissionInfo>[];

    bool required(AppPermission p) =>
        p == AppPermission.phone ||
        p == AppPermission.callLog ||
        (p == AppPermission.sms && smsEnabled);
    // Notifications are asked together with the required ones.
    final askable = [
      for (final info in list)
        if (info.permission != AppPermission.overlay &&
            info.status == PermissionStatus.denied)
          info.permission,
    ];
    final missingRequired = list.any(
      (info) =>
          required(info.permission) && info.status != PermissionStatus.granted,
    );
    final anyRestricted = list.any(
      (info) => info.status == PermissionStatus.restricted,
    );
    final canAsk = askable.isNotEmpty && !_asking;

    return StepPage(
      title: l10n.permissionsTitle,
      step: widget.step,
      icon: AppIcons.permissions,
      showBack: widget.showBack,
      actions: [
        if (askable.isNotEmpty)
          FilledButton(
            onPressed: canAsk ? () => _ask(askable) : null,
            child: _asking
                ? const ButtonSpinner()
                : Text(l10n.permissionsAllow),
          )
        else
          FilledButton(
            onPressed: permissions.hasValue ? widget.onContinue : null,
            child: Text(
              widget.onSkip == null
                  ? l10n.permissionsDone
                  : l10n.permissionsContinue,
            ),
          ),
        if (widget.onSkip != null && missingRequired)
          TextButton(onPressed: widget.onSkip, child: Text(l10n.notNow)),
      ],
      children: [
        BodyText(l10n.permissionsIntro, secondary: true),
        AsyncView(
          value: permissions,
          onRetry: () => ref.invalidate(permissionsProvider),
          builder: (list) => CardGroup(
            children: [
              for (final info in list)
                _PermissionRow(info: info, onOpen: _open),
            ],
          ),
        ),
        if (anyRestricted) ...[
          const SizedBox(height: AppSpacing.lg),
          RestrictedSteps(onOpenAppInfo: () => _open(SystemPage.appInfo)),
        ],
      ],
    );
  }
}

class _PermissionRow extends ConsumerWidget {
  const _PermissionRow({required this.info, required this.onOpen});

  final PermissionInfo info;
  final ValueChanged<SystemPage> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final (name, why) = permissionTexts(l10n, info.permission);
    final (icon, tone, status) = permissionStatusLook(l10n, info.status);
    final isOverlay = info.permission == AppPermission.overlay;
    final appName = ref.watch(appInfoProvider).value?.name ?? '';

    final action = switch (info.status) {
      PermissionStatus.denied when isOverlay => (
        l10n.permissionTurnOn,
        SystemPage.overlay,
      ),
      PermissionStatus.permanentlyDenied => (
        l10n.permissionOpenSettings,
        info.permission == AppPermission.notifications
            ? SystemPage.notifications
            : SystemPage.appInfo,
      ),
      _ => null,
    };

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBadge(permissionIcon(info.permission)),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: context.text.listTitle),
                      Text(why, style: context.text.secondary),
                      if (isOverlay && info.status != PermissionStatus.granted)
                        Text(
                          l10n.permissionOverlayHint(appName),
                          style: context.text.secondary,
                        ),
                      const SizedBox(height: AppSpacing.sm),
                      FadeSwitch(
                        child: StatusPill(
                          key: ValueKey(info.status),
                          icon: icon,
                          tone: tone,
                          text: status,
                        ),
                      ),
                    ],
                  ),
                ),
                if (action case (final label, final page))
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Semantics(
                      label: '$name: $label',
                      excludeSemantics: true,
                      button: true,
                      child: OutlinedButton(
                        onPressed: () => onOpen(page),
                        child: Text(label),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
