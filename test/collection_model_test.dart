import 'package:flutter_gourmet_app/features/collections/models/gourmet_collection.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('collection maps SQLite fields and identifies My List', () {
    final collection = GourmetCollection.fromMap({
      'id': 'my-list-demo',
      'owner_id': 'demo',
      'name': 'My List',
      'description': null,
      'color': 0xFFC81D3C,
      'type': 'defaultList',
      'created_at': '2026-01-01T00:00:00.000Z',
    });
    expect(collection.isDefaultList, isTrue);
    expect(collection.name, 'My List');
  });
}
