import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/data/importer.dart';
import 'package:money_tracker/data/ledger_store.dart';
import 'package:money_tracker/data/sample_sms.dart';
import 'package:money_tracker/db/database.dart';
import 'package:money_tracker/db/open.dart';
import 'package:money_tracker/sms/sender_registry.dart';
import 'package:money_tracker/sms/sms_source.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The sample inbox, plus a personal message and an OTP from a bank.
List<RawSms> inbox({DateTime? at}) => [
  for (final (i, s) in sampleSms.indexed)
    RawSms(
      sender: s.sender,
      body: s.body,
      receivedAt: (at ?? DateTime(2026, 12, 4, 12)).add(Duration(minutes: i)),
    ),
  RawSms(
    sender: '+251911000000',
    body: 'See you at 6',
    receivedAt: DateTime(2026, 12, 4),
  ),
  RawSms(
    sender: 'CBE',
    body: 'Your OTP is 482913. Do not share it.',
    receivedAt: DateTime(2026, 12, 4),
  ),
];

void main() {
  late AppDatabase db;
  late SmsImporter importer;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    importer = SmsImporter(db, SenderRegistry());
  });
  tearDown(() => db.close());

  test('imports bank SMS only, and only once', () async {
    final first = await importer.importAll(inbox());
    expect(first.added, sampleSms.length);
    expect(first.ignored, 1); // the OTP
    expect(first.unread, 0);

    // Same messages again, seen at a different time (e.g. by the listener).
    final again = await importer.importAll(inbox(at: DateTime(2026, 12, 5, 9)));
    expect(again.added, 0);
    expect(await db.select(db.txns).get(), hasLength(sampleSms.length));

    final senders = (await db.select(db.smsMessages).get()).map(
      (s) => s.sender,
    );
    expect(senders, isNot(contains('+251911000000'))); // personal SMS not kept
  });

  test('the same reference twice counts once', () async {
    final copy = RawSms(
      sender: '127',
      body: '${sampleSms[0].body} ', // re-sent alert, slightly different text
      receivedAt: DateTime(2026, 12, 4, 13),
    );
    final body = sampleSms[0].body.replaceFirst('Dear Abebe', 'Dear Abebe K.');
    final result = await importer.importAll([
      copy,
      RawSms(sender: '127', body: body, receivedAt: DateTime(2026, 12, 4, 14)),
    ]);
    expect(result.added, 1);
    expect(result.duplicates, 1);
  });

  test('accounts are matched by bank and last digits', () async {
    await importer.importAll(inbox());
    final accounts = await db.select(db.accounts).get();
    // CBE masks the same account as 1****0000 and 1**0000: one account.
    expect(
      accounts.map((a) => '${a.bank} ${a.tail}'),
      unorderedEquals(['CBE 0000', 'telebirr ', 'Dashen 000']),
    );
  });

  test('ledger shows latest balance and keeps notes after restart', () async {
    final dir = await Directory.systemTemp.createTemp('ledger');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/ledger.db');
    final key = randomKey();

    var fileDb = AppDatabase(encryptedExecutor(file, key));
    await SmsImporter(fileDb, SenderRegistry()).importAll(inbox());
    var store = LedgerStore(fileDb);
    await store.reload();

    final cbe = store.accounts.firstWhere((a) => a.institution == 'CBE');
    expect(cbe.balanceCents, 4891875); // the newest CBE message
    await store.describe(
      store.transactions.first,
      category: 'Food',
      description: 'Lunch',
      isOwnTransfer: false,
    );
    final describedId = store.transactions.first.id;
    await fileDb.close();

    // Reopen: same data, encrypted on disk.
    fileDb = AppDatabase(encryptedExecutor(file, key));
    store = LedgerStore(fileDb);
    await store.reload();
    final t = store.transactions.firstWhere((t) => t.id == describedId);
    expect(t.description, 'Lunch');
    expect(t.category, 'Food');
    await fileDb.close();

    final header = String.fromCharCodes((await file.readAsBytes()).take(15));
    expect(header, isNot('SQLite format 3'));

    // The wrong key cannot open it.
    final wrong = AppDatabase(encryptedExecutor(file, randomKey()));
    await expectLater(wrong.select(wrong.txns).get(), throwsA(anything));
    await wrong.close();
  });

  test('unread messages are parsed again after a parser update', () async {
    await db
        .into(db.smsMessages)
        .insert(
          SmsMessagesCompanion.insert(
            sender: 'CBE',
            body: sampleSms[1].body,
            receivedAt: DateTime(2026, 12, 1),
            dedupeKey: 'old',
            bank: 'CBE',
            outcome: 'unread',
            parserVersion: 0,
          ),
        );
    expect(await importer.reparseUnread(), 1);
    expect(await db.select(db.txns).get(), hasLength(1));
    expect(await importer.reparseUnread(), 0);
  });

  test('delete all removes everything', () async {
    await importer.importAll(inbox());
    await db.deleteAll();
    expect(await db.select(db.txns).get(), isEmpty);
    expect(await db.select(db.accounts).get(), isEmpty);
    expect(await db.select(db.smsMessages).get(), isEmpty);
  });

  test('dedupe key ignores spacing but not content', () {
    expect(dedupeKey('CBE', 'a  b\n'), dedupeKey('cbe', 'a b'));
    expect(dedupeKey('CBE', 'a b'), isNot(dedupeKey('CBE', 'a c')));
  });

  test('storing amounts survives the round trip exactly', () async {
    await importer.importAll(inbox());
    final total =
        await (db.selectOnly(db.txns)..addColumns([db.txns.amountCents.sum()]))
            .map((r) => r.read(db.txns.amountCents.sum()))
            .getSingle();
    expect(total, 2000 + 200000 + 530000 + 500000 + 20000 + 200000 + 109800);
  });
}
