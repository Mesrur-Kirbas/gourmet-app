import 'package:flutter_gourmet_app/core/data_structures/fifo_queue.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('FIFO queue processes invitations in insertion order', () {
    final queue = FifoQueue<String>()
      ..enqueue('first')
      ..enqueue('second');
    expect(queue.dequeue(), 'first');
    expect(queue.dequeue(), 'second');
    expect(queue.dequeue(), isNull);
  });
}
