List<T> mergeSort<T>(List<T> input, int Function(T a, T b) compare) {
  if (input.length < 2) return List<T>.from(input);
  final middle = input.length ~/ 2;
  final left = mergeSort(input.sublist(0, middle), compare);
  final right = mergeSort(input.sublist(middle), compare);
  return _merge(left, right, compare);
}

List<T> _merge<T>(List<T> left, List<T> right, int Function(T a, T b) compare) {
  final merged = <T>[];
  var leftIndex = 0;
  var rightIndex = 0;
  while (leftIndex < left.length && rightIndex < right.length) {
    if (compare(left[leftIndex], right[rightIndex]) <= 0) {
      merged.add(left[leftIndex++]);
    } else {
      merged.add(right[rightIndex++]);
    }
  }
  merged.addAll(left.sublist(leftIndex));
  merged.addAll(right.sublist(rightIndex));
  return merged;
}
