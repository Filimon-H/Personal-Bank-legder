import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/ledger_store.dart';
import '../../data/search.dart';
import '../../models/models.dart';
import '../../util/money.dart';
import '../ledger/txn_tile.dart';

const _inColor = Color(0xFF2E7D32);

/// A month grid with dots on days that have transactions. Tap a day to see
/// its transactions below.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, required this.store});

  final LedgerStore store;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _selected = dayOf(DateTime.now());
  late DateTime _month = DateTime(_selected.year, _selected.month);

  void _showMonth(int offset) => setState(() {
    _month = DateTime(_month.year, _month.month + offset);
    _selected = _month;
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Calendar')),
      body: ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final byDay = <DateTime, List<LedgerTxn>>{};
          for (final t in widget.store.transactions) {
            byDay.putIfAbsent(dayOf(t.occurredAt), () => []).add(t);
          }
          final dayTxns = byDay[_selected] ?? const <LedgerTxn>[];
          int total(bool debit) => dayTxns
              .where((t) => t.isDebit == debit && !t.isOwnTransfer)
              .fold(0, (s, t) => s + t.amountCents + (debit ? t.feeCents : 0));

          return ListView(
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: 'Previous month',
                    onPressed: () => _showMonth(-1),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: Text(
                      DateFormat('MMMM yyyy').format(_month),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Next month',
                    onPressed: () => _showMonth(1),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              _grid(theme, byDay),
              const Divider(),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DateFormat('EEEE, d MMMM').format(_selected),
                      style: theme.textTheme.titleSmall,
                    ),
                    if (dayTxns.isNotEmpty)
                      Text(
                        'In ${formatCents(total(false))} · '
                        'Out ${formatCents(total(true))} ETB',
                        style: theme.textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              if (dayTxns.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: Text('No transactions on this day')),
                ),
              for (final t in dayTxns) TxnTile(store: widget.store, txn: t),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }

  Widget _grid(ThemeData theme, Map<DateTime, List<LedgerTxn>> byDay) {
    final leading = _month.weekday - 1; // weeks start on Monday
    final days = DateTime(_month.year, _month.month + 1, 0).day;
    final today = dayOf(DateTime.now());

    Widget dot(Color color) => Container(
      width: 6,
      height: 6,
      margin: const EdgeInsets.symmetric(horizontal: 1),
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );

    Widget cell(int number) {
      final day = DateTime(_month.year, _month.month, number);
      final txns = byDay[day] ?? const <LedgerTxn>[];
      final selected = day == _selected;
      final label =
          '${DateFormat('d MMMM').format(day)}, '
          '${txns.isEmpty ? 'no transactions' : '${txns.length} transactions'}';
      return Semantics(
        label: label,
        selected: selected,
        button: true,
        excludeSemantics: true,
        child: InkWell(
          key: ValueKey('day-$number'),
          borderRadius: BorderRadius.circular(12),
          onTap: () => setState(() => _selected = day),
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: selected ? theme.colorScheme.primaryContainer : null,
              border: day == today
                  ? Border.all(color: theme.colorScheme.primary)
                  : null,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('$number'),
                const SizedBox(height: 3),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (txns.any((t) => !t.isDebit)) dot(_inColor),
                    if (txns.any((t) => t.isDebit))
                      dot(theme.colorScheme.error),
                    if (txns.isEmpty) const SizedBox(height: 6),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    final cells = <Widget>[
      for (var i = 0; i < leading; i++) const SizedBox(),
      for (var d = 1; d <= days; d++) cell(d),
    ];
    while (cells.length % 7 != 0) {
      cells.add(const SizedBox());
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          Row(
            children: [
              for (final w in ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'])
                Expanded(
                  child: Center(
                    child: Text(w, style: theme.textTheme.labelSmall),
                  ),
                ),
            ],
          ),
          for (var i = 0; i < cells.length; i += 7)
            Row(
              children: [
                for (final c in cells.sublist(i, i + 7)) Expanded(child: c),
              ],
            ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              dot(_inColor),
              Text(' Money in    ', style: theme.textTheme.labelSmall),
              dot(theme.colorScheme.error),
              Text(' Money out', style: theme.textTheme.labelSmall),
            ],
          ),
        ],
      ),
    );
  }
}
