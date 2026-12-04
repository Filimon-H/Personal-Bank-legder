import '../models/models.dart';

/// A money-out and a money-in that look like the same transfer between two
/// of your own accounts.
class TransferPair {
  const TransferPair(this.debit, this.credit);

  final LedgerTxn debit;
  final LedgerTxn credit;

  String get key => pairKey(debit.id, credit.id);
}

String pairKey(String debitId, String creditId) => '$debitId>$creditId';

/// How far apart the two SMS may be. Bank and wallet alerts for one transfer
/// usually arrive within a minute; this allows for slow delivery.
const transferWindow = Duration(minutes: 30);

/// Finds likely own transfers: same principal amount, opposite directions,
/// different accounts, close in time. Fees are left out of the comparison
/// because only the sender pays them. Pairs already decided ([decided]) or
/// already marked are skipped; each transaction is used at most once, and
/// the closest-in-time candidate wins.
List<TransferPair> findTransferPairs(
  List<LedgerTxn> transactions, {
  Set<String> decided = const {},
}) {
  final open = transactions.where((t) => !t.isOwnTransfer).toList();
  final candidates = <(Duration, TransferPair)>[];
  for (final debit in open.where((t) => t.isDebit)) {
    for (final credit in open.where((t) => !t.isDebit)) {
      if (credit.accountId == debit.accountId) continue;
      if (credit.amountCents != debit.amountCents) continue;
      final gap = credit.occurredAt.difference(debit.occurredAt).abs();
      if (gap > transferWindow) continue;
      if (decided.contains(pairKey(debit.id, credit.id))) continue;
      candidates.add((gap, TransferPair(debit, credit)));
    }
  }
  candidates.sort((a, b) => a.$1.compareTo(b.$1));

  final used = <String>{};
  final pairs = <TransferPair>[];
  for (final (_, pair) in candidates) {
    if (used.contains(pair.debit.id) || used.contains(pair.credit.id)) {
      continue;
    }
    used.addAll([pair.debit.id, pair.credit.id]);
    pairs.add(pair);
  }
  return pairs;
}
