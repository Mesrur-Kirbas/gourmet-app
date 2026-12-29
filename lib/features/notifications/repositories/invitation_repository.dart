import 'package:flutter_gourmet_app/core/database/gourmet_database.dart';
import 'package:flutter_gourmet_app/features/notifications/models/review_invitation.dart';
import 'package:sqflite/sqflite.dart';

class InvitationRepository {
  InvitationRepository(this._database);
  final GourmetDatabase _database;
  Future<List<ReviewInvitation>> pendingFor(String userId) async {
    final db = await _database.database;
    final rows = await db.rawQuery(
      '''
      SELECT review_invitations.id, review_invitations.collection_id, review_invitations.visit_id, collections.name AS collection_name, places.name AS place_name,
        users.display_name AS sender_name FROM review_invitations
      JOIN collections ON collections.id = review_invitations.collection_id
      JOIN users ON users.id = review_invitations.sender_id
      LEFT JOIN visits ON visits.id = review_invitations.visit_id
      LEFT JOIN places ON places.id = visits.place_id
      WHERE review_invitations.recipient_id = ? AND review_invitations.status = 'pending'
      ORDER BY review_invitations.created_at ASC
    ''',
      [userId],
    );
    return rows.map(ReviewInvitation.fromMap).toList();
  }

  Future<int> pendingCount(String userId) async {
    final db = await _database.database;
    final result = await db.rawQuery(
      "SELECT COUNT(*) AS total FROM review_invitations WHERE recipient_id = ? AND status = 'pending'",
      [userId],
    );
    return (result.single['total']! as num).toInt();
  }

  Future<void> accept(ReviewInvitation invitation, String userId) async {
    final db = await _database.database;
    await db.transaction((tx) async {
      await tx.insert('collection_members', {
        'collection_id': invitation.collectionId,
        'user_id': userId,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
      await tx.update(
        'review_invitations',
        {'status': 'accepted'},
        where: 'id = ?',
        whereArgs: [invitation.id],
      );
    });
  }

  Future<void> decline(ReviewInvitation invitation) async {
    final db = await _database.database;
    await db.update(
      'review_invitations',
      {'status': 'declined'},
      where: 'id = ?',
      whereArgs: [invitation.id],
    );
  }

  Future<void> markSeen(ReviewInvitation invitation) async {
    final db = await _database.database;
    await db.update(
      'review_invitations',
      {'status': 'seen'},
      where: 'id = ?',
      whereArgs: [invitation.id],
    );
  }
}
