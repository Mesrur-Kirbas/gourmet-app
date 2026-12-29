import 'package:flutter_gourmet_app/core/database/gourmet_database.dart';
import 'package:flutter_gourmet_app/features/logs/models/experience_log.dart';
import 'package:flutter_gourmet_app/features/logs/models/dish_review.dart';
import 'package:flutter_gourmet_app/features/logs/models/deleted_review.dart';
import 'package:flutter_gourmet_app/features/logs/models/review_scores.dart';
import 'package:flutter_gourmet_app/features/logs/models/shared_visit.dart';
import 'package:flutter_gourmet_app/features/logs/models/shared_visit_detail.dart';
import 'package:uuid/uuid.dart';

class NewExperienceLog {
  const NewExperienceLog({
    required this.placeName,
    required this.city,
    required this.district,
    required this.visitedAt,
    required this.taste,
    required this.atmosphere,
    required this.service,
    required this.valueForMoney,
    required this.hygiene,
    this.dishes = const [],
    this.neighborhood,
    this.note,
  });

  final String placeName;
  final String city;
  final String district;
  final String? neighborhood;
  final DateTime visitedAt;
  final double taste;
  final double atmosphere;
  final double service;
  final double valueForMoney;
  final double hygiene;
  final List<NewDishReview> dishes;
  final String? note;
}

class NewDishReview {
  const NewDishReview({required this.name, required this.rating, this.note});
  final String name;
  final double rating;
  final String? note;
}

class LogRepository {
  LogRepository(this._database, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();
  final GourmetDatabase _database;
  final Uuid _uuid;

  Future<void> create({
    required String userId,
    required String collectionId,
    required NewExperienceLog draft,
  }) async {
    final db = await _database.database;
    final now = DateTime.now().toUtc().toIso8601String();
    final placeId = _uuid.v4();
    final visitId = _uuid.v4();
    await db.transaction((transaction) async {
      await transaction.insert('places', {
        'id': placeId,
        'name': draft.placeName.trim(),
        'city': draft.city.trim(),
        'district': draft.district.trim(),
        'neighborhood': _nullable(draft.neighborhood),
        'category': 'restaurant',
      });
      await transaction.insert('visits', {
        'id': visitId,
        'place_id': placeId,
        'created_by': userId,
        'visited_at': draft.visitedAt.toUtc().toIso8601String(),
        'created_at': now,
      });
      final reviewId = _uuid.v4();
      await transaction.insert('reviews', {
        'id': reviewId,
        'visit_id': visitId,
        'user_id': userId,
        'taste': draft.taste,
        'atmosphere': draft.atmosphere,
        'service': draft.service,
        'value_for_money': draft.valueForMoney,
        'hygiene': draft.hygiene,
        'note': _nullable(draft.note),
        'created_at': now,
      });
      for (final dish in draft.dishes.where(
        (item) => item.name.trim().isNotEmpty,
      )) {
        await transaction.insert('dish_reviews', {
          'id': _uuid.v4(),
          'review_id': reviewId,
          'name': dish.name.trim(),
          'rating': dish.rating,
          'note': _nullable(dish.note),
        });
      }
      await transaction.insert('collection_visits', {
        'collection_id': collectionId,
        'visit_id': visitId,
      });
      final members = await transaction.query(
        'collection_members',
        columns: ['user_id'],
        where: 'collection_id = ? AND user_id != ?',
        whereArgs: [collectionId, userId],
      );
      for (final member in members) {
        await transaction.insert('review_invitations', {
          'id': _uuid.v4(),
          'collection_id': collectionId,
          'visit_id': visitId,
          'sender_id': userId,
          'recipient_id': member['user_id'],
          'status': 'pending',
          'created_at': now,
        });
      }
    });
  }

  Future<List<ExperienceLog>> getForCollection({
    required String collectionId,
    required String userId,
  }) async {
    final db = await _database.database;
    final rows = await db.rawQuery(
      '''
      SELECT visits.id AS visit_id, places.name AS place_name, places.city, reviews.id AS review_id,
        places.district, visits.visited_at, reviews.note,
        (reviews.taste + reviews.atmosphere + reviews.service +
         reviews.value_for_money + reviews.hygiene) / 5.0 AS overall_rating
      FROM collection_visits
      JOIN visits ON visits.id = collection_visits.visit_id
      JOIN places ON places.id = visits.place_id
      JOIN collections ON collections.id = collection_visits.collection_id
      LEFT JOIN reviews ON reviews.visit_id = visits.id AND reviews.user_id = ?
      WHERE collection_visits.collection_id = ?
        AND (collections.owner_id = ? OR EXISTS (SELECT 1 FROM collection_members WHERE collection_id = collections.id AND user_id = ?))
        AND (collections.type = 'collaborative' OR reviews.id IS NOT NULL)
    ''',
      [userId, collectionId, userId, userId],
    );
    return rows.map(ExperienceLog.fromMap).toList();
  }

  Future<DeletedReview?> deletePersonalReview({
    required String userId,
    required String visitId,
  }) async {
    final db = await _database.database;
    return db.transaction((transaction) async {
      final reviews = await transaction.query(
        'reviews',
        where: 'visit_id = ? AND user_id = ?',
        whereArgs: [visitId, userId],
        limit: 1,
      );
      if (reviews.isEmpty) return null;
      final review = Map<String, Object?>.from(reviews.single);
      final dishes = await transaction.query(
        'dish_reviews',
        where: 'review_id = ?',
        whereArgs: [review['id']],
      );
      await transaction.delete(
        'reviews',
        where: 'id = ?',
        whereArgs: [review['id']],
      );
      return DeletedReview(
        review: review,
        dishes: dishes.map((dish) => Map<String, Object?>.from(dish)).toList(),
      );
    });
  }

  Future<List<DishReview>> getDishes({
    required String visitId,
    required String userId,
  }) async {
    final db = await _database.database;
    final rows = await db.rawQuery(
      '''
      SELECT dish_reviews.id, dish_reviews.name, dish_reviews.rating, dish_reviews.note FROM dish_reviews
      JOIN reviews ON reviews.id = dish_reviews.review_id
      WHERE reviews.visit_id = ? AND reviews.user_id = ?
    ''',
      [visitId, userId],
    );
    return rows.map(DishReview.fromMap).toList();
  }

  Future<void> updateDish(DishReview dish) async {
    final db = await _database.database;
    await db.update(
      'dish_reviews',
      {'name': dish.name, 'rating': dish.rating, 'note': _nullable(dish.note)},
      where: 'id = ?',
      whereArgs: [dish.id],
    );
  }

  Future<void> deleteDish(String id) async {
    final db = await _database.database;
    await db.delete('dish_reviews', where: 'id = ?', whereArgs: [id]);
  }

  Future<ReviewScores?> getReviewScores({
    required String visitId,
    required String userId,
  }) async {
    final db = await _database.database;
    final rows = await db.query(
      'reviews',
      columns: [
        'taste',
        'atmosphere',
        'service',
        'value_for_money',
        'hygiene',
        'note',
      ],
      where: 'visit_id = ? AND user_id = ?',
      whereArgs: [visitId, userId],
      limit: 1,
    );
    return rows.isEmpty ? null : ReviewScores.fromMap(rows.single);
  }

  Future<void> updateReview({
    required String visitId,
    required String userId,
    required ReviewScores scores,
  }) async {
    final db = await _database.database;
    await db.update(
      'reviews',
      {
        'taste': scores.taste,
        'atmosphere': scores.atmosphere,
        'service': scores.service,
        'value_for_money': scores.valueForMoney,
        'hygiene': scores.hygiene,
        'note': _nullable(scores.note),
      },
      where: 'visit_id = ? AND user_id = ?',
      whereArgs: [visitId, userId],
    );
  }

  Future<List<SharedVisit>> unreviewedSharedVisits({
    required String collectionId,
    required String userId,
  }) async {
    final db = await _database.database;
    final rows = await db.rawQuery(
      '''SELECT visits.id, places.name, places.city, places.district FROM collection_visits JOIN visits ON visits.id=collection_visits.visit_id JOIN places ON places.id=visits.place_id WHERE collection_visits.collection_id=? AND NOT EXISTS (SELECT 1 FROM reviews WHERE reviews.visit_id=visits.id AND reviews.user_id=?)''',
      [collectionId, userId],
    );
    return rows.map(SharedVisit.fromMap).toList();
  }

  Future<List<SharedVisitSummary>> visitsForSharedCollection(
    String collectionId,
    String userId,
  ) async {
    final db = await _database.database;
    final rows = await db.rawQuery(
      '''SELECT visits.id, places.name, places.city, places.district, visits.visited_at,
        (reviews.taste + reviews.atmosphere + reviews.service + reviews.value_for_money + reviews.hygiene) / 5.0 AS rating
        FROM collection_visits JOIN visits ON visits.id = collection_visits.visit_id
        JOIN places ON places.id = visits.place_id
        LEFT JOIN reviews ON reviews.visit_id = visits.id AND reviews.user_id = ?
        WHERE collection_visits.collection_id = ?''',
      [userId, collectionId],
    );
    return rows.map(SharedVisitSummary.fromMap).toList();
  }

  Future<List<SharedReviewDetail>> reviewsForVisit(String visitId) async {
    final db = await _database.database;
    final rows = await db.rawQuery(
      '''SELECT reviews.user_id,users.display_name,reviews.note,(reviews.taste+reviews.atmosphere+reviews.service+reviews.value_for_money+reviews.hygiene)/5.0 AS rating FROM reviews JOIN users ON users.id=reviews.user_id WHERE reviews.visit_id=? ORDER BY reviews.created_at ASC''',
      [visitId],
    );
    return rows.map(SharedReviewDetail.fromMap).toList();
  }

  Future<void> addReviewToVisit({
    required String visitId,
    required String userId,
    required ReviewScores scores,
    String? collectionId,
    List<NewDishReview> dishes = const [],
  }) async {
    final db = await _database.database;
    await db.transaction((tx) async {
      final permitted = await tx.rawQuery(
        '''SELECT collections.id FROM collections
        JOIN collection_visits ON collection_visits.collection_id = collections.id
        WHERE collection_visits.visit_id = ? AND collections.type = 'collaborative'
        AND (? IS NULL OR collections.id = ?)
        AND (collections.owner_id = ? OR EXISTS (SELECT 1 FROM collection_members WHERE collection_id = collections.id AND user_id = ?)) LIMIT 1''',
        [visitId, collectionId, collectionId, userId, userId],
      );
      if (permitted.isEmpty) throw StateError('Bu ziyarete erişim yok.');
      final reviewId = _uuid.v4();
      await tx.insert('reviews', {
        'id': reviewId,
        'visit_id': visitId,
        'user_id': userId,
        'taste': scores.taste,
        'atmosphere': scores.atmosphere,
        'service': scores.service,
        'value_for_money': scores.valueForMoney,
        'hygiene': scores.hygiene,
        'note': _nullable(scores.note),
        'created_at': DateTime.now().toUtc().toIso8601String(),
      });
      for (final dish in dishes.where((dish) => dish.name.trim().isNotEmpty)) {
        await tx.insert('dish_reviews', {
          'id': _uuid.v4(),
          'review_id': reviewId,
          'name': dish.name.trim(),
          'rating': dish.rating,
          'note': _nullable(dish.note),
        });
      }
    });
  }

  Future<List<Map<String, Object?>>> visibleReviews({
    required String collectionId,
    required String visitId,
    required String userId,
  }) async {
    final db = await _database.database;
    return db.rawQuery(
      '''SELECT reviews.*, users.display_name FROM reviews JOIN users ON users.id = reviews.user_id
      JOIN collection_visits ON collection_visits.visit_id = reviews.visit_id
      JOIN collections ON collections.id = collection_visits.collection_id
      WHERE collections.id = ? AND reviews.visit_id = ?
      AND (collections.owner_id = ? OR EXISTS (SELECT 1 FROM collection_members WHERE collection_id = collections.id AND user_id = ?))
      AND (collections.type = 'collaborative' OR reviews.user_id = ?)
      ORDER BY reviews.created_at ASC, reviews.rowid ASC''',
      [collectionId, visitId, userId, userId, userId],
    );
  }

  Future<void> restorePersonalReview(DeletedReview deleted) async {
    final db = await _database.database;
    await db.transaction((transaction) async {
      await transaction.insert('reviews', deleted.review);
      for (final dish in deleted.dishes) {
        await transaction.insert('dish_reviews', dish);
      }
    });
  }

  String? _nullable(String? value) =>
      value == null || value.trim().isEmpty ? null : value.trim();
}
