import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../data/categories.dart';
import '../../data/ledger_store.dart';
import '../../models/models.dart';
import '../../util/money.dart';
import '../common/amount.dart';
import '../common/bank_logo.dart';
import '../describe/describe_sheet.dart';

/// One transaction: bank logo (with a small category badge), who, what it
/// was for, and the amount with its time. 72dp tall, no dividers.
class TxnTile extends StatelessWidget {
  const TxnTile({super.key, required this.store, required this.txn});

  final LedgerStore store;
  final LedgerTxn txn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final account = store.accountFor(txn);
    final category = categoryByName(txn.category);
    final needs = txn.needsDescription;
    final muted = context.colors.muted;

    final note = needs
        ? 'Add a note'
        : [
            txn.description ?? txn.category,
            if (txn.isOwnTransfer) 'Own transfer',
          ].whereType<String>().join(' · ');

    return InkWell(
      onTap: () => showDescribeSheet(context, store, txn),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.lg,
          vertical: Space.md,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 44,
              height: 44,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  BankLogo(account.institution, size: 42),
                  if (!needs)
                    Positioned(
                      right: -4,
                      bottom: -4,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: scheme.surface,
                          shape: BoxShape.circle,
                          border: Border.all(color: context.colors.hairline),
                        ),
                        child: Icon(
                          txn.isOwnTransfer
                              ? Icons.swap_horiz
                              : category?.icon ?? Icons.receipt_long,
                          size: 12,
                          color: muted,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    txn.counterparty,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      if (needs) ...[
                        Icon(Icons.edit_note, size: 16, color: scheme.primary),
                        const SizedBox(width: 2),
                      ],
                      Flexible(
                        child: Text(
                          note,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: needs ? scheme.primary : muted,
                            fontWeight: needs ? FontWeight.w600 : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: Space.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Amount(
                  txn.amountCents,
                  isDebit: txn.isDebit,
                  muted: txn.isOwnTransfer,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${account.institution} · ${formatTime(txn.occurredAt)}',
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
