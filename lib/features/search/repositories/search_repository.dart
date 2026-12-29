import 'package:flutter_gourmet_app/core/database/gourmet_database.dart';
import 'package:flutter_gourmet_app/features/search/models/search_suggestion.dart';

class SearchRepository {
  SearchRepository(this._database);
  final GourmetDatabase _database;

  Future<List<SearchSuggestion>> getSuggestionsForUser(String userId) async {
    final db = await _database.database;
    final places = await db.rawQuery(
      '''
      SELECT DISTINCT places.name, places.district, places.city
      FROM places
      JOIN visits ON visits.place_id = places.id
      JOIN reviews ON reviews.visit_id = visits.id
      WHERE reviews.user_id = ?
    ''',
      [userId],
    );
    final dishes = await db.rawQuery(
      '''
      SELECT DISTINCT dish_reviews.name, places.name AS place_name
      FROM dish_reviews
      JOIN reviews ON reviews.id = dish_reviews.review_id
      JOIN visits ON visits.id = reviews.visit_id
      JOIN places ON places.id = visits.place_id
      WHERE reviews.user_id = ?
    ''',
      [userId],
    );
    return [
      ...places.map(
        (row) => SearchSuggestion(
          label: row['name']! as String,
          detail: '${row['district']}, ${row['city']}',
          type: SearchSuggestionType.place,
        ),
      ),
      ...dishes.map(
        (row) => SearchSuggestion(
          label: row['name']! as String,
          detail: row['place_name']! as String,
          type: SearchSuggestionType.dish,
        ),
      ),
    ];
  }
}
