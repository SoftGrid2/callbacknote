import '../../core/platform/native_api.g.dart';

typedef DayGroup = ({DateTime day, List<CallRecord> records});

/// Splits records, newest first, into one group for each calendar day.
List<DayGroup> groupByDay(List<CallRecord> records) {
  final groups = <DayGroup>[];
  for (final record in records) {
    final time = DateTime.fromMillisecondsSinceEpoch(record.callTimeMillis);
    final day = DateTime(time.year, time.month, time.day);
    if (groups.isEmpty || groups.last.day != day) {
      groups.add((day: day, records: []));
    }
    groups.last.records.add(record);
  }
  return groups;
}

/// Whole calendar days between two days. Safe when a day has 23 or 25 hours.
int daysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
