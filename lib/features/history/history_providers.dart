import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/platform/native_api.g.dart';
import '../../core/platform/providers.dart';

final latestRecordsProvider = FutureProvider<List<CallRecord>>((ref) {
  ref.refreshOn(DataChange.records);
  return ref
      .watch(nativeApiProvider)
      .getRecords(RecordQuery(filter: RecordFilter.all, search: '', limit: 5));
});

class HistoryFilter extends Notifier<RecordFilter> {
  @override
  RecordFilter build() => RecordFilter.all;

  void select(RecordFilter filter) => state = filter;
}

final historyFilterProvider = NotifierProvider<HistoryFilter, RecordFilter>(
  HistoryFilter.new,
);

class HistorySearch extends Notifier<String> {
  @override
  String build() => '';

  void change(String text) => state = text.trim();
}

final historySearchProvider = NotifierProvider<HistorySearch, String>(
  HistorySearch.new,
);

class HistoryLimit extends Notifier<int> {
  static const pageSize = 50;

  @override
  int build() {
    // A new filter or search starts again with one page.
    ref
      ..watch(historyFilterProvider)
      ..watch(historySearchProvider);
    return pageSize;
  }

  void showOlder() => state += pageSize;
}

final historyLimitProvider = NotifierProvider<HistoryLimit, int>(
  HistoryLimit.new,
);

typedef HistoryPage = ({List<CallRecord> records, bool hasOlder});

final historyProvider = FutureProvider<HistoryPage>((ref) async {
  ref
    ..refreshOn(DataChange.records)
    ..refreshOn(DataChange.numbers);
  final limit = ref.watch(historyLimitProvider);
  // One extra record tells if there are older ones.
  final records = await ref
      .watch(nativeApiProvider)
      .getRecords(
        RecordQuery(
          filter: ref.watch(historyFilterProvider),
          search: ref.watch(historySearchProvider),
          limit: limit + 1,
        ),
      );
  return (
    records: records.take(limit).toList(),
    hasOlder: records.length > limit,
  );
});

/// One record, kept up to date while its details are open. Null once deleted.
final recordProvider = FutureProvider.family<CallRecord?, int>((ref, id) {
  ref
    ..refreshOn(DataChange.records)
    ..refreshOn(DataChange.numbers);
  return ref.watch(nativeApiProvider).getRecord(id);
});

/// The record shown next to the list on wide screens.
class SelectedRecord extends Notifier<int?> {
  @override
  int? build() => null;

  void select(int? id) => state = id;
}

final selectedRecordProvider = NotifierProvider<SelectedRecord, int?>(
  SelectedRecord.new,
);
