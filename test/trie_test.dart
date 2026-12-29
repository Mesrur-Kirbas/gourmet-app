import 'package:flutter_gourmet_app/core/algorithms/turkish_search_normalizer.dart';
import 'package:flutter_gourmet_app/core/data_structures/trie.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Trie finds Turkish-normalized prefix matches', () {
    final trie = Trie<String>()
      ..insert(TurkishSearchNormalizer.normalize('Şişçi'), 'Şişçi')
      ..insert(TurkishSearchNormalizer.normalize('İncir'), 'İncir');

    expect(trie.findByPrefix(TurkishSearchNormalizer.normalize('sis')), [
      'Şişçi',
    ]);
    expect(trie.findByPrefix(TurkishSearchNormalizer.normalize('inc')), [
      'İncir',
    ]);
  });
}
