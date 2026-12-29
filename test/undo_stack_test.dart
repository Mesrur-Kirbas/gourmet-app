import 'package:flutter_gourmet_app/core/data_structures/undo_stack.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('undo stack returns deleted logs in LIFO order', () {
    final stack = UndoStack<String>()
      ..push('first')
      ..push('last');

    expect(stack.pop(), 'last');
    expect(stack.pop(), 'first');
    expect(stack.pop(), isNull);
  });
}
