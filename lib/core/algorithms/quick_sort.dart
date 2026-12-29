List<T> quickSort<T>(List<T> input, int Function(T a, T b) compare) {
  final result = List<T>.from(input);
  _quickSort(result, 0, result.length - 1, compare);
  return result;
}

void _quickSort<T>(
  List<T> values,
  int low,
  int high,
  int Function(T a, T b) compare,
) {
  if (low >= high) return;
  final pivotIndex = _partition(values, low, high, compare);
  _quickSort(values, low, pivotIndex - 1, compare);
  _quickSort(values, pivotIndex + 1, high, compare);
}

int _partition<T>(
  List<T> values,
  int low,
  int high,
  int Function(T a, T b) compare,
) {
  final pivot = values[high];
  var smaller = low;
  for (var index = low; index < high; index++) {
    if (compare(values[index], pivot) <= 0) {
      final temporary = values[smaller];
      values[smaller] = values[index];
      values[index] = temporary;
      smaller++;
    }
  }
  final temporary = values[smaller];
  values[smaller] = values[high];
  values[high] = temporary;
  return smaller;
}
