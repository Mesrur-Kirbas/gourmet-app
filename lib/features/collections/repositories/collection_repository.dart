import 'package:flutter_gourmet_app/core/database/gourmet_database.dart';
import 'package:flutter_gourmet_app/features/collections/models/gourmet_collection.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

class CollectionRepository {
  CollectionRepository(this._database, {Uuid? uuid})
    : _uuid = uuid ?? const Uuid();

  final GourmetDatabase _database;
  final Uuid _uuid;

  Future<void> ensureMyList(String ownerId) async {
    final db = await _database.database;
    await db.insert('collections', {
      'id': 'my-list-$ownerId',
      'owner_id': ownerId,
      'name': 'My List',
      'description': 'Kişisel gastronomi günlüğün',
      'color': 0xFFC81D3C,
      'type': CollectionType.defaultList.name,
      'created_at': DateTime.now().toUtc().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<List<GourmetCollection>> getForOwner(String ownerId) async {
    final db = await _database.database;
    final rows = await db.rawQuery(
      '''
      SELECT DISTINCT collections.* FROM collections
      LEFT JOIN collection_members ON collection_members.collection_id = collections.id
      WHERE collections.owner_id = ? OR collection_members.user_id = ?
    ''',
      [ownerId, ownerId],
    );
    return rows.map(GourmetCollection.fromMap).toList();
  }

  Future<GourmetCollection> create({
    required String ownerId,
    required String name,
    String? description,
    String? inviteeId,
    int color = 0xFFC81D3C,
  }) async {
    final collection = GourmetCollection(
      id: _uuid.v4(),
      ownerId: ownerId,
      name: name,
      description: description?.isEmpty ?? true ? null : description,
      color: color,
      type: inviteeId == null
          ? CollectionType.personal
          : CollectionType.collaborative,
      createdAt: DateTime.now().toUtc(),
    );
    final db = await _database.database;
    await db.transaction((tx) async {
      await tx.insert('collections', collection.toMap());
      if (inviteeId != null) {
        await tx.insert('collection_members', {
          'collection_id': collection.id,
          'user_id': ownerId,
        });
        await tx.insert('review_invitations', {
          'id': _uuid.v4(),
          'collection_id': collection.id,
          'sender_id': ownerId,
          'recipient_id': inviteeId,
          'status': 'pending',
          'created_at': DateTime.now().toUtc().toIso8601String(),
        });
      }
    });
    return collection;
  }

  Future<void> update({
    required String id,
    required String name,
    String? description,
  }) async {
    final db = await _database.database;
    await db.update(
      'collections',
      {
        'name': name.trim(),
        'description': description == null || description.trim().isEmpty
            ? null
            : description.trim(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<bool> delete(GourmetCollection collection, String userId) async {
    if (collection.isDefaultList) return false;
    final db = await _database.database;
    if (collection.type == CollectionType.collaborative &&
        collection.ownerId != userId) {
      await db.delete(
        'collection_members',
        where: 'collection_id = ? AND user_id = ?',
        whereArgs: [collection.id, userId],
      );
      return true;
    }
    await db.delete('collections', where: 'id = ?', whereArgs: [collection.id]);
    return true;
  }
}
