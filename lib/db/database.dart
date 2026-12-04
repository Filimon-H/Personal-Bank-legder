import 'package:drift/drift.dart';

part 'database.g.dart';

/// One bank account or wallet. [tail] is the last digits of the account
/// number ('' for wallets whose SMS name no account, like telebirr).
@DataClassName('AccountRow')
class Accounts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get bank => text()();
  TextColumn get tail => text().withDefault(const Constant(''))();
  TextColumn get name => text()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {bank, tail},
  ];
}

/// Every bank SMS seen, whatever happened to it, so unread ones can be
/// parsed again after a parser update and nothing disappears silently.
@DataClassName('SmsRow')
class SmsMessages extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get sender => text()();
  TextColumn get body => text()();
  DateTimeColumn get receivedAt => dateTime()();
  DateTimeColumn get sentAt => dateTime().nullable()();

  /// Same sender and same text means the same alert, whichever way it
  /// arrived (inbox scan or live listener) and whenever.
  TextColumn get dedupeKey => text().unique()();
  TextColumn get bank => text()();

  /// parsed | ignored | unread | duplicate
  TextColumn get outcome => text()();
  TextColumn get ignoreReason => text().nullable()();
  IntColumn get parserVersion => integer()();
}

@DataClassName('TxnRow')
class Txns extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get smsId => integer().unique().references(SmsMessages, #id)();
  IntColumn get accountId => integer().references(Accounts, #id)();
  BoolColumn get isDebit => boolean()();
  IntColumn get amountCents => integer()();
  IntColumn get feeCents => integer().withDefault(const Constant(0))();
  IntColumn get balanceAfterCents => integer().nullable()();
  TextColumn get counterparty => text().nullable()();
  TextColumn get reference => text().nullable()();
  DateTimeColumn get occurredAt => dateTime()();
  TextColumn get category => text().nullable()();
  TextColumn get description => text().nullable()();
  BoolColumn get isOwnTransfer =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

/// Your answer to "is this a transfer between your own accounts?", so a pair
/// you rejected is never suggested again.
@DataClassName('TransferDecisionRow')
class TransferDecisions extends Table {
  IntColumn get debitId => integer().references(Txns, #id)();
  IntColumn get creditId => integer().references(Txns, #id)();
  BoolColumn get confirmed => boolean()();

  @override
  Set<Column> get primaryKey => {debitId, creditId};
}

@DriftDatabase(tables: [Accounts, SmsMessages, Txns, TransferDecisions])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(transferDecisions);
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> updateNote(
    int txnId, {
    String? category,
    String? description,
    required bool isOwnTransfer,
  }) {
    return (update(txns)..where((t) => t.id.equals(txnId))).write(
      TxnsCompanion(
        category: Value(category),
        description: Value(description),
        isOwnTransfer: Value(isOwnTransfer),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Marks both sides as an own transfer (or records a "no").
  Future<void> decideTransfer(
    int debitId,
    int creditId, {
    required bool confirmed,
  }) => transaction(() async {
    await into(transferDecisions).insertOnConflictUpdate(
      TransferDecisionsCompanion.insert(
        debitId: debitId,
        creditId: creditId,
        confirmed: confirmed,
      ),
    );
    if (confirmed) {
      await (update(txns)..where((t) => t.id.isIn([debitId, creditId]))).write(
        TxnsCompanion(
          isOwnTransfer: const Value(true),
          updatedAt: Value(DateTime.now()),
        ),
      );
    }
  });

  /// Deletes every stored transaction, account, note and SMS copy.
  Future<void> deleteAll() => transaction(() async {
    await delete(transferDecisions).go();
    await delete(txns).go();
    await delete(smsMessages).go();
    await delete(accounts).go();
  });
}
