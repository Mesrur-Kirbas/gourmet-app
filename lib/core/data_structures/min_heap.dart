class MinHeap<T> {
  MinHeap(this._compare);
  final int Function(T a, T b) _compare;
  final List<T> _items = [];
  bool get isEmpty => _items.isEmpty;

  void add(T item) {
    _items.add(item);
    var index = _items.length - 1;
    while (index > 0) {
      final parent = (index - 1) ~/ 2;
      if (_compare(_items[parent], _items[index]) <= 0) break;
      _swap(parent, index);
      index = parent;
    }
  }

  T removeMin() {
    final result = _items.first;
    final last = _items.removeLast();
    if (_items.isNotEmpty) {
      _items[0] = last;
      var index = 0;
      while (true) {
        final left = index * 2 + 1;
        final right = left + 1;
        var smallest = index;
        if (left < _items.length &&
            _compare(_items[left], _items[smallest]) < 0) {
          smallest = left;
        }
        if (right < _items.length &&
            _compare(_items[right], _items[smallest]) < 0) {
          smallest = right;
        }
        if (smallest == index) break;
        _swap(index, smallest);
        index = smallest;
      }
    }
    return result;
  }

  void _swap(int first, int second) {
    final item = _items[first];
    _items[first] = _items[second];
    _items[second] = item;
  }
}
