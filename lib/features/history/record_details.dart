import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/platform/native_api.g.dart';
import '../../core/platform/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/async_states.dart';
import '../../core/widgets/surfaces.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../router.dart';
import 'history_providers.dart';
import 'record_texts.dart';
import 'record_tile.dart';
import '../../core/widgets/app_icon.dart';

Future<void> showRecordSheet(BuildContext context, int recordId) =>
    showModalBottomSheet<void>(
      context: context,
      sheetAnimationStyle: AppMotion.sheet(context),
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            context.pagePadding,
            0,
            context.pagePadding,
            AppSpacing.xl,
          ),
          child: RecordDetails(recordId: recordId),
        ),
      ),
    );

/// Everything about one call, with what can be done about it.
class RecordDetails extends ConsumerStatefulWidget {
  const RecordDetails({super.key, required this.recordId});

  final int recordId;

  @override
  ConsumerState<RecordDetails> createState() => _RecordDetailsState();
}

class _RecordDetailsState extends ConsumerState<RecordDetails> {
  /// The result of the last action, shown here because a snackbar would be
  /// hidden behind the sheet.
  String? _feedback;
  bool _feedbackIsError = false;
  bool _busy = false;

  @override
  void didUpdateWidget(RecordDetails old) {
    super.didUpdateWidget(old);
    if (old.recordId != widget.recordId) _feedback = null;
  }

  Future<void> _run(
    Future<(String, bool)?> Function(NativeApi api) action,
  ) async {
    setState(() => _busy = true);
    (String, bool)? result;
    try {
      result = await action(ref.read(nativeApiProvider));
    } on Exception {
      if (mounted) result = (AppLocalizations.of(context).saveError, true);
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _feedback = result?.$1;
      _feedbackIsError = result?.$2 ?? false;
    });
  }

  void _call(CallRecord record) => _run((api) async {
    final opened = await api.openDialer(record.number);
    return opened ? null : (_l10n.pageNotOpened, true);
  });

  void _sendAgain(CallRecord record) => _run((api) async {
    return switch (await api.resendSms(record.id)) {
      ResendResult.started => (_l10n.resendStarted, false),
      ResendResult.limitReached => (_l10n.resendLimit, true),
      ResendResult.notPossible => (_l10n.resendNotPossible, true),
    };
  });

  void _openWhatsApp(CallRecord record) => _run((api) async {
    final result = await api.openWhatsAppChat(record.id);
    if (result != OpenChatResult.notInstalled) {
      return switch (result) {
        OpenChatResult.opened => null,
        _ => (_l10n.chatNotPossible, true),
      };
    }
    final settings = await ref.read(settingsProvider.future);
    return (
      _l10n.chatNotInstalled(_l10n.whatsAppAppName(settings.whatsAppApp)),
      true,
    );
  });

  void _addTo(CallRecord record, NumberList list) => _run((api) async {
    final response = await api.addNumber(list, record.number, record.name);
    return switch (response.result) {
      AddNumberResult.added => (
        list == NumberList.blocked
            ? _l10n.addedToBlocked
            : _l10n.addedToCustomers,
        false,
      ),
      AddNumberResult.duplicate => (_l10n.addNumberDuplicate, false),
      AddNumberResult.invalid => (_l10n.addNumberInvalid, true),
    };
  });

  AppLocalizations get _l10n => AppLocalizations.of(context);

  @override
  Widget build(BuildContext context) {
    return AsyncView(
      value: ref.watch(recordProvider(widget.recordId)),
      onRetry: () => ref.invalidate(recordProvider(widget.recordId)),
      builder: (record) => record == null
          ? EmptyState(_l10n.detailGone)
          : _details(context, record),
    );
  }

  Widget _details(BuildContext context, CallRecord record) {
    final l10n = _l10n;
    final colors = context.colors;
    final locale = Localizations.localeOf(context).toString();
    final when = DateTime.fromMillisecondsSinceEpoch(record.callTimeMillis);
    final name = record.name?.trim() ?? '';
    final reason = l10n.recordReason(record);
    final canResend = record.smsStatus == SmsStatus.failed && record.canMessage;
    final (icon, tone) = recordOutcome(record);
    final enabled = !_busy;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconBadge(icon, tone: tone, size: 52, circle: true),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      name.isEmpty ? record.number : name,
                      style: context.text.sectionHeading.tabular,
                    ),
                  ),
                  if (record.isBlocked || record.isCustomer) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        if (record.isBlocked)
                          StatusPill(
                            icon: AppIcons.blocked,
                            text: l10n.detailInBlocked,
                          ),
                        if (record.isCustomer)
                          StatusPill(
                            icon: AppIcons.customer,
                            text: l10n.detailInCustomers,
                            tone: Tone.primary,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        CardGroup(
          indent: AppSpacing.lg,
          children: [
            _Field(l10n.detailNumber, record.number, tabular: true),
            _Field(
              l10n.detailCallTime,
              '${DateFormat.yMMMMd(locale).format(when)}, '
              '${DateFormat.jm(locale).format(when)}',
              tabular: true,
            ),
            if (l10n.smsStatus(record.smsStatus) case final sms?)
              _Field(l10n.detailSms, sms),
            if (l10n.whatsAppStatus(record.whatsAppStatus) case final whatsApp?)
              _Field(l10n.detailWhatsApp, whatsApp),
            if (reason != null) _Field(l10n.detailReason, reason),
          ],
        ),
        SmoothSize(
          child: FadeSwitch(
            child: switch (_feedback) {
              final feedback? => Padding(
                key: ValueKey(feedback),
                padding: const EdgeInsets.only(top: AppSpacing.md),
                child: Semantics(
                  liveRegion: true,
                  child: AppCard(
                    color: _feedbackIsError
                        ? colors.errorSoft
                        : colors.successSoft,
                    borderColor: Colors.transparent,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: StatusLabel(
                      icon: _feedbackIsError
                          ? AppIcons.error
                          : AppIcons.success,
                      color: _feedbackIsError ? colors.error : colors.success,
                      text: feedback,
                      style: context.text.body,
                    ),
                  ),
                ),
              ),
              null => const SizedBox(
                key: ValueKey('none'),
                width: double.infinity,
              ),
            },
          ),
        ),
        if (canResend) ...[
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            onPressed: enabled ? () => _sendAgain(record) : null,
            icon: _busy
                ? const ButtonSpinner()
                : const AppIcon(AppIcons.retry, size: 20),
            label: Text(l10n.actionSendAgain),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        CardGroup(
          children: [
            _Action(
              icon: AppIcons.call,
              label: l10n.actionCall,
              onTap: enabled ? () => _call(record) : null,
            ),
            if (record.canMessage) ...[
              _Action(
                icon: AppIcons.chat,
                label: l10n.actionOpenWhatsApp,
                note: l10n.whatsAppSendNote,
                onTap: enabled ? () => _openWhatsApp(record) : null,
              ),
              if (!record.isBlocked)
                _Action(
                  icon: AppIcons.blocked,
                  label: l10n.actionBlock,
                  onTap: enabled
                      ? () => _addTo(record, NumberList.blocked)
                      : null,
                ),
              if (!record.isCustomer)
                _Action(
                  icon: AppIcons.addCustomer,
                  label: l10n.actionCustomer,
                  onTap: enabled
                      ? () => _addTo(record, NumberList.customers)
                      : null,
                ),
            ],
          ],
        ),
      ],
    );
  }
}

class _Field extends StatelessWidget {
  const _Field(this.label, this.value, {this.tabular = false});

  final String label;
  final String value;
  final bool tabular;

  @override
  Widget build(BuildContext context) {
    final style = context.text.body;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: context.text.secondary),
            Text(value, style: tabular ? style.tabular : style),
          ],
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.icon,
    required this.label,
    required this.onTap,
    this.note,
  });

  final AppIcons icon;
  final String label;
  final String? note;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final colors = context.colors;
    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: enabled,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              child: Row(
                children: [
                  IconBadge(icon, tone: enabled ? Tone.primary : Tone.neutral),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: context.text.label.copyWith(
                            color: enabled
                                ? colors.primary
                                : colors.secondaryText,
                          ),
                        ),
                        if (note != null)
                          Text(note!, style: context.text.secondary),
                      ],
                    ),
                  ),
                  AppIcon(
                    AppIcons.chevron,
                    color: colors.secondaryText,
                    size: 20,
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

/// True when History shows the details next to the list.
bool isTwoPane(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= AppSizes.detailBreakpoint;

/// Opens the details of a record: in a sheet on phones, next to the History
/// list on wide screens.
class TappableRecordTile extends ConsumerWidget {
  const TappableRecordTile({super.key, required this.record});

  final CallRecord record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final twoPane = isTwoPane(context);
    return RecordTile(
      record: record,
      selected: twoPane && ref.watch(selectedRecordProvider) == record.id,
      onTap: () {
        if (!twoPane) {
          showRecordSheet(context, record.id);
          return;
        }
        ref.read(selectedRecordProvider.notifier).select(record.id);
        // From Home, the details open in History.
        context.go(Routes.history);
      },
    );
  }
}
