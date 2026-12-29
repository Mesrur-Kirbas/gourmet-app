import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class GourmetDatabase {
  GourmetDatabase._() : _testPath = null;
  GourmetDatabase.forTesting(Database database)
    : _testPath = null,
      _database = database;
  GourmetDatabase.forTestingPath(String path) : _testPath = path;

  static final GourmetDatabase instance = GourmetDatabase._();
  Database? _database;
  final String? _testPath;

  Future<Database> get database async {
    final current = _database;
    if (current != null) return current;

    final databasePath =
        _testPath ?? join(await getDatabasesPath(), 'gourmet.db');
    final database = await openDatabase(
      databasePath,
      version: 6,
      onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _createSchema,
      onUpgrade: _upgradeSchema,
    );
    _database = database;
    return database;
  }

  Future<void> _createSchema(Database db, int version) async {
    await _createCoreTables(db);
    await _createLogTables(db);
    await _createDishReviewTable(db);
    await _createWishlistTable(db);
    await _createCollaborationTables(db);
    await _ensureInvitationVisitId(db);
  }

  Future<void> _upgradeSchema(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) await _createLogTables(db);
    if (oldVersion < 3) await _createDishReviewTable(db);
    if (oldVersion < 4) await _createWishlistTable(db);
    if (oldVersion < 5) await _createCollaborationTables(db);
    if (oldVersion < 6) {
      await _ensureInvitationVisitId(db);
    }
  }

  Future<void> _ensureInvitationVisitId(DatabaseExecutor db) async {
    final columns = await db.rawQuery('PRAGMA table_info(review_invitations)');
    if (!columns.any((column) => column['name'] == 'visit_id')) {
      await db.execute(
        'ALTER TABLE review_invitations ADD COLUMN visit_id TEXT REFERENCES visits(id) ON DELETE CASCADE',
      );
    }
  }

  Future<void> _createCoreTables(Database db) async {
    await db.execute('''
      CREATE TABLE users(
        id TEXT PRIMARY KEY,
        username TEXT NOT NULL UNIQUE,
        display_name TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE collections(
        id TEXT PRIMARY KEY,
        owner_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
        name TEXT NOT NULL,
        description TEXT,
        color INTEGER NOT NULL,
        type TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE UNIQUE INDEX unique_default_list_per_owner
      ON collections(owner_id) WHERE type = 'defaultList'
    ''');
  }

  Future<void> _createLogTables(Database db) async {
    await db.execute('''
      CREATE TABLE places(
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        city TEXT NOT NULL,
        district TEXT NOT NULL,
        neighborhood TEXT,
        address TEXT,
        category TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE visits(
        id TEXT PRIMARY KEY,
        place_id TEXT NOT NULL REFERENCES places(id) ON DELETE RESTRICT,
        created_by TEXT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
        visited_at TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE reviews(
        id TEXT PRIMARY KEY,
        visit_id TEXT NOT NULL REFERENCES visits(id) ON DELETE CASCADE,
        user_id TEXT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
        taste REAL NOT NULL CHECK(taste >= 0 AND taste <= 10),
        atmosphere REAL NOT NULL CHECK(atmosphere >= 0 AND atmosphere <= 10),
        service REAL NOT NULL CHECK(service >= 0 AND service <= 10),
        value_for_money REAL NOT NULL CHECK(value_for_money >= 0 AND value_for_money <= 10),
        hygiene REAL NOT NULL CHECK(hygiene >= 0 AND hygiene <= 10),
        note TEXT,
        created_at TEXT NOT NULL,
        UNIQUE(visit_id, user_id)
      )
    ''');
    await db.execute('''
      CREATE TABLE collection_visits(
        collection_id TEXT NOT NULL REFERENCES collections(id) ON DELETE CASCADE,
        visit_id TEXT NOT NULL REFERENCES visits(id) ON DELETE CASCADE,
        PRIMARY KEY(collection_id, visit_id)
      )
    ''');
    await db.execute(
      'CREATE INDEX visits_place_date ON visits(place_id, visited_at)',
    );
    await db.execute(
      'CREATE INDEX reviews_user_visit ON reviews(user_id, visit_id)',
    );
  }

  Future<void> _createDishReviewTable(Database db) async {
    await db.execute('''
      CREATE TABLE dish_reviews(
        id TEXT PRIMARY KEY,
        review_id TEXT NOT NULL REFERENCES reviews(id) ON DELETE CASCADE,
        name TEXT NOT NULL,
        rating REAL NOT NULL CHECK(rating >= 0 AND rating <= 10),
        note TEXT,
        price REAL
      )
    ''');
  }

  Future<void> _createWishlistTable(Database db) async {
    await db.execute('''
      CREATE TABLE wishlist_items(
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
        place_id TEXT NOT NULL REFERENCES places(id) ON DELETE CASCADE,
        note TEXT,
        created_at TEXT NOT NULL,
        UNIQUE(user_id, place_id)
      )
    ''');
  }

  Future<void> _createCollaborationTables(Database db) async {
    await db.execute('''
      CREATE TABLE collection_members(
        collection_id TEXT NOT NULL REFERENCES collections(id) ON DELETE CASCADE,
        user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
        PRIMARY KEY(collection_id, user_id)
      )
    ''');
    await db.execute('''
      CREATE TABLE review_invitations(
        id TEXT PRIMARY KEY,
        collection_id TEXT NOT NULL REFERENCES collections(id) ON DELETE CASCADE,
        sender_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
        recipient_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
        status TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }
}
