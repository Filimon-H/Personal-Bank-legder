import 'banks.dart';
import 'parser.dart';

/// What happened to one bank SMS. Kept with the message so ignored and
/// unread messages stay visible instead of silently disappearing.
sealed class SmsOutcome {
  const SmsOutcome();
}

class Parsed extends SmsOutcome {
  const Parsed(this.result);
  final ParsedSms result;
}

/// Deliberately not a transaction: a code, a failed attempt, an advert.
class Ignored extends SmsOutcome {
  const Ignored(this.reason);
  final IgnoreReason reason;
}

/// Looks financial but no parser knows the format yet.
class Unread extends SmsOutcome {
  const Unread();
}

enum IgnoreReason { otp, failed, promotion }

/// Bump when any parser or rule changes, so unread messages get another try.
const parserVersion = 1;

final _otp = RegExp(
  r'\b(otp|one[- ]time (password|code|pin)|verification code|security code)\b',
  caseSensitive: false,
);
final _failed = RegExp(
  r'\b(failed|unsuccessful|declined|insufficient (balance|funds)|could not be (processed|completed)|was not successful)\b',
  caseSensitive: false,
);
// A promotion talks money but reports no balance and no account movement.
final _balance = RegExp(r'\bbalance\b', caseSensitive: false);

SmsOutcome classifySms(String bank, String body) {
  if (_otp.hasMatch(body)) return const Ignored(IgnoreReason.otp);
  if (_failed.hasMatch(body)) return const Ignored(IgnoreReason.failed);
  final parsed = parseSms(bank, body);
  if (parsed != null) return Parsed(parsed);
  if (!_balance.hasMatch(body)) return const Ignored(IgnoreReason.promotion);
  return const Unread();
}
