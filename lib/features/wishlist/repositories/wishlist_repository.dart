import 'package:flutter_gourmet_app/core/database/gourmet_database.dart';
import 'package:flutter_gourmet_app/features/wishlist/models/wishlist_item.dart';
import 'package:uuid/uuid.dart';

class WishlistRepository {
  WishlistRepository(this._database, {Uuid? uuid})
    : _uuid = uuid ?? const Uuid();
  final GourmetDatabase _database;
  final Uuid _uuid;

  Future<List<WishlistItem>> getForUser(String userId) async {
    final db = await _database.database;
    final rows = await db.rawQuery(
      '''
      SELECT wishlist_items.id, places.name AS place_name, places.city, places.district, wishlist_items.note
      FROM wishlist_items JOIN places ON places.id = wishlist_items.place_id
      WHERE wishlist_items.user_id = ?
    ''',
      [userId],
    );
    return rows.map(WishlistItem.fromMap).toList();
  }

  Future<void> add({
    required String userId,
    required String name,
    required String city,
    required String district,
    String? note,
  }) async {
    final db = await _database.database;
    await db.transaction((transaction) async {
      final placeId = _uuid.v4();
      await transaction.insert('places', {
        'id': placeId,
        'name': name.trim(),
        'city': city.trim(),
        'district': district.trim(),
        'category': 'restaurant',
      });
      await transaction.insert('wishlist_items', {
        'id': _uuid.v4(),
        'user_id': userId,
        'place_id': placeId,
        'note': _nullable(note),
        'created_at': DateTime.now().toUtc().toIso8601String(),
      });
    });
  }

  Future<void> remove(String id) async {
    final db = await _database.database;
    await db.delete('wishlist_items', where: 'id = ?', whereArgs: [id]);
  }

  String? _nullable(String? value) =>
      value == null || value.trim().isEmpty ? null : value.trim();
}
