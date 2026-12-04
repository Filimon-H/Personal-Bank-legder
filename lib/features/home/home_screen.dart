import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../data/categories.dart';
import '../../data/ledger_store.dart';
import '../../data/transfers.dart';
import '../../util/money.dart';
import '../common/amount.dart';
import '../common/bank_logo.dart';
import '../common/masked_amount.dart';
import '../describe/describe_sheet.dart';
import '../ledger/txn_tile.dart';
import '../reports/reports_screen.dart' show categoryColor;

/// Overview: total balance (hidden until tapped), this month's in and out,
/// things that need you, accounts, where the money went, recent activity.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.store, required this.onSeeAll});

  final LedgerStore store;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final toDescribe = store.toDescribe;
        return CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              title: Text(DateFormat('MMMM yyyy').format(DateTime.now())),
              actions: [
                PopupMenuButton<String>(
                  tooltip: 'More',
                  onSelected: (_) => _confirmDeleteAll(context),
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete all data'),
                    ),
                  ],
                ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                Space.lg,
                Space.sm,
                Space.lg,
                0,
              ),
              sliver: SliverList.list(
                children: [
                  if (store.transactions.isEmpty) const _EmptyState(),
                  _BalanceCard(store: store),
                  if (toDescribe.isNotEmpty) ...[
                    const SizedBox(height: Space.md),
                    _ToDescribe(
                      count: toDescribe.length,
                      onTap: () =>
                          showDescribeSheet(context, store, toDescribe.first),
                    ),
                  ],
                  for (final pair in store.transferSuggestions.take(3)) ...[
                    const SizedBox(height: Space.md),
                    _TransferCard(store: store, pair: pair),
                  ],
                  if (store.accounts.isNotEmpty) ...[
                    const _SectionTitle('Accounts'),
                    _AccountList(store: store),
                  ],
                  if (store.spendByCategory.isNotEmpty) ...[
                    const _SectionTitle('Spending this month'),
                    _CategoryBreakdown(store: store),
                  ],
                  if (store.transactions.isNotEmpty)
                    _SectionTitle(
                      'Recent',
                      action: TextButton(
                        onPressed: onSeeAll,
                        child: const Text('See all'),
                      ),
                    ),
                ],
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: Space.lg),
              sliver: SliverToBoxAdapter(
                child: store.transactions.isEmpty
                    ? const SizedBox.shrink()
                    : Card(
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            for (final t in store.transactions.take(5))
                              TxnTile(store: store, txn: t),
                          ],
                        ),
                      ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: Space.xl)),
          ],
        );
      },
    );
  }

  Future<void> _confirmDeleteAll(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete all data?'),
        content: const Text(
          'This deletes every saved transaction, account and note from this '
          'app. Your bank SMS stay in your Messages app, so transactions are '
          'imported again on the next scan, without your notes.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) await store.deleteAll();
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: Space.xl, bottom: Space.sm),
      child: Row(
        children: [
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.titleMedium),
          ),
          ?action,
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.md),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(Space.xl),
          child: Column(
            children: [
              Icon(
                Icons.sms_outlined,
                size: 40,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: Space.md),
              Text('No transactions yet', style: theme.textTheme.titleMedium),
              const SizedBox(height: Space.xs),
              Text(
                'Open the SMS tab and allow access. Your bank messages are '
                'added here automatically.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: context.colors.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Total balance (hidden until tapped) with this month's in, out and net.
class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.store});

  final LedgerStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final net = store.monthInCents - store.monthOutCents;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Space.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Total balance',
              style: theme.textTheme.labelLarge?.copyWith(
                color: context.colors.muted,
              ),
            ),
            const SizedBox(height: Space.xs),
            MaskedAmount(
              '${formatCents(store.totalBalanceCents)} ETB',
              label: 'Total balance',
              style: theme.textTheme.displaySmall,
            ),
            const SizedBox(height: Space.lg),
            const Divider(),
            const SizedBox(height: Space.md),
            Row(
              children: [
                _Flow('In', store.monthInCents, isDebit: false),
                _Flow('Out', store.monthOutCents, isDebit: true),
                _Flow('Net', net),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Flow extends StatelessWidget {
  const _Flow(this.label, this.cents, {this.isDebit});

  final String label;
  final int cents;
  final bool? isDebit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium?.copyWith(
              color: context.colors.muted,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Amount(
              cents,
              isDebit: isDebit,
              style: theme.textTheme.titleMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _ToDescribe extends StatelessWidget {
  const _ToDescribe({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.primary.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.lg),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        leading: Icon(Icons.edit_note, color: scheme.primary),
        title: Text('$count to describe'),
        subtitle: const Text('Say what they were for'),
        trailing: Icon(Icons.chevron_right, color: scheme.primary),
      ),
    );
  }
}

class _TransferCard extends StatelessWidget {
  const _TransferCard({required this.store, required this.pair});

  final LedgerStore store;
  final TransferPair pair;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final from = store.accountFor(pair.debit);
    final to = store.accountFor(pair.credit);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          Space.lg,
          Space.lg,
          Space.sm,
          Space.xs,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                BankLogo(from.institution, size: 28),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.xs),
                  child: Icon(
                    Icons.arrow_forward,
                    size: 16,
                    color: context.colors.muted,
                  ),
                ),
                BankLogo(to.institution, size: 28),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Text(
                    'Transfer between your accounts?',
                    style: theme.textTheme.titleSmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Space.sm),
            Text(
              '${formatCents(pair.debit.amountCents)} ETB from '
              '${from.displayName} ${from.maskedNumber} to '
              '${to.displayName} ${to.maskedNumber}, '
              '${formatDay(pair.debit.occurredAt)} '
              '${formatTime(pair.debit.occurredAt)}. If yes, it is not '
              'counted as spending or income.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: context.colors.muted,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => store.decideTransfer(pair, same: false),
                  child: const Text('No'),
                ),
                FilledButton.tonal(
                  onPressed: () => store.decideTransfer(pair, same: true),
                  child: const Text('Yes, my transfer'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Each account: logo, name and number, balance (hidden until tapped), and
/// this month's in and out.
class _AccountList extends StatelessWidget {
  const _AccountList({required this.store});

  final LedgerStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = context.colors.muted;
    return Card(
      child: Column(
        children: [
          for (final (i, a) in store.accounts.indexed) ...[
            if (i > 0) const Divider(indent: 72),
            Padding(
              padding: const EdgeInsets.all(Space.lg),
              child: Row(
                children: [
                  BankLogo(a.institution, size: 42),
                  const SizedBox(width: Space.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          a.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          a.maskedNumber,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      MaskedAmount(
                        '${formatCents(a.balanceCents)} ETB',
                        label: '${a.displayName} balance',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontFeatures: tabular,
                        ),
                      ),
                      const SizedBox(height: 2),
                      _AccountFlow(flow: store.monthFlow(a.id)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// This month's in and out for one account, e.g. "+2,000.00  −8,634.60".
class _AccountFlow extends StatelessWidget {
  const _AccountFlow({required this.flow});

  final ({int inCents, int outCents}) flow;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall
        ?.copyWith(fontFeatures: tabular);
    return Semantics(
      label:
          'This month in ${formatCents(flow.inCents)}, '
          'out ${formatCents(flow.outCents)}',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '+${formatCents(flow.inCents)}',
            style: style?.copyWith(color: context.colors.income),
          ),
          const SizedBox(width: Space.sm),
          Text(
            '−${formatCents(flow.outCents)}',
            style: style?.copyWith(color: context.colors.muted),
          ),
        ],
      ),
    );
  }
}

class _CategoryBreakdown extends StatelessWidget {
  const _CategoryBreakdown({required this.store});

  final LedgerStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rows = store.spendByCategory.take(5).toList();
    final max = rows.first.value;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Column(
          children: [
            for (final r in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: Space.sm),
                child: Row(
                  children: [
                    Icon(
                      categoryByName(r.key)?.icon ?? Icons.help_outline,
                      size: 20,
                      color: context.colors.muted,
                    ),
                    const SizedBox(width: Space.md),
                    SizedBox(
                      width: 104,
                      child: Text(
                        r.key,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(Radii.pill),
                        child: LinearProgressIndicator(
                          value: r.value / max,
                          minHeight: 6,
                          color: categoryColor(r.key, theme.brightness),
                          backgroundColor:
                              theme.colorScheme.surfaceContainerHighest,
                        ),
                      ),
                    ),
                    const SizedBox(width: Space.md),
                    SizedBox(
                      width: 92,
                      child: Text(
                        formatCents(r.value),
                        textAlign: TextAlign.right,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontFeatures: tabular,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
