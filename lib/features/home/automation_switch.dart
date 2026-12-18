import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/platform/native_api.g.dart';
import '../../core/platform/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/async_states.dart';
import '../../core/widgets/surfaces.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../router.dart';

/// The main switch. Kotlin checks the business name, messages and permissions
/// before it turns the automation on.
class AutomationSwitch extends ConsumerStatefulWidget {
  const AutomationSwitch({super.key, required this.settings});

  final Settings settings;

  @override
  ConsumerState<AutomationSwitch> createState() => _AutomationSwitchState();
}

class _AutomationSwitchState extends ConsumerState<AutomationSwitch> {
  bool _busy = false;

  Future<void> _set(bool enabled) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    String? problem;
    EnableResult? result;
    try {
      result = await ref.read(nativeApiProvider).setAutomationEnabled(enabled);
      problem = switch (result) {
        EnableResult.needsBusinessName => l10n.enableNeedsBusinessName,
        EnableResult.needsMessage => l10n.enableNeedsMessage,
        EnableResult.needsPermission => null,
        EnableResult.enabled || EnableResult.disabled => null,
      };
    } on Exception {
      problem = l10n.saveError;
    }
    ref
      ..invalidate(settingsProvider)
      ..invalidate(healthProvider);
    if (!mounted) return;
    setState(() => _busy = false);
    if (problem != null) showMessage(context, problem);
    if (result == EnableResult.needsPermission) {
      await context.push(Routes.permissions);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final settings = widget.settings;
    final on = settings.automationEnabled;
    final running = on && (settings.smsEnabled || settings.whatsAppEnabled);
    final onChanged = _busy ? null : _set;
    final duration = AppMotion.of(context);
    // With very large text the words need the room more than the icon.
    final largeText = MediaQuery.textScalerOf(context).scale(10) > 16;

    final foreground = on ? colors.onPrimary : colors.text;
    final secondary = on
        ? colors.onPrimary.withValues(alpha: 0.88)
        : colors.secondaryText;
    final status = !running
        ? l10n.homeOff
        : settings.smsEnabled
        ? l10n.homeRunningSms
        : l10n.homeRunningWhatsApp;

    return MergeSemantics(
      child: AnimatedContainer(
        duration: duration,
        curve: AppMotion.curve,
        decoration: BoxDecoration(
          color: on ? colors.primary : colors.surface,
          borderRadius: AppRadius.card,
          border: Border.all(color: on ? colors.primary : colors.border),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onChanged == null ? null : () => onChanged(!on),
            borderRadius: AppRadius.card,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  if (!largeText) ...[
                    AnimatedContainer(
                      duration: duration,
                      curve: AppMotion.curve,
                      width: 48,
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: on
                            ? colors.onPrimary.withValues(alpha: 0.16)
                            : colors.neutralSoft,
                      ),
                      child: FadeSwitch(
                        alignment: Alignment.center,
                        child: AppIcon(
                          running ? AppIcons.automatic : AppIcons.paused,
                          key: ValueKey(running),
                          size: 24,
                          color: on ? colors.onPrimary : colors.secondaryText,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AnimatedDefaultTextStyle(
                          duration: duration,
                          style: context.text.sectionHeading.copyWith(
                            color: foreground,
                          ),
                          child: Text(l10n.homeAutomation),
                        ),
                        const SizedBox(height: 2),
                        FadeSwitch(
                          child: Text(
                            status,
                            key: ValueKey(status),
                            style: context.text.secondary.copyWith(
                              color: secondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Switch(
                    value: on,
                    onChanged: onChanged,
                    activeThumbColor: colors.primary,
                    activeTrackColor: colors.onPrimary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
