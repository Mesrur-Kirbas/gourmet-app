import 'dart:io';

import 'package:flutter_gourmet_app/core/database/gourmet_database.dart';
import 'package:flutter_gourmet_app/features/collections/cubit/collection_cubit.dart';
import 'package:flutter_gourmet_app/features/collections/repositories/collection_repository.dart';
import 'package:flutter_gourmet_app/features/users/repositories/user_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  test(
    'deleted demo collection stays deleted after reload and user switch',
    () async {
      final temp = await Directory.systemTemp.createTemp(
        'gourmet_collections_',
      );
      final database = GourmetDatabase.forTestingPath(
        path.join(temp.path, 'test.db'),
      );
      final db = await database.database;
      final cubit = CollectionCubit(
        UserRepository(database),
        CollectionRepository(database),
      );
      addTearDown(() async {
        await cubit.close();
        await db.close();
        await temp.delete(recursive: true);
      });

      await cubit.load();
      expect(cubit.state.collections.map((item) => item.name), ['My List']);
      await db.insert('collections', {
        'id': 'demo-tasting-club',
        'owner_id': 'demo-eda',
        'name': 'Hafta Sonu Tatları',
        'color': 1,
        'type': 'collaborative',
        'created_at': '2026-01-02T00:00:00.000Z',
      });
      await db.insert('review_invitations', {
        'id': 'demo-invite-mert',
        'collection_id': 'demo-tasting-club',
        'sender_id': 'demo-eda',
        'recipient_id': 'demo-mert',
        'status': 'pending',
        'created_at': '2026-01-02T00:00:00.000Z',
      });
      await cubit.load();
      final demo = cubit.state.collections.singleWhere(
        (item) => item.id == 'demo-tasting-club',
      );
      expect(await cubit.deleteCollection(demo), isTrue);
      await cubit.switchUser(UserRepository.mert);
      await cubit.switchUser(UserRepository.eda);
      expect(cubit.state.collections.map((item) => item.name), ['My List']);
      expect(await db.query('review_invitations'), isEmpty);
    },
  );
}
