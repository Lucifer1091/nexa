import 'dart:collection';

/// A last-in, first-out stack: either an [UnboundedStack] or a [BoundedStack].
///
/// Accept a [LifoStack] when either kind will do. It is named `LifoStack` so
/// it does not clash with Flutter's `Stack` widget.
///
/// [pop] and [peek] throw a [StateError] when the stack is empty, like
/// [List.removeLast] and [List.last]. [popOrNull] and [peekOrNull] return
/// `null` instead; when `T` is nullable, that `null` can also be a stored
/// value, so check [isEmpty] first or use the throwing versions.
sealed class LifoStack<T> {
  LifoStack._(Iterable<T> values) : _items = List<T>.of(values);

  final List<T> _items;

  /// Pushes [value] onto the top of the stack.
  void push(T value) => _items.add(value);

  /// Pushes every element from [values] preserving iteration order.
  ///
  /// The last element in [values] becomes the new top of the stack. [values]
  /// is copied first, so it may be a view of this stack such as [values] or
  /// [reversed].
  void pushAll(Iterable<T> values) => _items.addAll(List<T>.of(values));

  /// Clears the stack and then pushes [value].
  void clearAndPush(T value) {
    _items
      ..clear()
      ..add(value);
  }

  /// Removes and returns the top element.
  ///
  /// Throws a [StateError] when the stack is empty. Use [popOrNull] to get
  /// `null` instead.
  T pop() {
    if (_items.isEmpty) throw StateError('Cannot pop: the stack is empty.');
    return _items.removeLast();
  }

  /// Removes and returns the top element, or `null` when the stack is empty.
  T? popOrNull() => _items.isEmpty ? null : _items.removeLast();

  /// Returns the top element without removing it.
  ///
  /// Throws a [StateError] when the stack is empty. Use [peekOrNull] to get
  /// `null` instead.
  T get peek {
    if (_items.isEmpty) throw StateError('Cannot peek: the stack is empty.');
    return _items.last;
  }

  /// Returns the top element without removing it, or `null` when empty.
  T? get peekOrNull => _items.isEmpty ? null : _items.last;

  /// Returns a snapshot copy from bottom to top.
  ///
  /// The returned list is growable when [growable] is `true`.
  List<T> toList({bool growable = true}) =>
      List<T>.of(_items, growable: growable);

  /// Returns whether [value] exists in the stack.
  bool contains(T value) => _items.contains(value);

  /// Removes all elements.
  void clear() => _items.clear();

  /// A read-only live view of the elements from bottom to top.
  ///
  /// The view reflects later pushes and pops. Changing the stack while
  /// iterating it throws a [ConcurrentModificationError]; use [toList] for a
  /// snapshot.
  Iterable<T> get values => UnmodifiableListView<T>(_items);

  /// A read-only live view of the elements from top to bottom.
  ///
  /// Like [values], it reflects later changes and must not be iterated while
  /// the stack changes.
  Iterable<T> get reversed => _items.reversed;

  /// Current number of elements in the stack.
  int get length => _items.length;

  /// Whether the stack has no elements.
  bool get isEmpty => _items.isEmpty;

  /// Whether the stack has at least one element.
  bool get isNotEmpty => _items.isNotEmpty;

  @override
  String toString() => _items.toString();
}

/// A lightweight LIFO stack backed by a growable [List].
///
/// This is the default stack type in the package and does not enforce a
/// capacity limit.
///
/// Example:
/// ```dart
/// final stack = UnboundedStack<int>([1, 2]);
/// stack.push(3);
///
/// print(stack.peek); // 3
/// print(stack.pop()); // 3
/// print(stack.toList()); // [1, 2]
/// ```
final class UnboundedStack<T> extends LifoStack<T> {
  /// Creates a stack optionally seeded with [values], from bottom to top.
  UnboundedStack([super.values = const []]) : super._();
}

/// A LIFO stack with a hard maximum capacity.
///
/// [push] and [pushAll] throw [StackOperationException] when an operation
/// would exceed [maxSize]. [tryPush] returns `false` instead of throwing.
///
/// Example:
/// ```dart
/// final stack = BoundedStack<String>(maxSize: 2);
/// stack.push('a');
/// stack.push('b');
///
/// final ok = stack.tryPush('c'); // false, already full
/// print(ok);
/// print(stack.length); // 2
/// ```
final class BoundedStack<T> extends LifoStack<T> {
  /// Creates a bounded stack with required [maxSize].
  ///
  /// Throws [ArgumentError] if [maxSize] is less than `1`.
  /// Throws [StackOperationException] if initial [values] exceed [maxSize].
  BoundedStack({required this.maxSize, Iterable<T> values = const []})
    : super._(values) {
    if (maxSize < 1) {
      throw ArgumentError.value(maxSize, 'maxSize', 'must be at least 1');
    }

    if (length > maxSize) {
      throw StackOperationException(
        'Initial values exceed maxSize ($maxSize).',
      );
    }
  }

  /// Maximum number of elements this stack can hold.
  final int maxSize;

  /// Whether the stack reached [maxSize].
  bool get isFull => length >= maxSize;

  /// Remaining number of elements that can still be pushed.
  int get remaining => maxSize - length;

  /// Pushes [value] onto the top of the stack.
  ///
  /// Throws [StackOperationException] if the stack is full.
  @override
  void push(T value) {
    if (isFull) {
      throw StackOperationException(
        'Cannot push: stack reached maxSize ($maxSize).',
      );
    }

    super.push(value);
  }

  /// Attempts to push [value].
  ///
  /// Returns `false` if the stack is full.
  bool tryPush(T value) {
    if (isFull) return false;

    super.push(value);
    return true;
  }

  /// Pushes all [values] as one atomic operation.
  ///
  /// Throws [StackOperationException] when there is not enough capacity.
  @override
  void pushAll(Iterable<T> values) {
    final items = List<T>.of(values, growable: false);
    if (items.length > remaining) {
      throw StackOperationException(
        'Cannot push ${items.length} item(s): '
        'remaining capacity is $remaining.',
      );
    }

    _items.addAll(items);
  }
}

/// A domain exception used by stack operations.
class StackOperationException implements Exception {
  /// Creates a stack operation exception with a human-readable [message].
  const StackOperationException(this.message);

  /// The error message describing the failed stack operation.
  final String message;

  @override
  String toString() => 'StackOperationException: $message';
}
