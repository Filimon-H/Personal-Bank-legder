import '../models/models.dart' show Direction;
import 'parser.dart';

/// Returns null when no pattern matches. Patterns are deliberately narrow, so
/// OTPs, promotions and unknown wording never become transactions.
ParsedSms? parseSms(String bank, String body) {
  final text = body.replaceAll(RegExp(r'\s+'), ' ').trim();
  try {
    return _parse(bank, text);
  } on FormatException {
    return null;
  }
}

ParsedSms? _parse(String bank, String text) {
  return switch (bank.toLowerCase()) {
    'telebirr' =>
      _telebirrTransfer(text) ??
          _telebirrReceived(text) ??
          _telebirrPackage(text),
    'cbe' => _cbeTransfer(text) ?? _cbeDebit(text),
    'dashen' => _dashenCredit(text),
    _ => null,
  };
}

// ---- telebirr ----

final _tbTransfer = pattern(
  'You have transferred ETB $money to (.+?) \\(([\\d*]+)\\) on '
  r'(\d{2})/(\d{2})/(\d{4}) (\d{2}):(\d{2}):(\d{2})\. '
  r'Your transaction number is (\w+)\. '
  '(?:The service fee is ETB $money and .*?VAT on the service fee is ETB $money\\. )?'
  'Your current E-Money Account balance is ETB $money',
);

ParsedSms? _telebirrTransfer(String text) {
  final m = _tbTransfer.firstMatch(text);
  if (m == null) return null;
  return ParsedSms(
    bank: 'telebirr',
    direction: Direction.debit,
    amountCents: cents(m[1]!),
    counterparty: m[2],
    account: null,
    occurredAt: eatTime(m[4]!, m[5]!, m[6]!, int.parse(m[7]!), m[8]!, m[9]!),
    reference: m[10],
    feeCents: _sum([m[11], m[12]]),
    balanceCents: cents(m[13]!),
  );
}

final _tbReceived = pattern(
  'You have received ETB $money by transaction number (\\w+) on '
  r'(\d{4})-(\d{2})-(\d{2}) (\d{2}):(\d{2}):(\d{2}) from (.+?) '
  r'to your telebirr Account .+?\. Your current balance is ETB '
  '$money',
);

ParsedSms? _telebirrReceived(String text) {
  final m = _tbReceived.firstMatch(text);
  if (m == null) return null;
  return ParsedSms(
    bank: 'telebirr',
    direction: Direction.credit,
    amountCents: cents(m[1]!),
    reference: m[2],
    // This message writes the date as yyyy-MM-dd, unlike the others.
    occurredAt: eatTime(m[5]!, m[4]!, m[3]!, int.parse(m[6]!), m[7]!, m[8]!),
    counterparty: m[9],
    account: null,
    balanceCents: cents(m[10]!),
  );
}

final _tbPackage = pattern(
  'You have paid ETB $money for package (.+?) purchase made for \\d+ on '
  r'(\d{2})/(\d{2})/(\d{4}) (\d{2}):(\d{2}):(\d{2})\. '
  r'Your transaction number is (\w+)\. '
  'Your current balance is ETB $money',
);

ParsedSms? _telebirrPackage(String text) {
  final m = _tbPackage.firstMatch(text);
  if (m == null) return null;
  return ParsedSms(
    bank: 'telebirr',
    direction: Direction.debit,
    amountCents: cents(m[1]!),
    counterparty: m[2],
    account: null,
    occurredAt: eatTime(m[3]!, m[4]!, m[5]!, int.parse(m[6]!), m[7]!, m[8]!),
    reference: m[9],
    balanceCents: cents(m[10]!),
  );
}

// ---- CBE (no date in the SMS) ----

/// Charges are optional: free transactions have no "Service charge" sentence.
/// Only the stated total is used, so a new levy can't be missed.
final _cbeCharges =
    '(?:Service charge of .*?with total of ETB $money\\. )?'
    'Your current balance is ETB $money';

final _cbeTransferPattern = pattern(
  'You have successfully transferred ETB $money from account ([\\d*]+) '
  'to account ([\\d*]+) \\((.+?)\\)\\. $_cbeCharges',
);

final _cbeDebitPattern = pattern(
  'A debit transaction of ETB $money has occurred on your account '
  '([\\d*]+)\\. $_cbeCharges',
);

/// The receipt link is the only unique ID in a CBE SMS.
final _cbeReceipt = RegExp(r'mbrec\w*\.cbe\.com\.et/([\w-]+)');

ParsedSms? _cbeTransfer(String text) {
  final m = _cbeTransferPattern.firstMatch(text);
  if (m == null) return null;
  return ParsedSms(
    bank: 'CBE',
    direction: Direction.debit,
    amountCents: cents(m[1]!),
    account: _tail(m[2]!),
    counterparty: m[4],
    feeCents: _fee(m[1]!, m[5]),
    balanceCents: cents(m[6]!),
    reference: _cbeReceipt.firstMatch(text)?[1],
  );
}

ParsedSms? _cbeDebit(String text) {
  final m = _cbeDebitPattern.firstMatch(text);
  if (m == null) return null;
  return ParsedSms(
    bank: 'CBE',
    direction: Direction.debit,
    amountCents: cents(m[1]!),
    account: _tail(m[2]!),
    feeCents: _fee(m[1]!, m[3]),
    balanceCents: cents(m[4]!),
    reference: _cbeReceipt.firstMatch(text)?[1],
  );
}

// ---- Dashen ----

final _dashenCreditPattern = pattern(
  "your account '([\\d*]+)' is credited with ETB $money from (.+?) "
  r'Sender Name: (.+?), Phone Number: \d+ on '
  r'(\d{2})/(\d{2})/(\d{4}) at (\d{2}):(\d{2}):(\d{2}) ([AP])M\. '
  'Your current balance is ETB $money',
);

ParsedSms? _dashenCredit(String text) {
  final m = _dashenCreditPattern.firstMatch(text);
  if (m == null) return null;
  final hour = int.parse(m[8]!) % 12 + (m[11]!.toUpperCase() == 'P' ? 12 : 0);
  return ParsedSms(
    bank: 'Dashen',
    direction: Direction.credit,
    account: _tail(m[1]!),
    amountCents: cents(m[2]!),
    counterparty: '${m[4]} (${m[3]})',
    occurredAt: eatTime(m[5]!, m[6]!, m[7]!, hour, m[9]!, m[10]!),
    balanceCents: cents(m[12]!),
  );
}

String _tail(String masked) => masked.split('*').last;

int _sum(List<String?> amounts) =>
    amounts.whereType<String>().fold(0, (s, a) => s + cents(a));

/// Fee from the total charged; 0 when the SMS states no total.
int _fee(String amount, String? total) =>
    total == null ? 0 : cents(total) - cents(amount);
