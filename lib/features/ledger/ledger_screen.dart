import 'package:flutter/material.dart';

import '../../data/ledger_store.dart';
import '../../data/search.dart';
import '../../models/models.dart';
import '../../util/money.dart';
import '../../app/theme.dart';
import '../common/bank_logo.dart';
import 'txn_tile.dart';

enum _Filter { all, toDescribe, moneyIn, moneyOut }

class LedgerScreen extends StatefulWidget {
  const LedgerScreen({super.key, required this.store});

  final LedgerStore store;

  @override
  State<LedgerScreen> createState() => _LedgerScreenState();
}

class _LedgerScreenState extends State<LedgerScreen> {
  _Filter _filter = _Filter.all;
  String? _bank; // null: all banks
  final _search = TextEditingController();
  final _min = TextEditingController();
  final _max = TextEditingController();
  DateTimeRange? _dates;
  bool _showRanges = false;

  @override
  void dispose() {
    _search.dispose();
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  TxnQuery get _query => TxnQuery(
    text: _search.text,
    from: _dates?.start,
    to: _dates?.end,
    minCents: parseAmount(_min.text),
    maxCents: parseAmount(_max.text),
  );

  bool get _hasRange =>
      _dates != null || _min.text.isNotEmpty || _max.text.isNotEmpty;

  Future<void> _pickDates() async {
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: _dates,
      firstDate: DateTime(2015),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) setState(() => _dates = picked);
  }

  Widget _searchArea() {
    Widget amountField(TextEditingController c, String label) => Expanded(
      child: TextField(
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          isDense: true,
          border: const OutlineInputBorder(),
        ),
        onChanged: (_) => setState(() {}),
      ),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const ValueKey('search'),
                  controller: _search,
                  decoration: InputDecoration(
                    hintText: 'Name, note, account or amount',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.close),
                            onPressed: () => setState(_search.clear),
                          ),
                    isDense: true,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              IconButton(
                tooltip: 'Date and amount range',
                isSelected: _showRanges || _hasRange,
                onPressed: () => setState(() => _showRanges = !_showRanges),
                icon: const Icon(Icons.tune),
              ),
            ],
          ),
          if (_showRanges) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                amountField(_min, 'Min amount'),
                const SizedBox(width: 8),
                amountField(_max, 'Max amount'),
              ],
            ),
            Row(
              children: [
                TextButton.icon(
                  onPressed: _pickDates,
                  icon: const Icon(Icons.date_range),
                  label: Text(
                    _dates == null
                        ? 'Any date'
                        : '${formatDay(_dates!.start)} - ${formatDay(_dates!.end)}',
                  ),
                ),
                const Spacer(),
                if (_hasRange)
                  TextButton(
                    onPressed: () => setState(() {
                      _dates = null;
                      _min.clear();
                      _max.clear();
                    }),
                    child: const Text('Clear'),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  /// One chip per bank you have an account with.
  Widget _bankChips() {
    final banks = {
      for (final a in widget.store.accounts) a.institution,
    }.toList()..sort();
    if (banks.length < 2) return const SizedBox.shrink();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('All banks'),
              selected: _bank == null,
              onSelected: (_) => setState(() => _bank = null),
            ),
          ),
          for (final b in banks)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                key: ValueKey('bank-$b'),
                avatar: BankLogo(b, size: 22),
                label: Text(b),
                selected: _bank == b,
                onSelected: (on) => setState(() => _bank = on ? b : null),
              ),
            ),
        ],
      ),
    );
  }

  bool _matches(LedgerTxn t) => switch (_filter) {
    _Filter.all => true,
    _Filter.toDescribe => t.needsDescription,
    _Filter.moneyIn => !t.isDebit,
    _Filter.moneyOut => t.isDebit,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final query = _query.compile();
        final txns = widget.store.transactions.where((t) {
          final account = widget.store.accountFor(t);
          return _matches(t) &&
              (_bank == null || account.institution == _bank) &&
              query(t, account);
        }).toList();
        // Day groups: a header with the day's spending, then its rows in
        // one card.
        final groups = <(String, List<LedgerTxn>)>[];
        for (final t in txns) {
          final day = formatDay(t.occurredAt);
          if (groups.isEmpty || groups.last.$1 != day) groups.add((day, []));
          groups.last.$2.add(t);
        }
        final filtered =
            _filter != _Filter.all ||
            _bank != null ||
            _search.text.isNotEmpty ||
            _hasRange;
        int sum(bool debit) => txns
            .where((t) => t.isDebit == debit && !t.isOwnTransfer)
            .fold(0, (s, t) => s + t.amountCents + (debit ? t.feeCents : 0));

        final rows = <Widget>[
          if (filtered && txns.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.lg,
                Space.sm,
                Space.lg,
                0,
              ),
              child: Text(
                '${txns.length} found · in ${formatCents(sum(false))} · '
                'out ${formatCents(sum(true))} ETB',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: context.colors.muted,
                  fontFeatures: tabular,
                ),
              ),
            ),
          for (final (day, list) in groups) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.lg,
                Space.lg,
                Space.lg,
                Space.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      day,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: context.colors.muted,
                      ),
                    ),
                  ),
                  Text(
                    '−${formatCents(list.where((t) => t.isDebit && !t.isOwnTransfer).fold(0, (s, t) => s + t.amountCents + t.feeCents))}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: context.colors.muted,
                      fontFeatures: tabular,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.lg),
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (final t in list) TxnTile(store: widget.store, txn: t),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: Space.xl),
        ];

        return Scaffold(
          appBar: AppBar(title: const Text('Activity')),
          body: Column(
            children: [
              _searchArea(),
              _bankChips(),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    for (final (f, label) in [
                      (_Filter.all, 'All'),
                      (
                        _Filter.toDescribe,
                        'To describe (${widget.store.toDescribe.length})',
                      ),
                      (_Filter.moneyIn, 'Money in'),
                      (_Filter.moneyOut, 'Money out'),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(label),
                          selected: _filter == f,
                          onSelected: (_) => setState(() => _filter = f),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: txns.isEmpty
                    ? const Center(child: Text('No matching transactions'))
                    : ListView(children: rows),
              ),
            ],
          ),
        );
      },
    );
  }
}
