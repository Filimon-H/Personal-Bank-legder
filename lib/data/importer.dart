import 'package:drift/drift.dart';

import '../db/database.dart';
import '../parsing/classify.dart';
import '../parsing/parser.dart';
import '../sms/sender_registry.dart';
import '../sms/sms_source.dart';

class ImportResult {
  int added = 0;
  int duplicates = 0;
  int ignored = 0;
  int unread = 0;

  @override
  String toString() =>
      'added $added, duplicates $duplicates, ignored $ignored, unread $unread';
}

/// Inbox SMS -> sender check -> parser -> dedupe -> account -> database.
/// Safe to run on every app open: messages already stored are skipped.
class SmsImporter {
  SmsImporter(this.db, this.registry);

  final AppDatabase db;
  final SenderRegistry registry;

  Future<ImportResult> importAll(List<RawSms> messages) async {
    final result = ImportResult();
    final bankSms = [
      for (final m in messages)
        if (registry.bankFor(m.sender) case final bank?) (sms: m, bank: bank),
    ]..sort((a, b) => a.sms.receivedAt.compareTo(b.sms.receivedAt));
    if (bankSms.isEmpty) return result;

    await db.transaction(() async {
      final keyQuery = db.selectOnly(db.smsMessages)
        ..addColumns([
          db.smsMessages.id,
          db.smsMessages.dedupeKey,
          db.smsMessages.outcome,
        ]);
      // dedupe key -> (row id, outcome) of the copy already stored
      final known = {
        for (final row in await keyQuery.get())
          row.read(db.smsMessages.dedupeKey)!: (
            id: row.read(db.smsMessages.id)!,
            outcome: row.read(db.smsMessages.outcome)!,
          ),
      };
      final references = await _references();
      final accounts = <String, int>{};

      for (final (:sms, :bank) in bankSms) {
        final key = dedupeKey(sms.sender, sms.body);
        final outcome = classifySms(bank, sms.body);

        if (known[key] case final stored?) {
          // Already stored. A live-listener copy of a long SMS can lose a
          // space where its parts were joined, so it may be unread while the
          // inbox copy reads fine: then keep the inbox text instead.
          if (stored.outcome == 'unread' && outcome is Parsed) {
            await _replaceUnread(stored.id, sms, bank, outcome, accounts);
            known[key] = (id: stored.id, outcome: 'parsed');
            result.added++;
          }
          continue;
        }

        final parsed = outcome is Parsed ? outcome.result : null;
        final refKey = parsed?.reference == null
            ? null
            : '$bank|${parsed!.reference}';
        final isDuplicate = refKey != null && !references.add(refKey);

        final outcomeName = isDuplicate ? 'duplicate' : _name(outcome);
        final smsId = await db
            .into(db.smsMessages)
            .insert(
              SmsMessagesCompanion.insert(
                sender: sms.sender,
                body: sms.body,
                receivedAt: sms.receivedAt,
                sentAt: Value(sms.sentAt),
                dedupeKey: key,
                bank: bank,
                outcome: outcomeName,
                ignoreReason: Value(
                  outcome is Ignored ? outcome.reason.name : null,
                ),
                parserVersion: parserVersion,
              ),
            );

        known[key] = (id: smsId, outcome: outcomeName);
        if (isDuplicate) {
          result.duplicates++;
        } else if (parsed != null) {
          await _saveTxn(smsId, bank, parsed, sms, accounts);
          result.added++;
        } else if (outcome is Ignored) {
          result.ignored++;
        } else {
          result.unread++;
        }
      }
    });
    return result;
  }

  Future<void> _replaceUnread(
    int smsId,
    RawSms sms,
    String bank,
    Parsed outcome,
    Map<String, int> accounts,
  ) async {
    await (db.update(db.smsMessages)..where((s) => s.id.equals(smsId))).write(
      SmsMessagesCompanion(
        body: Value(sms.body),
        outcome: const Value('parsed'),
        parserVersion: const Value(parserVersion),
      ),
    );
    await _saveTxn(smsId, bank, outcome.result, sms, accounts);
  }

  /// Gives unread messages another try after a parser update.
  Future<int> reparseUnread() async {
    final rows =
        await (db.select(db.smsMessages)..where(
              (s) =>
                  s.outcome.equals('unread') &
                  s.parserVersion.isSmallerThanValue(parserVersion),
            ))
            .get();
    var added = 0;
    await db.transaction(() async {
      final accounts = <String, int>{};
      for (final row in rows) {
        final outcome = classifySms(row.bank, row.body);
        await (db.update(
          db.smsMessages,
        )..where((s) => s.id.equals(row.id))).write(
          SmsMessagesCompanion(
            outcome: Value(_name(outcome)),
            ignoreReason: Value(
              outcome is Ignored ? outcome.reason.name : null,
            ),
            parserVersion: const Value(parserVersion),
          ),
        );
        if (outcome is Parsed) {
          final sms = RawSms(
            sender: row.sender,
            body: row.body,
            receivedAt: row.receivedAt,
            sentAt: row.sentAt,
          );
          await _saveTxn(row.id, row.bank, outcome.result, sms, accounts);
          added++;
        }
      }
    });
    return added;
  }

  Future<Set<String>> _references() async {
    final query = db.select(db.txns).join([
      innerJoin(db.accounts, db.accounts.id.equalsExp(db.txns.accountId)),
    ])..where(db.txns.reference.isNotNull());
    return {
      for (final row in await query.get())
        '${row.readTable(db.accounts).bank}|${row.readTable(db.txns).reference}',
    };
  }

  Future<void> _saveTxn(
    int smsId,
    String bank,
    ParsedSms p,
    RawSms sms,
    Map<String, int> accounts,
  ) async {
    final now = DateTime.now();
    await db
        .into(db.txns)
        .insert(
          TxnsCompanion.insert(
            smsId: smsId,
            accountId: await _accountId(bank, p.account ?? '', accounts),
            isDebit: p.direction.name == 'debit',
            amountCents: p.amountCents,
            feeCents: Value(p.feeCents),
            balanceAfterCents: Value(p.balanceCents),
            counterparty: Value(p.counterparty),
            reference: Value(p.reference),
            // The bank's own time when the SMS has one, else when it was sent.
            occurredAt: p.occurredAt ?? sms.sentAt ?? sms.receivedAt,
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  /// Finds the account by bank and last digits, creating it the first time.
  /// An unknown number always gets its own account, never a guessed one.
  Future<int> _accountId(
    String bank,
    String tail,
    Map<String, int> cache,
  ) async {
    final key = '$bank|$tail';
    if (cache[key] case final id?) return id;
    final existing =
        await (db.select(db.accounts)
              ..where((a) => a.bank.equals(bank) & a.tail.equals(tail)))
            .getSingleOrNull();
    final id =
        existing?.id ??
        await db
            .into(db.accounts)
            .insert(
              AccountsCompanion.insert(
                bank: bank,
                tail: Value(tail),
                name: bank, // the card shows the digits separately
              ),
            );
    return cache[key] = id;
  }
}

String _name(SmsOutcome o) => switch (o) {
  Parsed() => 'parsed',
  Ignored() => 'ignored',
  Unread() => 'unread',
};

/// Same sender and same text means the same alert. All whitespace is ignored,
/// because joining the parts of a long SMS can drop or add spaces.
String dedupeKey(String sender, String body) =>
    '${normalizeSender(sender)}|${body.replaceAll(RegExp(r'\s+'), '')}';
