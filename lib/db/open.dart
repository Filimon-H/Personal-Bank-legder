import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'database.dart';

const _keyName = 'ledger_db_key';

/// Opens the ledger, encrypted with a random key kept in the Android
/// Keystore. The key never leaves the phone and is never written in code.
Future<AppDatabase> openEncryptedDatabase() async {
  final storage = const FlutterSecureStorage();
  var key = await storage.read(key: _keyName);
  if (key == null) {
    key = randomKey();
    await storage.write(key: _keyName, value: key);
  }
  final dir = await getApplicationSupportDirectory();
  return AppDatabase(
    encryptedExecutor(File(p.join(dir.path, 'ledger.db')), key),
  );
}

/// 32 random bytes as hex.
String randomKey() {
  final random = Random.secure();
  return List.generate(
    32,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

QueryExecutor encryptedExecutor(File file, String key) {
  if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(key)) {
    throw ArgumentError('Database key must be 64 hex characters');
  }
  return NativeDatabase.createInBackground(
    file,
    setup: (db) {
      db.execute("PRAGMA key = '$key'");
      // Fails here, not later, if the key is wrong or encryption is missing.
      final cipher = db.select('PRAGMA cipher');
      if (cipher.isEmpty) {
        throw StateError('SQLite was built without encryption');
      }
      db.execute('SELECT count(*) FROM sqlite_master');
      db.execute('PRAGMA journal_mode = WAL');
      db.execute('PRAGMA busy_timeout = 5000');
    },
  );
}
