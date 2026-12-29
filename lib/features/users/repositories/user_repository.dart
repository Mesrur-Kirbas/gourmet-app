import 'package:flutter_gourmet_app/core/database/gourmet_database.dart';
import 'package:flutter_gourmet_app/features/users/models/demo_user.dart';
import 'package:sqflite/sqflite.dart';

class UserRepository {
  UserRepository(this._database);

  final GourmetDatabase _database;

  static final DemoUser eda = DemoUser(
    id: 'demo-eda',
    username: 'eda',
    displayName: 'Eda Demir',
    createdAt: DateTime.utc(2026, 1, 1),
  );
  static final DemoUser mert = DemoUser(
    id: 'demo-mert',
    username: 'mert',
    displayName: 'Mert Kaya',
    createdAt: DateTime.utc(2026, 1, 1),
  );
  static List<DemoUser> get demoUsers => [eda, mert];

  Future<void> ensureDemoUsers() async {
    final db = await _database.database;
    for (final user in demoUsers) {
      await db.insert(
        'users',
        user.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }
}
