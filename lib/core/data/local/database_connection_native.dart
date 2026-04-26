import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

import 'database_key_store.dart';

QueryExecutor openPlatformDatabaseConnection() {
  return LazyDatabase(() async {
    final documentsDir = await getApplicationDocumentsDirectory();
    final dbFile = File(p.join(documentsDir.path, 'masrofy.sqlite'));
    final key = await DatabaseKeyStore().readOrCreateKey();

    return NativeDatabase.createInBackground(
      dbFile,
      setup: (rawDb) {
        _ensureCipherAvailable(rawDb);
        rawDb.execute("PRAGMA key = '${_escapeSqlString(key)}';");
      },
    );
  });
}

void _ensureCipherAvailable(sqlite.Database database) {
  final hasCipher = database.select('PRAGMA cipher;').isNotEmpty;
  if (!hasCipher) {
    throw StateError(
      'Encrypted SQLite backend is unavailable. Check sqlite3mc hook setup.',
    );
  }
}

String _escapeSqlString(String source) {
  return source.replaceAll("'", "''");
}
