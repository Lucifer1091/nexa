import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

void main() {
  group('UnboundedStack', () {
    test('push, peek and pop follow LIFO order', () {
      final stack = UnboundedStack<int>([1, 2])..push(3);
      expect(stack.peek, 3);
      expect(stack.pop(), 3);
      expect(stack.toList(), [1, 2]);
      expect(stack.length, 2);
    });

    test('empty stack: pop and peek throw, OrNull versions return null', () {
      final stack = UnboundedStack<int>();
      expect(stack.isEmpty, isTrue);
      expect(stack.isNotEmpty, isFalse);
      expect(stack.pop, throwsStateError);
      expect(() => stack.peek, throwsStateError);
      expect(stack.popOrNull(), isNull);
      expect(stack.peekOrNull, isNull);
    });

    test('pushAll, clearAndPush, contains, clear', () {
      final stack = UnboundedStack<String>()..pushAll(['a', 'b', 'c']);
      expect(stack.peek, 'c');
      expect(stack.contains('b'), isTrue);
      expect(stack.contains('z'), isFalse);
      stack.clearAndPush('z');
      expect(stack.toList(), ['z']);
      stack.clear();
      expect(stack.isEmpty, isTrue);
    });

    test('iteration views', () {
      final stack = UnboundedStack<int>([1, 2, 3]);
      expect(stack.values, [1, 2, 3]);
      expect(stack.reversed, [3, 2, 1]);
      expect(() => (stack.values as List<int>).add(4), throwsUnsupportedError);
      expect(stack.toString(), '[1, 2, 3]');
    });

    test('toList is a snapshot', () {
      final stack = UnboundedStack<int>([1]);
      final copy = stack.toList()..add(2);
      expect(stack.length, 1);
      expect(copy, [1, 2]);
      expect(
        () => stack.toList(growable: false).add(1),
        throwsUnsupportedError,
      );
    });

    test('pushAll accepts a view of the same stack', () {
      final stack = UnboundedStack<int>([1, 2]);
      stack
        ..pushAll(stack.values)
        ..pushAll(stack.reversed);
      expect(stack.toList(), [1, 2, 1, 2, 2, 1, 2, 1]);
    });

    test('pop and peek tell a stored null from an empty stack', () {
      final stack = UnboundedStack<int?>([null]);
      expect(stack.peek, isNull);
      expect(stack.pop(), isNull);
      expect(() => stack.peek, throwsStateError);
      expect(stack.pop, throwsStateError);
    });

    test('values and reversed are live views', () {
      final stack = UnboundedStack<int>([1]);
      final values = stack.values;
      final reversed = stack.reversed;
      stack.push(2);
      expect(values, [1, 2]);
      expect(reversed, [2, 1]);
    });

    test('both stacks are LifoStacks', () {
      int top(LifoStack<int> stack) => stack.peek;
      expect(top(UnboundedStack([1, 2])), 2);
      expect(top(BoundedStack(maxSize: 2, values: [3])), 3);
    });

    test('seed iterable is copied', () {
      final seed = [1, 2];
      final stack = UnboundedStack<int>(seed);
      seed.add(3);
      expect(stack.length, 2);
    });
  });

  group('BoundedStack', () {
    test('constructor validation', () {
      expect(() => BoundedStack<int>(maxSize: 0), throwsArgumentError);
      expect(BoundedStack<int>(maxSize: 1, values: [1]).isFull, isTrue);
      expect(
        () => BoundedStack<int>(maxSize: 2, values: [1, 2, 3]),
        throwsA(isA<StackOperationException>()),
      );
      final stack = BoundedStack<int>(maxSize: 3, values: [1, 2]);
      expect(stack.length, 2);
      expect(stack.remaining, 1);
      expect(stack.isFull, isFalse);
    });

    test('push throws when full, tryPush returns false', () {
      final stack = BoundedStack<String>(maxSize: 2)
        ..push('a')
        ..push('b');
      expect(stack.isFull, isTrue);
      expect(stack.remaining, 0);
      expect(stack.tryPush('c'), isFalse);
      expect(() => stack.push('c'), throwsA(isA<StackOperationException>()));
      expect(stack.length, 2);
      expect(stack.pop(), 'b');
      expect(stack.tryPush('c'), isTrue);
      expect(stack.peek, 'c');
    });

    test('pushAll is atomic', () {
      final stack = BoundedStack<int>(maxSize: 3, values: [1]);
      expect(
        () => stack.pushAll([2, 3, 4]),
        throwsA(
          isA<StackOperationException>().having(
            (e) => e.toString(),
            'toString',
            startsWith('StackOperationException: Cannot push 3 item(s)'),
          ),
        ),
      );
      expect(stack.toList(), [1]);
      stack.pushAll([2, 3]);
      expect(stack.toList(), [1, 2, 3]);
    });

    test('other operations delegate', () {
      final stack = BoundedStack<int>(maxSize: 4, values: [1, 2, 3]);
      expect(stack.isNotEmpty, isTrue);
      expect(stack.contains(2), isTrue);
      expect(stack.values, [1, 2, 3]);
      expect(stack.reversed, [3, 2, 1]);
      expect(stack.toList(growable: false), [1, 2, 3]);
      expect(stack.toString(), '[1, 2, 3]');
      stack.clearAndPush(9);
      expect(stack.toList(), [9]);
      stack.clear();
      expect(stack.isEmpty, isTrue);
      expect(stack.popOrNull(), isNull);
      expect(stack.peekOrNull, isNull);
      expect(stack.pop, throwsStateError);
    });

    test('StackOperationException message', () {
      const e = StackOperationException('oops');
      expect(e.message, 'oops');
      expect(e.toString(), 'StackOperationException: oops');
    });
  });
}
