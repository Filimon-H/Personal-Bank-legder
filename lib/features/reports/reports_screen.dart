import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/categories.dart';
import '../../data/ledger_store.dart';
import '../../data/reports.dart';
import '../../models/models.dart';
import '../../util/money.dart';
import '../../app/theme.dart';
import '../common/bank_logo.dart';

/// Colour per category, fixed so a category keeps its colour in every
/// report. Categories without a slot share "Other" grey.
const _slots = [
  'Food',
  'Groceries',
  'Transport',
  'Rent',
  'Utilities',
  'Airtime',
  'Family',
  'Shopping',
];
const _light = [
  Color(0xFF257DE0),
  Color(0xFFF47230),
  Color(0xFF00B894),
  Color(0xFFF2A600),
  Color(0xFFEE7FAC),
  Color(0xFF008A17),
  Color(0xFF6A4CE2),
  Color(0xFFEC4647),
];
const _dark = [
  Color(0xFF338CED),
  Color(0xFFE76624),
  Color(0xFF00A888),
  Color(0xFFD28E05),
  Color(0xFFE24D8B),
  Color(0xFF0AAC23),
  Color(0xFF9887EF),
  Color(0xFFEB6263),
];

Color categoryColor(String name, Brightness b) {
  final i = _slots.indexOf(name);
  if (i >= 0) return (b == Brightness.dark ? _dark : _light)[i];
  return name == 'Not described'
      ? (b == Brightness.dark
            ? const Color(0xFF474747)
            : const Color(0xFFC2C2C2))
      : (b == Brightness.dark
            ? const Color(0xFF9C9C9C)
            : const Color(0xFF666666));
}

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key, required this.store});

  final LedgerStore store;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  ReportPeriod _period = ReportPeriod.month;
  late DateTime _start = periodStart(_period, DateTime.now());

  void _setPeriod(ReportPeriod p) => setState(() {
    _period = p;
    _start = periodStart(p, DateTime.now());
  });

  String _title() {
    if (_period == ReportPeriod.month) {
      return DateFormat('MMMM yyyy').format(_start);
    }
    final last = shiftPeriod(
      _period,
      _start,
      1,
    ).subtract(const Duration(days: 1));
    return '${DateFormat('d MMM').format(_start)} – '
        '${DateFormat('d MMM yyyy').format(last)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCurrent = _start == periodStart(_period, DateTime.now());
    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final store = widget.store;
          String bankOf(LedgerTxn t) => store.accountFor(t).institution;
          final r = buildReport(_period, _start, store.transactions, bankOf);
          final previous = buildReport(
            _period,
            shiftPeriod(_period, _start, -1),
            store.transactions,
            bankOf,
          );
          return ListView(
            padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.xl),
            children: [
              Center(
                child: SegmentedButton<ReportPeriod>(
                  segments: const [
                    ButtonSegment(
                      value: ReportPeriod.week,
                      label: Text('Week'),
                    ),
                    ButtonSegment(
                      value: ReportPeriod.month,
                      label: Text('Month'),
                    ),
                  ],
                  selected: {_period},
                  onSelectionChanged: (s) => _setPeriod(s.first),
                ),
              ),
              Row(
                children: [
                  IconButton(
                    tooltip: 'Previous',
                    onPressed: () => setState(
                      () => _start = shiftPeriod(_period, _start, -1),
                    ),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: Text(
                      _title(),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Next',
                    onPressed: isCurrent
                        ? null
                        : () => setState(
                            () => _start = shiftPeriod(_period, _start, 1),
                          ),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              _Summary(r),
              _VsPrevious(
                r,
                previous,
                _period == ReportPeriod.week ? 'last week' : 'last month',
              ),
              if (r.count == 0)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: Text('No transactions in this period')),
                )
              else ...[
                if (r.outCents > 0) ...[
                  _heading(context, 'Spending by category'),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(Space.lg),
                      child: _CategoryChart(r),
                    ),
                  ),
                  _heading(
                    context,
                    _period == ReportPeriod.week
                        ? 'Spending per day'
                        : 'Spending per day of the month',
                  ),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        Space.sm,
                        Space.xl,
                        Space.lg,
                        Space.md,
                      ),
                      child: _DailyBars(r, _period),
                    ),
                  ),
                  _heading(context, 'Spending by bank'),
                  Card(
                    child: Column(
                      children: [
                        for (final b in r.byBank)
                          ListTile(
                            leading: BankLogo(b.key, size: 36),
                            title: Text(b.key),
                            trailing: Text(
                              '${formatCents(b.value)} ETB',
                              style: const TextStyle(fontFeatures: tabular),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _heading(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.fromLTRB(0, 24, 0, 8),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

class _Summary extends StatelessWidget {
  const _Summary(this.r);

  final Report r;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget stat(String label, String value) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.labelMedium),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    final avg = r.days == 0 ? 0 : r.outCents ~/ r.days;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                stat('Money in', formatCents(r.inCents)),
                stat('Money out', formatCents(r.outCents)),
                stat(
                  'Net',
                  '${r.netCents < 0 ? '−' : ''}${formatCents(r.netCents.abs())}',
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                stat('Fees', formatCents(r.feeCents)),
                stat('Per day', formatCents(avg)),
                stat('Transactions', '${r.count}'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// "↑ 12% more than last month" — arrow and words, not colour alone.
class _VsPrevious extends StatelessWidget {
  const _VsPrevious(this.r, this.previous, this.name);

  final Report r;
  final Report previous;
  final String name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (previous.outCents == 0 || r.outCents == 0) {
      return const SizedBox(height: Space.sm);
    }
    final change = ((r.outCents - previous.outCents) * 100 / previous.outCents)
        .round();
    final more = change > 0;
    final text = change == 0
        ? 'Spent the same as $name'
        : 'Spent ${change.abs()}% ${more ? 'more' : 'less'} than $name';
    return Padding(
      padding: const EdgeInsets.only(top: Space.md),
      child: Row(
        children: [
          Icon(
            change == 0
                ? Icons.drag_handle
                : more
                ? Icons.north_east
                : Icons.south_east,
            size: 16,
            color: context.colors.muted,
          ),
          const SizedBox(width: Space.xs),
          Expanded(
            child: Text(
              '$text (${formatCents(previous.outCents)} ETB)',
              style: theme.textTheme.bodySmall?.copyWith(
                color: context.colors.muted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pie of spending by category, with a legend that also gives each amount
/// and share (so the chart is never the only way to read the numbers).
class _CategoryChart extends StatefulWidget {
  const _CategoryChart(this.r);

  final Report r;

  @override
  State<_CategoryChart> createState() => _CategoryChartState();
}

class _CategoryChartState extends State<_CategoryChart> {
  int? _touched;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // At most 5 slices; the rest folds into "Other" so slices stay readable.
    final all = widget.r.byCategory;
    final rows = all.length <= 6
        ? all
        : [
            ...all.take(5),
            MapEntry('Other', all.skip(5).fold(0, (s, e) => s + e.value)),
          ];
    final total = widget.r.outCents;
    final b = theme.brightness;
    final touched = _touched == null ? null : rows[_touched!];
    return Column(
      children: [
        SizedBox(
          height: 200,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 62,
                  startDegreeOffset: -90,
                  pieTouchData: PieTouchData(
                    touchCallback: (event, response) => setState(() {
                      final i = response?.touchedSection?.touchedSectionIndex;
                      _touched = (i == null || i < 0) ? null : i;
                    }),
                  ),
                  sections: [
                    for (final (i, e) in rows.indexed)
                      PieChartSectionData(
                        value: e.value.toDouble(),
                        color: categoryColor(e.key, b),
                        radius: i == _touched ? 30 : 24,
                        showTitle: false,
                      ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    touched?.key ?? 'Total spent',
                    style: theme.textTheme.labelMedium,
                  ),
                  Text(
                    formatCents(touched?.value ?? total),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text('ETB', style: theme.textTheme.labelSmall),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        for (final e in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: categoryColor(e.key, b),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  categoryByName(e.key)?.icon ?? Icons.help_outline,
                  size: 18,
                ),
                const SizedBox(width: 6),
                Expanded(child: Text(e.key)),
                Text(
                  '${(e.value * 100 / total).round()}%  ',
                  style: theme.textTheme.bodySmall,
                ),
                SizedBox(
                  width: 96,
                  child: Text(formatCents(e.value), textAlign: TextAlign.right),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Spending per day. Tap a bar for its amount.
class _DailyBars extends StatelessWidget {
  const _DailyBars(this.r, this.period);

  final Report r;
  final ReportPeriod period;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;
    final rest = accent.withValues(alpha: 0.35);
    final today = DateTime.now();
    final todayIndex = DateTime(
      today.year,
      today.month,
      today.day,
    ).difference(r.start).inDays;
    final average = r.days == 0 ? 0.0 : r.outCents / r.days;
    final week = period == ReportPeriod.week;
    String label(int i) {
      final d = DateTime(r.start.year, r.start.month, r.start.day + i);
      return week ? DateFormat('E').format(d) : '${d.day}';
    }

    return SizedBox(
      height: 180,
      child: BarChart(
        BarChartData(
          gridData: FlGridData(
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) => FlLine(
              color: theme.colorScheme.outlineVariant,
              strokeWidth: 0.5,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: const AxisTitles(),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 22,
                getTitlesWidget: (v, meta) {
                  final i = v.toInt();
                  // Months: label every 5th day so labels never collide.
                  if (!week && i % 7 != 0) {
                    return const SizedBox.shrink();
                  }
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(label(i), style: theme.textTheme.labelSmall),
                  );
                },
              ),
            ),
          ),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => theme.colorScheme.inverseSurface,
              getTooltipItem: (group, _, rod, _) => BarTooltipItem(
                '${label(group.x)}\n${formatCents(rod.toY.round())} ETB',
                TextStyle(color: theme.colorScheme.onInverseSurface),
              ),
            ),
          ),
          extraLinesData: ExtraLinesData(
            horizontalLines: [
              if (average > 0)
                HorizontalLine(
                  y: average,
                  color: context.colors.muted,
                  strokeWidth: 1,
                  dashArray: const [4, 4],
                  label: HorizontalLineLabel(
                    show: true,
                    alignment: Alignment.topRight,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: context.colors.muted,
                    ),
                    labelResolver: (_) => 'avg ${formatCents(average.round())}',
                  ),
                ),
            ],
          ),
          barGroups: [
            for (final (i, cents) in r.dailyOut.indexed)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: cents.toDouble(),
                    color: i == todayIndex ? accent : rest,
                    width: week ? 24 : 6,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(week ? 6 : 3),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
