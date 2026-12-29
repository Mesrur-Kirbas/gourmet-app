/// Silinen logları oturum boyunca son giren ilk çıkar (LIFO) sırayla tutar.
class UndoStack<T> {
  final List<T> _items = [];

  bool get isEmpty => _items.isEmpty;
  int get length => _items.length;

  void push(T item) => _items.add(item);
  T? pop() => _items.isEmpty ? null : _items.removeLast();
}
