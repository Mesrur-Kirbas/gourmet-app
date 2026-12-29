import 'dart:convert';

import 'package:flutter_gourmet_app/core/database/gourmet_database.dart';
import 'package:sqflite/sqflite.dart';

class JsonTransferRepository {
  JsonTransferRepository(this._database);
  final GourmetDatabase _database;
  static const _tables = [
    'users',
    'collections',
    'collection_members',
    'places',
    'visits',
    'reviews',
    'dish_reviews',
    'wishlist_items',
    'collection_visits',
    'review_invitations',
  ];

  Future<String> exportJson() async {
    final db = await _database.database;
    final tables = <String, Object>{};
    for (final table in _tables) {
      tables[table] = await db.query(table);
    }
    return const JsonEncoder.withIndent('  ').convert({
      'schemaVersion': 1,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'tables': tables,
    });
  }

  /// Güvenli çakışma politikası: aynı kimlikte kayıt varsa atla; dosya geçersizse transaction geri alınır.
  Future<void> importJson(String source) async {
    final decoded = jsonDecode(source);
    if (decoded is! Map<String, dynamic> ||
        decoded['schemaVersion'] != 1 ||
        decoded['tables'] is! Map<String, dynamic>) {
      throw const FormatException(
        'Desteklenmeyen veya geçersiz Gourmet JSON dosyası.',
      );
    }
    final tables = decoded['tables'] as Map<String, dynamic>;
    for (final table in _tables) {
      if (tables[table] != null && tables[table] is! List) {
        throw const FormatException('Tablo biçimi geçersiz.');
      }
    }
    final db = await _database.database;
    await db.transaction((tx) async {
      for (final table in _tables) {
        final rows = tables[table] as List? ?? const [];
        for (final row in rows) {
          if (row is! Map) {
            throw const FormatException('Kayıt biçimi geçersiz.');
          }
          await tx.insert(
            table,
            Map<String, Object?>.from(row),
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
        }
      }
    });
  }
}
