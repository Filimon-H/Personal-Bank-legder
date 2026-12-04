import 'package:another_telephony/telephony.dart';

import '../data/importer.dart';
import '../db/open.dart';
import 'sender_registry.dart';
import 'sms_source.dart';

/// Runs in a separate background copy of the app when an SMS arrives while
/// the app is closed. It shares nothing with the app on screen, so it loads
/// the sender list and opens its own database connection.
@pragma('vm:entry-point')
Future<void> backgroundSmsHandler(SmsMessage message) async {
  try {
    await senderRegistry.load();
    // Personal messages: stop before touching the database.
    if (senderRegistry.bankFor(message.address) == null) return;
    final db = await openEncryptedDatabase();
    try {
      await SmsImporter(db, senderRegistry).importAll([fromIncoming(message)]);
    } finally {
      await db.close();
    }
  } catch (_) {
    // Never log the error: it can quote the message. Nothing is lost, the
    // inbox scan on the next app open imports it.
  }
}

/// A just-received SMS. Its timestamp is when the network sent it.
RawSms fromIncoming(SmsMessage m) => RawSms(
  sender: m.address ?? '(unknown)',
  body: m.body ?? '',
  receivedAt: DateTime.now(),
  sentAt: m.date == null ? null : DateTime.fromMillisecondsSinceEpoch(m.date!),
);
