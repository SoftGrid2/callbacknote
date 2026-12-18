import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/platform/native_api.g.dart';
import '../../core/platform/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/async_states.dart';
import '../../core/widgets/surfaces.dart';
import '../../l10n/generated/app_localizations.dart';
import '../history/history_screen.dart' show SearchInput;
import 'add_number_dialog.dart';
import 'numbers_providers.dart';
import '../../core/widgets/app_icon.dart';

class NumbersScreen extends StatelessWidget {
  const NumbersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.numbersTitle),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.numbersBlocked),
              Tab(text: l10n.numbersCustomers),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _NumberListTab(list: NumberList.blocked),
            _NumberListTab(list: NumberList.customers),
          ],
        ),
      ),
    );
  }
}

class _NumberListTab extends ConsumerStatefulWidget {
  const _NumberListTab({required this.list});

  final NumberList list;

  @override
  ConsumerState<_NumberListTab> createState() => _NumberListTabState();
}

class _NumberListTabState extends ConsumerState<_NumberListTab>
    with AutomaticKeepAliveClientMixin {
  final _searchText = TextEditingController();
  Timer? _debounce;
  String _search = '';

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchText.dispose();
    super.dispose();
  }

  void _searchChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 300),
      () => setState(() => _search = text.trim()),
    );
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchText.clear();
    setState(() => _search = '');
  }

  Future<void> _add() async {
    final added = await showDialog<bool>(
      context: context,
      animationStyle: AppMotion.dialog(context),
      builder: (_) => AddNumberDialog(
        list: widget.list,
        country: ref.read(defaultCountryNameProvider),
      ),
    );
    if (added == true && _search.isNotEmpty) _clearSearch();
  }

  Future<void> _remove(ListedNumber entry) async {
    final l10n = AppLocalizations.of(context);
    final api = ref.read(nativeApiProvider);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await api.removeNumber(widget.list, entry.number);
    } on Exception {
      if (mounted) showMessage(context, l10n.saveError);
      return;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.numbersRemoved),
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () => api.restoreNumber(widget.list, entry),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context);
    final blocked = widget.list == NumberList.blocked;
    final customerModeOff =
        !blocked &&
        ref.watch(settingsProvider).value?.sendingMode ==
            SendingMode.everyoneExceptBlocked;
    final numbers = ref.watch(
      numbersProvider((list: widget.list, search: _search)),
    );
    final padding = context.pagePadding;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(padding, AppSpacing.lg, padding, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      blocked
                          ? l10n.numbersBlockedHelp
                          : l10n.numbersCustomersHelp,
                      style: context.text.secondary,
                    ),
                    if (customerModeOff) ...[
                      const SizedBox(height: AppSpacing.sm),
                      StatusPill(
                        icon: AppIcons.info,
                        text: l10n.numbersCustomersUnused,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final search = SearchInput(
                          controller: _searchText,
                          hint: l10n.numbersSearch,
                          onChanged: _searchChanged,
                          onClear: _clearSearch,
                        );
                        final add = FilledButton.icon(
                          onPressed: _add,
                          icon: const AppIcon(AppIcons.add, size: 20),
                          label: Text(l10n.numbersAdd),
                        );
                        if (constraints.maxWidth < 520) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: AppSpacing.md,
                            children: [search, add],
                          );
                        }
                        return Row(
                          spacing: AppSpacing.md,
                          children: [
                            Expanded(child: search),
                            add,
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                padding,
                0,
                padding,
                AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
              ),
              sliver: numbers.when(
                skipLoadingOnReload: true,
                loading: () =>
                    const SliverToBoxAdapter(child: LoadingState(rows: 4)),
                error: (_, _) => SliverToBoxAdapter(
                  child: ErrorState(
                    onRetry: () => ref.invalidate(numbersProvider),
                  ),
                ),
                data: (entries) => entries.isEmpty
                    ? SliverToBoxAdapter(
                        child: EmptyState(
                          _search.isNotEmpty
                              ? l10n.numbersNoMatch
                              : blocked
                              ? l10n.numbersEmptyBlocked
                              : l10n.numbersEmptyCustomers,
                          icon: _search.isNotEmpty
                              ? AppIcons.search
                              : blocked
                              ? AppIcons.blocked
                              : AppIcons.customers,
                        ),
                      )
                    : SliverToBoxAdapter(
                        child: CardGroup(
                          children: [
                            for (final entry in entries)
                              _NumberRow(
                                key: ValueKey(entry.number),
                                entry: entry,
                                blocked: blocked,
                                onRemove: () => _remove(entry),
                              ),
                          ],
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NumberRow extends StatelessWidget {
  const _NumberRow({
    super.key,
    required this.entry,
    required this.blocked,
    required this.onRemove,
  });

  final ListedNumber entry;
  final bool blocked;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final label = entry.label?.trim() ?? '';
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.xs,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          IconBadge(
            blocked ? AppIcons.blocked : AppIcons.customer,
            tone: blocked ? Tone.neutral : Tone.primary,
            circle: true,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label.isEmpty ? entry.number : label,
                    style: context.text.listTitle.tabular,
                  ),
                  if (label.isNotEmpty)
                    Text(entry.number, style: context.text.secondary.tabular),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.numbersRemove(label.isEmpty ? entry.number : label),
            onPressed: onRemove,
            icon: AppIcon(AppIcons.delete, color: context.colors.error),
          ),
        ],
      ),
    );
  }
}
