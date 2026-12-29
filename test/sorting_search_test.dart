import 'package:flutter_gourmet_app/core/algorithms/binary_search.dart';
import 'package:flutter_gourmet_app/core/algorithms/merge_sort.dart';
import 'package:flutter_gourmet_app/core/algorithms/quick_sort.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('merge sort and quick sort order values', () {
    expect(mergeSort([4, 1, 3], (a, b) => a.compareTo(b)), [1, 3, 4]);
    expect(quickSort([4, 1, 3], (a, b) => b.compareTo(a)), [4, 3, 1]);
  });

  test('binary search returns every matching date', () {
    final dates = [
      DateTime(2026, 1, 1),
      DateTime(2026, 1, 2),
      DateTime(2026, 1, 2),
      DateTime(2026, 1, 3),
    ];
    final results = binarySearchRange(
      dates,
      DateTime(2026, 1, 2),
      (item, target) => item.compareTo(target),
    );
    expect(results, [DateTime(2026, 1, 2), DateTime(2026, 1, 2)]);
  });
}
