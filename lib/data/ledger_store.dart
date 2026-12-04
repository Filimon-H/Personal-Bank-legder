import 'package:drift/drift.dart';
import 'package:flutter/material.dart';

import '../db/database.dart';
import '../models/models.dart';
import 'sample_data.dart';
import 'transfers.dart';

/// The ledger the screens show. Backed by the database, or by invented
/// sample data for widget tests ([LedgerStore.sample]).
class LedgerStore extends ChangeNotifier {
  LedgerStore(AppDatabase this._db) : accounts = [], transactions = [];

  LedgerStore.sample()
    : _db = null,
      accounts = [...sampleAccounts],
      transactions = buildSampleTransactions()
        ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));

  final AppDatabase? _db;
  List<Account> accounts;
  List<LedgerTxn> transactions;

  /// Pairs you already said yes or no to.
  Set<String> _decided = {};

  List<TransferPair>? _suggestions;

  /// Likely transfers between your own accounts, waiting for your answer.
  /// Worked out once per change, not on every redraw.
  List<TransferPair> get transferSuggestions =>
      _suggestions ??= findTransferPairs(transactions, decided: _decided);

  @override
  void notifyListeners() {
    _suggestions = null;
    super.notifyListeners();
  }

  Account accountFor(LedgerTxn t) =>
      accounts.firstWhere((a) => a.id == t.accountId);

  /// Reads everything again from the database.
  Future<void> reload() async {
    final db = _db;
    if (db == null) return;
    final rows = await (db.select(db.txns).join([
      innerJoin(db.smsMessages, db.smsMessages.id.equalsExp(db.txns.smsId)),
    ])..orderBy([OrderingTerm.desc(db.txns.occurredAt)])).get();
    transactions = [
      for (final row in rows)
        _toTxn(row.readTable(db.txns), row.readTable(db.smsMessages)),
    ];

    // Balance: the newest transaction of each account that states one.
    final balances = <String, int>{};
    for (final t in transactions) {
      if (t.balanceAfterCents case final b?) {
        balances.putIfAbsent(t.accountId, () => b);
      }
    }
    accounts = [
      for (final a in await db.select(db.accounts).get())
        Account(
          id: '${a.id}',
          institution: a.bank,
          maskedNumber: a.tail.isEmpty ? 'Wallet' : '••${a.tail}',
          displayName: a.name,
          balanceCents: balances['${a.id}'] ?? 0,
          color: bankColor(a.bank),
        ),
    ];
    _decided = {
      for (final d in await db.select(db.transferDecisions).get())
        pairKey('${d.debitId}', '${d.creditId}'),
    };
    notifyListeners();
  }

  /// Yes: both sides become an own transfer, left out of income and
  /// spending. No: the pair is not suggested again.
  Future<void> decideTransfer(TransferPair pair, {required bool same}) async {
    _decided.add(pair.key);
    if (same) {
      pair.debit.isOwnTransfer = true;
      pair.credit.isOwnTransfer = true;
    }
    notifyListeners();
    await _db?.decideTransfer(
      int.parse(pair.debit.id),
      int.parse(pair.credit.id),
      confirmed: same,
    );
  }

  LedgerTxn _toTxn(TxnRow t, SmsRow sms) => LedgerTxn(
    id: '${t.id}',
    accountId: '${t.accountId}',
    direction: t.isDebit ? Direction.debit : Direction.credit,
    amountCents: t.amountCents,
    feeCents: t.feeCents,
    balanceAfterCents: t.balanceAfterCents,
    occurredAt: t.occurredAt.toLocal(),
    counterparty: t.counterparty ?? sms.bank,
    reference: t.reference,
    rawSms: sms.body,
    category: t.category,
    description: t.description,
    isOwnTransfer: t.isOwnTransfer,
  );

  List<LedgerTxn> get toDescribe =>
      transactions.where((t) => t.needsDescription).toList();

  Iterable<LedgerTxn> get _thisMonth {
    final now = DateTime.now();
    return transactions.where(
      (t) =>
          t.occurredAt.year == now.year &&
          t.occurredAt.month == now.month &&
          !t.isOwnTransfer,
    );
  }

  /// This month's money in and out for one account (out includes fees;
  /// own transfers are left out, as in the totals).
  ({int inCents, int outCents}) monthFlow(String accountId) {
    var inC = 0, outC = 0;
    for (final t in _thisMonth.where((t) => t.accountId == accountId)) {
      if (t.isDebit) {
        outC += t.amountCents + t.feeCents;
      } else {
        inC += t.amountCents;
      }
    }
    return (inCents: inC, outCents: outC);
  }

  int get monthInCents => _thisMonth
      .where((t) => !t.isDebit)
      .fold(0, (sum, t) => sum + t.amountCents);

  /// Spending includes fees, since fees are real money out.
  int get monthOutCents => _thisMonth
      .where((t) => t.isDebit)
      .fold(0, (sum, t) => sum + t.amountCents + t.feeCents);

  int get totalBalanceCents =>
      accounts.fold(0, (sum, a) => sum + a.balanceCents);

  /// Category name -> cents spent this month, largest first.
  List<MapEntry<String, int>> get spendByCategory {
    final totals = <String, int>{};
    for (final t in _thisMonth.where((t) => t.isDebit)) {
      final key = t.category ?? 'Not described';
      totals[key] = (totals[key] ?? 0) + t.amountCents + t.feeCents;
    }
    return totals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  }

  /// Saves the note on screen at once, then in the database.
  Future<void> describe(
    LedgerTxn t, {
    String? category,
    String? description,
    required bool isOwnTransfer,
  }) async {
    t.category = category;
    t.description = (description == null || description.trim().isEmpty)
        ? null
        : description.trim();
    t.isOwnTransfer = isOwnTransfer;
    notifyListeners();
    await _db?.updateNote(
      int.parse(t.id),
      category: t.category,
      description: t.description,
      isOwnTransfer: t.isOwnTransfer,
    );
  }

  Future<void> deleteAll() async {
    await _db?.deleteAll();
    accounts = [];
    transactions = [];
    _decided = {};
    notifyListeners();
  }
}

Color bankColor(String bank) => switch (bank.toLowerCase()) {
  'cbe' => const Color(0xFF6A1B9A),
  'telebirr' => const Color(0xFF1E88E5),
  'awash' => const Color(0xFFEF6C00),
  'dashen' => const Color(0xFF00695C),
  _ => const Color(0xFF546E7A),
};
