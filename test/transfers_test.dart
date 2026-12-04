import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/data/importer.dart';
import 'package:money_tracker/data/ledger_store.dart';
import 'package:money_tracker/data/sample_sms.dart';
import 'package:money_tracker/data/transfers.dart';
import 'package:money_tracker/db/database.dart';
import 'package:money_tracker/db/open.dart';
import 'package:money_tracker/models/models.dart';
import 'package:money_tracker/sms/sender_registry.dart';
import 'package:money_tracker/sms/sms_source.dart';
import 'package:shared_preferences/shared_preferences.dart';

LedgerTxn txn(
  String id,
  String account,
  Direction d,
  int cents,
  DateTime at, {
  bool own = false,
}) => LedgerTxn(
  id: id,
  accountId: account,
  direction: d,
  amountCents: cents,
  occurredAt: at,
  counterparty: id,
  rawSms: '',
  isOwnTransfer: own,
);

final t0 = DateTime(2026, 12, 3, 20, 40);
const out = Direction.debit, inn = Direction.credit;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('matching', () {
    test('pairs same amount, opposite direction, different account', () {
      final pairs = findTransferPairs([
        txn('cbeOut', 'cbe', out, 200000, t0),
        txn('tbIn', 'tb', inn, 200000, t0.add(const Duration(minutes: 1))),
      ]);
      expect(pairs.single.key, 'cbeOut>tbIn');
    });

    test('ignores same account, other amounts and far-apart times', () {
      expect(
        findTransferPairs([
          txn('a', 'cbe', out, 200000, t0),
          txn('b', 'cbe', inn, 200000, t0), // same account
          txn('c', 'tb', inn, 199900, t0), // different amount
          txn('d', 'tb', inn, 200000, t0.add(const Duration(hours: 2))),
        ]),
        isEmpty,
      );
    });

    test('closest in time wins and each side is used once', () {
      final pairs = findTransferPairs([
        txn('out1', 'cbe', out, 5000, t0),
        txn('out2', 'awash', out, 5000, t0.add(const Duration(minutes: 9))),
        txn('in1', 'tb', inn, 5000, t0.add(const Duration(minutes: 10))),
      ]);
      expect(pairs.single.key, 'out2>in1');
    });

    test('a taken credit does not block a later pair', () {
      final pairs = findTransferPairs([
        txn('out1', 'cbe', out, 5000, t0),
        txn('in1', 'tb', inn, 5000, t0.add(const Duration(minutes: 1))),
        txn('in2', 'dashen', inn, 5000, t0.add(const Duration(minutes: 2))),
        txn('out2', 'awash', out, 5000, t0.add(const Duration(minutes: 2))),
      ]);
      expect(
        pairs.map((p) => p.key),
        unorderedEquals(['out1>in1', 'out2>in2']),
      );
    });

    test('skips decided pairs and marked transfers', () {
      final list = [
        txn('a', 'cbe', out, 100, t0),
        txn('b', 'tb', inn, 100, t0),
      ];
      expect(findTransferPairs(list, decided: {'a>b'}), isEmpty);
      list[0].isOwnTransfer = true;
      expect(findTransferPairs(list), isEmpty);
    });
  });

  test(
    'your real CBE to telebirr top-up is suggested, and yes sticks',
    () async {
      final dir = await Directory.systemTemp.createTemp('xfer');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/l.db');
      final key = randomKey();
      // telebirr "received 2,000 from CBE" (sample 5) and a CBE debit of
      // 2,000 a minute earlier (sample 1, which has no date of its own).
      final sent = DateTime.utc(2026, 12, 3, 17, 40);
      var db = AppDatabase(encryptedExecutor(file, key));
      await SmsImporter(db, SenderRegistry()).importAll([
        RawSms(
          sender: 'CBE',
          body: sampleSms[1].body,
          receivedAt: sent,
          sentAt: sent,
        ),
        RawSms(sender: '127', body: sampleSms[5].body, receivedAt: sent),
      ]);
      var store = LedgerStore(db);
      await store.reload();
      final pair = store.transferSuggestions.single;
      expect(pair.debit.amountCents, 200000);

      await store.decideTransfer(pair, same: true);
      expect(store.transferSuggestions, isEmpty);
      await db.close();

      db = AppDatabase(encryptedExecutor(file, key));
      store = LedgerStore(db);
      await store.reload();
      expect(store.transferSuggestions, isEmpty);
      expect(store.transactions.every((t) => t.isOwnTransfer), isTrue);
      await db.close();
    },
  );

  test('no is remembered too', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final at = DateTime(2026, 12, 3, 20, 40);
    await SmsImporter(db, SenderRegistry()).importAll([
      RawSms(sender: 'CBE', body: sampleSms[1].body, receivedAt: at),
      RawSms(sender: '127', body: sampleSms[5].body, receivedAt: at),
    ]);
    final store = LedgerStore(db);
    await store.reload();
    await store.decideTransfer(store.transferSuggestions.single, same: false);
    await store.reload();
    expect(store.transferSuggestions, isEmpty);
    expect(store.transactions.any((t) => t.isOwnTransfer), isFalse);
  });

  test(
    'a long SMS garbled by the listener is fixed by the inbox copy',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final importer = SmsImporter(db, SenderRegistry());
      final body = sampleSms[2].body;
      // Joining parts dropped the space before "Your current balance".
      final garbled = body.replaceFirst('. Your current', '.Your current');
      final live = await importer.importAll([
        RawSms(
          sender: 'CBE',
          body: garbled,
          receivedAt: DateTime(2026, 12, 4, 9),
        ),
      ]);
      expect(live.unread, 1);

      final inbox = await importer.importAll([
        RawSms(
          sender: 'CBE',
          body: body,
          receivedAt: DateTime(2026, 12, 4, 9, 1),
        ),
      ]);
      expect(inbox.added, 1);
      final rows = await db.select(db.smsMessages).get();
      expect(rows.single.outcome, 'parsed');
      expect(rows.single.body, body);
      expect(await db.select(db.txns).get(), hasLength(1));
    },
  );

  test('a version 1 database is upgraded without losing data', () async {
    final dir = await Directory.systemTemp.createTemp('mig');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/l.db');
    final key = randomKey();
    var db = AppDatabase(encryptedExecutor(file, key));
    await SmsImporter(db, SenderRegistry()).importAll([
      RawSms(sender: 'CBE', body: sampleSms[1].body, receivedAt: t0),
    ]);
    // Turn it back into a version 1 database.
    await db.customStatement('DROP TABLE transfer_decisions');
    await db.customStatement('PRAGMA user_version = 1');
    await db.close();

    db = AppDatabase(encryptedExecutor(file, key));
    expect(await db.select(db.txns).get(), hasLength(1));
    expect(await db.select(db.transferDecisions).get(), isEmpty);
    await db.close();
  });
}
