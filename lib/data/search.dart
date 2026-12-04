import '../models/models.dart';

/// Search text plus optional date and amount ranges. All conditions must hold.
class TxnQuery {
  const TxnQuery({
    this.text = '',
    this.from,
    this.to,
    this.minCents,
    this.maxCents,
  });

  final String text;
  final DateTime? from; // first day included
  final DateTime? to; // last day included
  final int? minCents;
  final int? maxCents;

  /// Returns a test for one transaction. Call once per search, then apply
  /// the result to every transaction.
  bool Function(LedgerTxn, Account) compile() {
    final q = text.trim().toLowerCase();
    final asAmount = parseAmount(q);
    return (t, account) => _matches(t, account, q, asAmount);
  }

  bool matches(LedgerTxn t, Account account) => compile()(t, account);

  bool _matches(LedgerTxn t, Account account, String q, int? asAmount) {
    final day = dayOf(t.occurredAt);
    if (from != null && day.isBefore(dayOf(from!))) return false;
    if (to != null && day.isAfter(dayOf(to!))) return false;
    if (minCents != null && t.amountCents < minCents!) return false;
    if (maxCents != null && t.amountCents > maxCents!) return false;

    if (q.isEmpty) return true;

    // A number that equals the amount: "1250", "1,250" or "1250.00".
    if (asAmount == t.amountCents) return true;

    return [
      t.counterparty,
      t.description,
      t.category,
      t.reference,
      account.institution,
      account.displayName,
      account.maskedNumber,
      // The other side's account or phone number, as written in the SMS.
      // Only masked numbers, so balances and amounts don't match by accident.
      ..._maskedNumber.allMatches(t.rawSms).map((m) => m[0]),
    ].any((field) => field != null && field.toLowerCase().contains(q));
  }
}

final _maskedNumber = RegExp(r'\d*\*+\d+');

DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

/// "1,250.50" -> 125050. Null if it isn't a number.
int? parseAmount(String s) {
  final value = double.tryParse(s.replaceAll(',', '').trim());
  if (value == null || !value.isFinite || value < 0) return null;
  return (value * 100).round();
}
