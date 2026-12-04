import '../models/models.dart' show Direction;

/// What a parser understood from one bank SMS. Money is integer cents.
class ParsedSms {
  const ParsedSms({
    required this.bank,
    required this.direction,
    required this.amountCents,
    required this.account,
    required this.balanceCents,
    this.feeCents = 0,
    this.counterparty,
    this.reference,
    this.occurredAt,
  });

  final String bank;
  final Direction direction;
  final int amountCents; // the principal, without charges
  final int feeCents; // service charge + VAT + other levies
  final int balanceCents;

  /// Last digits of my account; null when the SMS doesn't say (telebirr).
  /// Banks mask the same account differently, so only the tail is kept.
  final String? account;
  final String? counterparty;
  final String? reference;

  /// In UTC. Call toLocal() before showing it. Null when the SMS has no date:
  /// use the time the SMS was sent.
  final DateTime? occurredAt;
}

final _strictAmount = RegExp(
  r'^\d{1,3}(?:,\d{3})*(?:\.\d{1,2})?$|^\d+(?:\.\d{1,2})?$',
);

/// Parses "1,366.05" into 136605 without going through floating point.
/// Throws [FormatException] for anything else (bad commas, 3+ decimals,
/// signs, empty), so a suspicious amount is never silently rounded.
int cents(String s) {
  if (!_strictAmount.hasMatch(s)) {
    throw FormatException('Not a money amount', s);
  }
  final parts = s.replaceAll(',', '').split('.');
  final fraction = parts.length > 1 ? parts[1].padRight(2, '0') : '00';
  return int.parse(parts[0]) * 100 + int.parse(fraction);
}

const money = r'([\d,]+(?:\.\d{1,2})?)';

RegExp pattern(String source) =>
    RegExp(source, caseSensitive: false, dotAll: true);

/// dd/MM/yyyy as written by Ethiopian banks, in East Africa Time (UTC+3).
DateTime eatTime(
  String day,
  String month,
  String year,
  int hour,
  String minute,
  String second,
) => DateTime.utc(
  int.parse(year),
  int.parse(month),
  int.parse(day),
  hour - 3,
  int.parse(minute),
  int.parse(second),
);
