import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/platform/native_api.g.dart';
import '../../core/platform/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/async_states.dart';
import '../../l10n/generated/app_localizations.dart';
import '../history/history_screen.dart' show SearchInput;
import '../../core/widgets/app_icon.dart';

/// Closes with the chosen country code.
Future<String?> showCountrySheet(BuildContext context, String selected) =>
    showModalBottomSheet<String>(
      context: context,
      sheetAnimationStyle: AppMotion.sheet(context),
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.85,
        child: _CountrySheet(selected: selected),
      ),
    );

class _CountrySheet extends ConsumerStatefulWidget {
  const _CountrySheet({required this.selected});

  final String selected;

  @override
  ConsumerState<_CountrySheet> createState() => _CountrySheetState();
}

class _CountrySheetState extends ConsumerState<_CountrySheet> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(Country country) {
    if (_query.isEmpty) return true;
    final query = _query.toLowerCase();
    final digits = query.replaceAll(RegExp(r'\D'), '');
    return country.name.toLowerCase().contains(query) ||
        country.code.toLowerCase() == query ||
        (digits.isNotEmpty && '${country.callingCode}'.startsWith(digits));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.sm),
            SectionHeading(l10n.settingsCountry),
            SearchInput(
              controller: _search,
              hint: l10n.countrySearch,
              onChanged: (text) => setState(() => _query = text.trim()),
              onClear: () {
                _search.clear();
                setState(() => _query = '');
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: AsyncView(
                value: ref.watch(countriesProvider),
                onRetry: () => ref.invalidate(countriesProvider),
                builder: (countries) {
                  final shown = countries.where(_matches).toList();
                  if (shown.isEmpty) return EmptyState(l10n.countryNoMatch);
                  return ListView.builder(
                    itemCount: shown.length,
                    itemBuilder: (context, index) {
                      final country = shown[index];
                      final selected = country.code == widget.selected;
                      return Semantics(
                        selected: selected,
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(country.name),
                          subtitle: Text(
                            '+${country.callingCode}',
                            style: context.text.secondary.tabular,
                          ),
                          trailing: selected
                              ? AppIcon(
                                  AppIcons.check,
                                  color: context.colors.primary,
                                )
                              : null,
                          onTap: () => Navigator.pop(context, country.code),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
