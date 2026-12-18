import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/platform/native_api.g.dart';
import '../../core/platform/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/async_states.dart';
import '../../core/widgets/surfaces.dart';
import '../../l10n/generated/app_localizations.dart';
import 'day_groups.dart';
import 'history_csv.dart';
import 'history_providers.dart';
import 'record_details.dart';
import '../../core/widgets/app_icon.dart';

enum _MenuAction { export, clear }

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final api = ref.read(nativeApiProvider);
    String? message;
    try {
      final records = await api.getRecords(
        RecordQuery(filter: RecordFilter.all, search: '', limit: 1000000),
      );
      if (records.isEmpty) {
        message = l10n.historyNothingToExport;
      } else {
        final result = await api.saveTextFile(
          historyFileName(DateTime.now()),
          'text/csv',
          historyCsv(records, l10n),
        );
        if (result == SaveFileResult.saved) message = l10n.historyExported;
      }
    } on Exception {
      message = l10n.historyExportFailed;
    }
    if (message != null && context.mounted) showMessage(context, message);
  }

  Future<void> _clear(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      animationStyle: AppMotion.dialog(context),
      builder: (context) => AlertDialog(
        title: Text(l10n.historyClearTitle),
        content: Text(l10n.historyClearBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: context.colors.error,
              foregroundColor: context.colors.onPrimary,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.historyClearConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    var message = l10n.historyCleared;
    try {
      await ref.read(nativeApiProvider).clearHistory();
      ref.read(selectedRecordProvider.notifier).select(null);
    } on Exception {
      message = l10n.saveError;
    }
    if (context.mounted) showMessage(context, message);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final filter = ref.watch(historyFilterProvider);
    final search = ref.watch(historySearchProvider);
    final list = AppPage(
      title: l10n.navHistory,
      actions: [
        PopupMenuButton<_MenuAction>(
          tooltip: l10n.moreOptions,
          icon: const AppIcon(AppIcons.more),
          onSelected: (action) => switch (action) {
            _MenuAction.export => _export(context, ref),
            _MenuAction.clear => _clear(context, ref),
          },
          itemBuilder: (_) => [
            PopupMenuItem(
              value: _MenuAction.export,
              child: _MenuRow(AppIcons.exportFile, l10n.historyExport),
            ),
            PopupMenuItem(
              value: _MenuAction.clear,
              child: _MenuRow(AppIcons.delete, l10n.historyClear),
            ),
          ],
        ),
      ],
      slivers: [
        const SliverToBoxAdapter(child: _SearchField()),
        SliverToBoxAdapter(child: _Filters(selected: filter)),
        ...ref
            .watch(historyProvider)
            .when(
              skipLoadingOnReload: true,
              loading: () => const [
                SliverToBoxAdapter(child: LoadingState(rows: 4)),
              ],
              error: (_, _) => [
                SliverToBoxAdapter(
                  child: ErrorState(
                    onRetry: () => ref.invalidate(historyProvider),
                  ),
                ),
              ],
              data: (page) => [
                if (page.records.isEmpty)
                  SliverToBoxAdapter(
                    child: filter == RecordFilter.all && search.isEmpty
                        ? EmptyState(l10n.recordsEmpty)
                        : EmptyState(
                            l10n.historyNoMatch,
                            icon: AppIcons.search,
                          ),
                  ),
                for (final group in groupByDay(page.records)) ...[
                  SliverToBoxAdapter(
                    child: GroupLabel(_dayLabel(context, group.day)),
                  ),
                  SliverToBoxAdapter(
                    child: CardGroup(
                      indent: 0,
                      children: [
                        for (final record in group.records)
                          TappableRecordTile(
                            key: ValueKey(record.id),
                            record: record,
                          ),
                      ],
                    ),
                  ),
                ],
                if (page.hasOlder)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.lg),
                      child: Center(
                        child: OutlinedButton(
                          onPressed: ref
                              .read(historyLimitProvider.notifier)
                              .showOlder,
                          child: Text(l10n.historyShowOlder),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
      ],
    );
    if (!isTwoPane(context)) return list;
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: (constraints.maxWidth * 0.45).clamp(360, 480),
            child: list,
          ),
          const VerticalDivider(width: 1),
          const Expanded(child: _DetailsPane()),
        ],
      ),
    );
  }

  String _dayLabel(BuildContext context, DateTime day) {
    final l10n = AppLocalizations.of(context);
    return switch (daysBetween(day, DateTime.now())) {
      0 => l10n.historyToday,
      1 => l10n.historyYesterday,
      _ => DateFormat.yMMMMd(
        Localizations.localeOf(context).toString(),
      ).format(day),
    };
  }
}

class _SearchField extends ConsumerStatefulWidget {
  const _SearchField();

  @override
  ConsumerState<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends ConsumerState<_SearchField> {
  late final _text = TextEditingController(
    text: ref.read(historySearchProvider),
  );
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _text.dispose();
    super.dispose();
  }

  void _changed(String text) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 300),
      () => ref.read(historySearchProvider.notifier).change(text),
    );
  }

  void _clear() {
    _debounce?.cancel();
    _text.clear();
    ref.read(historySearchProvider.notifier).change('');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SearchInput(
      controller: _text,
      hint: l10n.historySearch,
      onChanged: _changed,
      onClear: _clear,
    );
  }
}

/// A search box with a clear button.
class SearchInput extends StatelessWidget {
  const SearchInput({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: context.text.body,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: AppSpacing.lg,
            end: AppSpacing.sm,
          ),
          child: AppIcon(
            AppIcons.search,
            size: 20,
            color: context.colors.secondaryText,
          ),
        ),
        prefixIconConstraints: const BoxConstraints(minHeight: 48),
        suffixIcon: ListenableBuilder(
          listenable: controller,
          builder: (context, _) => controller.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: MaterialLocalizations.of(
                    context,
                  ).deleteButtonTooltip,
                  onPressed: onClear,
                  icon: const AppIcon(AppIcons.close, size: 20),
                ),
        ),
      ),
    );
  }
}

class _Filters extends ConsumerWidget {
  const _Filters({required this.selected});

  final RecordFilter selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    String label(RecordFilter filter) => switch (filter) {
      RecordFilter.all => l10n.filterAll,
      RecordFilter.sent => l10n.filterSent,
      RecordFilter.failed => l10n.filterFailed,
      RecordFilter.skipped => l10n.filterSkipped,
    };
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          for (final filter in RecordFilter.values)
            ChoiceChip(
              label: Text(label(filter)),
              selected: filter == selected,
              onSelected: (_) =>
                  ref.read(historyFilterProvider.notifier).select(filter),
            ),
        ],
      ),
    );
  }
}

/// The details next to the list on wide screens.
class _DetailsPane extends ConsumerWidget {
  const _DetailsPane();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedRecordProvider);
    final padding = context.pagePadding;
    return SafeArea(
      left: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              padding,
              AppSpacing.xl,
              padding,
              AppSpacing.xl,
            ),
            child: FadeSwitch(
              child: selected == null
                  ? EmptyState(
                      AppLocalizations.of(context).historySelectHint,
                      icon: AppIcons.history,
                    )
                  : RecordDetails(key: ValueKey(selected), recordId: selected),
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow(this.icon, this.text);

  final AppIcons icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppIcon(icon, size: 20, color: context.colors.secondaryText),
        const SizedBox(width: AppSpacing.md),
        Flexible(child: Text(text)),
      ],
    );
  }
}
