import '../models/models.dart';
import 'search.dart' show dayOf;

enum ReportPeriod { week, month }

/// Totals for one week (Monday to Sunday) or one calendar month.
/// Own transfers are left out; fees count as spending.
class Report {
  Report({required this.start, required this.end});

  final DateTime start; // first day
  final DateTime end; // day after the last day
  int inCents = 0;
  int outCents = 0;
  int feeCents = 0;
  int count = 0;

  /// Category -> spent, largest first. "Not described" when no note yet.
  List<MapEntry<String, int>> byCategory = [];

  /// Bank -> spent, largest first.
  List<MapEntry<String, int>> byBank = [];

  /// Spending per day, one entry per day of the period.
  List<int> dailyOut = [];

  int get netCents => inCents - outCents;
  int get days => dailyOut.length;
}

DateTime periodStart(ReportPeriod p, DateTime d) => switch (p) {
  ReportPeriod.week => dayOf(d).subtract(Duration(days: d.weekday - 1)),
  ReportPeriod.month => DateTime(d.year, d.month),
};

/// Moves [start] by [steps] weeks or months.
DateTime shiftPeriod(ReportPeriod p, DateTime start, int steps) => switch (p) {
  ReportPeriod.week => DateTime(start.year, start.month, start.day + 7 * steps),
  ReportPeriod.month => DateTime(start.year, start.month + steps),
};

Report buildReport(
  ReportPeriod period,
  DateTime start,
  List<LedgerTxn> transactions,
  String Function(LedgerTxn) bankOf,
) {
  final end = shiftPeriod(period, start, 1);
  final report = Report(start: start, end: end);
  final days = _daysBetween(start, end);
  report.dailyOut = List.filled(days, 0);
  final categories = <String, int>{};
  final banks = <String, int>{};

  for (final t in transactions) {
    if (t.isOwnTransfer) continue;
    if (t.occurredAt.isBefore(start) || !t.occurredAt.isBefore(end)) continue;
    report.count++;
    if (!t.isDebit) {
      report.inCents += t.amountCents;
      continue;
    }
    final spent = t.amountCents + t.feeCents;
    report.outCents += spent;
    report.feeCents += t.feeCents;
    final day = _daysBetween(start, dayOf(t.occurredAt));
    report.dailyOut[day] += spent;
    final category = t.category ?? 'Not described';
    categories[category] = (categories[category] ?? 0) + spent;
    final bank = bankOf(t);
    banks[bank] = (banks[bank] ?? 0) + spent;
  }
  int byValue(MapEntry<String, int> a, MapEntry<String, int> b) =>
      b.value.compareTo(a.value);
  report.byCategory = categories.entries.toList()..sort(byValue);
  report.byBank = banks.entries.toList()..sort(byValue);
  return report;
}

/// Whole days from [a] to [b], safe across daylight-saving changes.
int _daysBetween(DateTime a, DateTime b) =>
    (b.difference(a).inHours + 12) ~/ 24;
