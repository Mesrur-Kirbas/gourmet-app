List<T> binarySearchRange<T, K>(
  List<T> sorted,
  K target,
  int Function(T item, K target) compare,
) {
  var low = 0;
  var high = sorted.length;
  while (low < high) {
    final middle = (low + high) ~/ 2;
    if (compare(sorted[middle], target) < 0) {
      low = middle + 1;
    } else {
      high = middle;
    }
  }
  final start = low;
  high = sorted.length;
  while (low < high) {
    final middle = (low + high) ~/ 2;
    if (compare(sorted[middle], target) <= 0) {
      low = middle + 1;
    } else {
      high = middle;
    }
  }
  return sorted.sublist(start, low);
}
