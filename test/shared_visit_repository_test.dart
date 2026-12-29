import 'package:flutter_gourmet_app/core/database/gourmet_database.dart';
import 'package:flutter_gourmet_app/features/logs/models/review_scores.dart';
import 'package:flutter_gourmet_app/features/logs/repositories/log_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  late Database db;
  late LogRepository repository;
  setUp(() async {
    db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    for (final sql in [
      'CREATE TABLE users(id TEXT PRIMARY KEY, display_name TEXT)',
      'CREATE TABLE collections(id TEXT PRIMARY KEY, owner_id TEXT, type TEXT)',
      'CREATE TABLE collection_members(collection_id TEXT, user_id TEXT)',
      'CREATE TABLE places(id TEXT PRIMARY KEY, name TEXT, city TEXT, district TEXT)',
      'CREATE TABLE visits(id TEXT PRIMARY KEY, place_id TEXT, visited_at TEXT)',
      'CREATE TABLE collection_visits(collection_id TEXT, visit_id TEXT)',
      'CREATE TABLE reviews(id TEXT PRIMARY KEY, visit_id TEXT, user_id TEXT, taste REAL, atmosphere REAL, service REAL, value_for_money REAL, hygiene REAL, note TEXT, created_at TEXT, UNIQUE(visit_id, user_id))',
      'CREATE TABLE dish_reviews(id TEXT PRIMARY KEY, review_id TEXT, name TEXT, rating REAL, note TEXT)',
    ]) {
      await db.execute(sql);
    }
    await db.insert('users', {'id': 'a', 'display_name': 'Eda'});
    await db.insert('users', {'id': 'b', 'display_name': 'Mert'});
    await db.insert('collections', {
      'id': 'c',
      'owner_id': 'a',
      'type': 'collaborative',
    });
    await db.insert('collection_members', {
      'collection_id': 'c',
      'user_id': 'b',
    });
    await db.insert('places', {
      'id': 'p',
      'name': 'Pizza',
      'city': 'İstanbul',
      'district': 'Kadıköy',
    });
    await db.insert('visits', {
      'id': 'v',
      'place_id': 'p',
      'visited_at': '2026-01-01T12:00:00.000Z',
    });
    await db.insert('collection_visits', {
      'collection_id': 'c',
      'visit_id': 'v',
    });
    await db.insert('reviews', {
      'id': 'r',
      'visit_id': 'v',
      'user_id': 'a',
      'taste': 9,
      'atmosphere': 8,
      'service': 7,
      'value_for_money': 8,
      'hygiene': 8,
      'note': 'Güzel',
      'created_at': '2026-01-01T12:00:00.000Z',
    });
    repository = LogRepository(GourmetDatabase.forTesting(db));
  });
  tearDown(() async => db.close());

  test('members see the same visit and their separate reviews; outsiders cannot access it', () async {
    final before = await repository.getForCollection(
      collectionId: 'c',
      userId: 'b',
    );
    expect(before.single.visitId, 'v');
    expect(before.single.hasOwnReview, isFalse);
    expect(
      await repository.getForCollection(collectionId: 'c', userId: 'outsider'),
      isEmpty,
    );
    await repository.addReviewToVisit(
      visitId: 'v',
      collectionId: 'c',
      userId: 'b',
      scores: const ReviewScores(
        taste: 6,
        atmosphere: 7,
        service: 8,
        valueForMoney: 9,
        hygiene: 10,
        note: 'Kendi notum',
      ),
      dishes: const [NewDishReview(name: 'Pizza', rating: 8, note: 'İyi')],
    );
    for (final user in ['a', 'b']) {
      final reviews = await repository.visibleReviews(
        collectionId: 'c',
        visitId: 'v',
        userId: user,
      );
      expect(reviews.map((r) => r['user_id']), ['a', 'b']);
      expect(reviews.last['note'], 'Kendi notum');
    }
    expect(
      (await repository.getDishes(visitId: 'v', userId: 'b')).single.name,
      'Pizza',
    );
    expect(
      await repository.visibleReviews(
        collectionId: 'c',
        visitId: 'v',
        userId: 'outsider',
      ),
      isEmpty,
    );
    await expectLater(
      repository.addReviewToVisit(
        visitId: 'v',
        collectionId: 'c',
        userId: 'outsider',
        scores: const ReviewScores(
          taste: 7,
          atmosphere: 7,
          service: 7,
          valueForMoney: 7,
          hygiene: 7,
        ),
      ),
      throwsStateError,
    );
  });
}
