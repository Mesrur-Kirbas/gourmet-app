class FifoQueue<T> {
  List<T?> _items = [];
  var _head = 0;
  bool get isEmpty => _head == _items.length;
  int get length => _items.length - _head;
  void enqueue(T item) => _items.add(item);
  T? dequeue() {
    if (isEmpty) return null;
    final item = _items[_head];
    _items[_head++] = null;
    if (_head * 2 >= _items.length) {
      _items = _items.sublist(_head);
      _head = 0;
    }
    return item;
  }
}
