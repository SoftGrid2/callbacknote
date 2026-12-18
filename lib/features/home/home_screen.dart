import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/platform/native_api.g.dart';
import '../../core/platform/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/async_states.dart';
import '../../core/widgets/surfaces.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../router.dart';
import '../history/history_providers.dart';
import '../history/record_details.dart';
import 'automation_switch.dart';
import 'health_alert.dart';
import 'today_stats_row.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final businessName = ref.watch(settingsProvider).value?.businessName;
    return AppPage(
      title: ref.watch(appInfoProvider).value?.name ?? '',
      subtitle: businessName,
      slivers: [
        SliverList.list(
          children: [
            AsyncView(
              value: ref.watch(settingsProvider),
              onRetry: () => ref.invalidate(settingsProvider),
              loading: const LoadingState(rows: 1),
              builder: (settings) => AutomationSwitch(settings: settings),
            ),
            const HealthAlert(),
            GroupLabel(l10n.homeToday),
            AsyncView(
              value: ref.watch(todayStatsProvider),
              onRetry: () => ref.invalidate(todayStatsProvider),
              loading: const LoadingState(rows: 1),
              builder: (stats) => TodayStatsRow(stats: stats),
            ),
            const SizedBox(height: AppSpacing.md),
            SectionHeading(
              l10n.homeLatest,
              action: TextButton.icon(
                onPressed: () => context.go(Routes.history),
                iconAlignment: IconAlignment.end,
                icon: const AppIcon(AppIcons.chevron, size: 18),
                label: Text(l10n.homeSeeAll),
              ),
            ),
            AsyncView(
              value: ref.watch(latestRecordsProvider),
              onRetry: () => ref.invalidate(latestRecordsProvider),
              builder: (records) => _LatestRecords(records: records),
            ),
          ],
        ),
      ],
    );
  }
}

class _LatestRecords extends StatelessWidget {
  const _LatestRecords({required this.records});

  final List<CallRecord> records;

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) {
      return AppCard(
        child: EmptyState(
          AppLocalizations.of(context).recordsEmpty,
          compact: true,
        ),
      );
    }
    return CardGroup(
      indent: 0,
      children: [
        for (final record in records)
          TappableRecordTile(key: ValueKey(record.id), record: record),
      ],
    );
  }
}
