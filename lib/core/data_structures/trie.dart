class Trie<T> {
  final _TrieNode<T> _root = _TrieNode();

  /// Ekleme, L karakterli anahtar için ortalama O(L) sürer.
  void insert(String key, T value) {
    var node = _root;
    for (final character in key.runes) {
      node = node.children.putIfAbsent(character, _TrieNode.new);
    }
    node.values.add(value);
  }

  /// Arama, gezilen alt ağaç düğümleri T ve sonuç sayısı R için O(L + T + R).
  List<T> findByPrefix(String prefix) {
    var node = _root;
    for (final character in prefix.runes) {
      final next = node.children[character];
      if (next == null) return const [];
      node = next;
    }
    final results = <T>[];
    _collect(node, results);
    return results;
  }

  void _collect(_TrieNode<T> node, List<T> results) {
    results.addAll(node.values);
    for (final child in node.children.values) {
      _collect(child, results);
    }
  }
}

class _TrieNode<T> {
  final Map<int, _TrieNode<T>> children = {};
  final Set<T> values = {};
}
