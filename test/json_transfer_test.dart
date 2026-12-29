import 'dart:convert';
import 'dart:io';

import 'package:flutter_gourmet_app/core/database/gourmet_database.dart';
import 'package:flutter_gourmet_app/features/data_transfer/repositories/json_transfer_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  test('invalid JSON is rejected before any database write', () async {
    final repository = JsonTransferRepository(GourmetDatabase.instance);
    await expectLater(
      repository.importJson('{invalid'),
      throwsA(isA<FormatException>()),
    );
  });

  test(
    'JSON round trip preserves relationships and a failed import rolls back',
    () async {
      final temp = await Directory.systemTemp.createTemp('gourmet_json_test_');
      final source = GourmetDatabase.forTestingPath(
        path.join(temp.path, 'source.db'),
      );
      final target = GourmetDatabase.forTestingPath(
        path.join(temp.path, 'target.db'),
      );
      final sourceDb = await source.database;
      final targetDb = await target.database;
      addTearDown(() async {
        await sourceDb.close();
        await targetDb.close();
        await temp.delete(recursive: true);
      });

      await sourceDb.insert('users', {
        'id': 'u1',
        'username': 'eda',
        'display_name': 'Eda',
        'created_at': '2026-01-01',
      });
      await sourceDb.insert('collections', {
        'id': 'c1',
        'owner_id': 'u1',
        'name': 'My List',
        'color': 1,
        'type': 'defaultList',
        'created_at': '2026-01-01',
      });
      final export = await JsonTransferRepository(source).exportJson();
      final importer = JsonTransferRepository(target);
      await importer.importJson(export);
      expect((await targetDb.query('collections')).single['owner_id'], 'u1');
      expect((await targetDb.query('users')).single['username'], 'eda');

      final invalid = jsonEncode({
        'schemaVersion': 1,
        'tables': {
          'users': [
            {
              'id': 'u2',
              'username': 'mert',
              'display_name': 'Mert',
              'created_at': '2026-01-01',
            },
          ],
          'collections': ['not a row'],
        },
      });
      await expectLater(importer.importJson(invalid), throwsFormatException);
      expect(
        await targetDb.query('users', where: 'id = ?', whereArgs: ['u2']),
        isEmpty,
      );
      expect((await targetDb.query('users')).single['id'], 'u1');
      expect((await targetDb.query('collections')).single['id'], 'c1');
    },
  );
}
