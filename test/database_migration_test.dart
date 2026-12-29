import 'dart:io';

import 'package:flutter_gourmet_app/core/database/gourmet_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  for (final alreadyHasVisitId in [false, true]) {
    test(
      'v5 migration preserves data when visit_id ${alreadyHasVisitId ? 'exists' : 'is missing'}',
      () async {
        final temp = await Directory.systemTemp.createTemp(
          'gourmet_migration_test_',
        );
        final dbPath = path.join(temp.path, 'migration.db');
        final original = await openDatabase(
          dbPath,
          version: 5,
          onCreate: (db, _) async {
            await db.execute('CREATE TABLE visits (id TEXT PRIMARY KEY)');
            await db.execute(
              'CREATE TABLE review_invitations (id TEXT PRIMARY KEY, status TEXT NOT NULL${alreadyHasVisitId ? ', visit_id TEXT REFERENCES visits(id) ON DELETE CASCADE' : ''})',
            );
            await db.insert('review_invitations', {
              'id': 'existing',
              'status': 'pending',
            });
          },
        );
        await original.close();
        final upgraded = await GourmetDatabase.forTestingPath(dbPath).database;
        final columns = await upgraded.rawQuery(
          'PRAGMA table_info(review_invitations)',
        );
        expect(
          columns.where((column) => column['name'] == 'visit_id'),
          hasLength(1),
        );
        expect(await upgraded.getVersion(), 6);
        expect(
          (await upgraded.query('review_invitations')).single['status'],
          'pending',
        );
        await upgraded.close();
        await temp.delete(recursive: true);
      },
    );
  }
}
