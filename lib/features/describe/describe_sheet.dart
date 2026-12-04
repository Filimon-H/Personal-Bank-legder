import 'package:flutter/material.dart';

import '../../data/categories.dart';
import '../../data/ledger_store.dart';
import '../../models/models.dart';
import '../../util/money.dart';

Future<void> showDescribeSheet(
  BuildContext context,
  LedgerStore store,
  LedgerTxn txn,
) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => DescribeSheet(store: store, txn: txn),
  );
}

/// The "What was this for?" sheet.
class DescribeSheet extends StatefulWidget {
  const DescribeSheet({super.key, required this.store, required this.txn});

  final LedgerStore store;
  final LedgerTxn txn;

  @override
  State<DescribeSheet> createState() => _DescribeSheetState();
}

class _DescribeSheetState extends State<DescribeSheet> {
  late final _text = TextEditingController(text: widget.txn.description);
  late String? _category = widget.txn.category;
  late bool _ownTransfer = widget.txn.isOwnTransfer;
  bool _showSms = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    widget.store.describe(
      widget.txn,
      category: _category,
      description: _text.text,
      isOwnTransfer: _ownTransfer,
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.txn;
    final account = widget.store.accountFor(t);
    final theme = Theme.of(context);
    final relevant = categories.where(
      (c) =>
          c.isIncome == !t.isDebit || c.name == 'Other' || c.name == _category,
    );

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              formatSigned(t.amountCents, isDebit: t.isDebit),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${t.isDebit ? 'To' : 'From'} ${t.counterparty} · ${account.displayName}',
              style: theme.textTheme.bodyLarge,
            ),
            Text(
              '${formatDay(t.occurredAt)}, ${formatTime(t.occurredAt)}'
              '${t.feeCents > 0 ? ' · fee ${formatCents(t.feeCents)}' : ''}'
              '${t.reference != null ? ' · ${t.reference}' : ''}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _text,
              autofocus: t.needsDescription,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'What was this for?',
                hintText: 'e.g. Lunch with Sara',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 16),
            Text('Category', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in relevant)
                  ChoiceChip(
                    avatar: Icon(c.icon, size: 18),
                    label: Text(c.name),
                    selected: _category == c.name,
                    onSelected: (on) =>
                        setState(() => _category = on ? c.name : null),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Transfer between my own accounts'),
              subtitle: const Text("Not counted as spending or income"),
              value: _ownTransfer,
              onChanged: (v) => setState(() => _ownTransfer = v),
            ),
            TextButton.icon(
              onPressed: () => setState(() => _showSms = !_showSms),
              icon: Icon(_showSms ? Icons.expand_less : Icons.sms_outlined),
              label: Text(_showSms ? 'Hide original SMS' : 'Show original SMS'),
            ),
            if (_showSms)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(t.rawSms, style: theme.textTheme.bodySmall),
              ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(onPressed: _save, child: const Text('Save')),
            ),
          ],
        ),
      ),
    );
  }
}
