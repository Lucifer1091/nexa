import 'dart:collection';

import '../../constants/types.dart';
import '../../data_types/stack.dart';
import './validators.dart';
import 'converters.dart';

/// Sorting helpers for non-null iterables.
extension MyIterableSorting<T> on Iterable<T> {
  /// Returns a new list sorted by the key [selector] returns, smallest first.
  ///
  /// Keys may be any [Comparable] such as `num`, `String` or `DateTime`.
  /// `null` keys go last.
  ///
  /// ```dart
  /// users.sortByAsc((u) => u.age);
  /// ```
  List<T> sortByAsc<K extends Comparable<Object>>(K? Function(T) selector) =>
      toList()..sort((a, b) => _compareKeys(selector(a), selector(b)));

  /// Returns a new list sorted by the key [selector] returns, largest first.
  ///
  /// `null` keys go last.
  ///
  /// ```dart
  /// users.sortByDesc((u) => u.age);
  /// ```
  List<T> sortByDesc<K extends Comparable<Object>>(K? Function(T) selector) =>
      toList()..sort((a, b) => _compareKeys(selector(b), selector(a), true));

  static int _compareKeys<K extends Comparable<Object>>(
    K? a,
    K? b, [
    bool descending = false,
  ]) {
    if (a == null) return b == null ? 0 : (descending ? -1 : 1);
    if (b == null) return descending ? 1 : -1;
    return a.compareTo(b);
  }
}

/// Collection conversion and slicing helpers for non-null iterables.
extension MyIterableSlices<T> on Iterable<T> {
  /// Returns `floor(length / 2)`.
  int get halfLength => (length / 2).floor();

  /// Returns the first half of this iterable as a list.
  List<T> firstHalf() => take(halfLength).toList();

  /// Returns the elements after the first [halfLength].
  ///
  /// ```dart
  /// [1, 2, 3, 4, 5].secondHalf(); // [3, 4, 5]
  /// ```
  List<T> secondHalf() => skip(halfLength).toList();

  /// Converts this iterable into an [UnboundedStack] preserving iteration order.
  ///
  /// Example:
  /// ```dart
  /// final stack = [1, 2, 3, 4].toStack();
  /// stack.pop(); // 4
  /// stack.push(5);
  /// ```
  UnboundedStack<T> toStack() {
    final stack = UnboundedStack<T>()..pushAll(this);
    return stack;
  }

  /// Returns an [Iterable] of the objects in this list in reverse order.
  Iterable<T> get reversed {
    return this is List<T> ? (this as List<T>).reversed : toList().reversed;
  }

  /// Returns the last [n] elements as a list, or all of them when there are
  /// fewer than [n].
  ///
  /// Throws a [RangeError] when [n] is negative.
  ///
  /// ```dart
  /// [1, 2, 3, 4, 5].takeLast(2); // [4, 5]
  /// ```
  List<T> takeLast(int n) {
    RangeError.checkNotNegative(n, 'n');
    final skipCount = length - n;
    return skip(skipCount < 0 ? 0 : skipCount).toList();
  }

  /// Returns the last elements satisfying the given [predicate].
  ///
  /// ```dart
  /// final numbers = [1, 3, 5, 6, 8];
  /// print(numbers.lastWhile((e) => e.isEven)); // [6, 8]
  /// ```
  Iterable<T> lastWhile(bool Function(T element) predicate) {
    final list = ListQueue<T>();
    for (final element in reversed) {
      if (!predicate(element)) break;
      list.addFirst(element);
    }
    return list;
  }
}

/// Predicate-based filtering helpers with optional index awareness.
extension MyIterableWhere<T> on Iterable<T> {
  /// Returns the elements for which [predicate] is `true`, passing each
  /// element's index as well.
  ///
  /// ```dart
  /// ['a', 'b', 'c'].whereIndexed((i, e) => i.isEven); // (a, c)
  /// ```
  Iterable<T> whereIndexed(
    bool Function(int index, T element) predicate,
  ) sync* {
    var index = 0;
    for (final element in this) {
      if (predicate(index++, element)) yield element;
    }
  }

  /// Returns the elements for which [predicate] is `false`, passing each
  /// element's index as well.
  ///
  /// ```dart
  /// ['a', 'b', 'c'].whereNotIndexed((i, e) => i.isEven); // (b)
  /// ```
  Iterable<T> whereNotIndexed(
    bool Function(int index, T element) predicate,
  ) sync* {
    var index = 0;
    for (final element in this) {
      if (!predicate(index++, element)) yield element;
    }
  }
}

/// Mapping and projection helpers for non-null iterables.
extension MyIterableMapping<T> on Iterable<T> {
  /// Returns a new lazy [Iterable] containing only the non-null results of
  /// applying the given [transform] function to each element in the original
  /// collection.
  Iterable<R> mapNotNull<R>(R? Function(T element) transform) sync* {
    for (final element in this) {
      final result = transform(element);
      if (result != null) {
        yield result;
      }
    }
  }

  /// Returns a new lazy [Iterable] containing the results of applying the
  /// given [transform] function to each element and its index in the original
  /// collection.
  Iterable<R> mapIndexed<R>(R Function(int index, T) transform) sync* {
    var index = 0;
    for (final element in this) {
      yield transform(index++, element);
    }
  }

  /// Returns a new lazy [Iterable] containing only the non-null results of
  /// applying the given [transform] function to each element and its index
  /// in the original collection.
  Iterable<R> mapIndexedNotNull<R>(R? Function(int index, T) transform) sync* {
    var index = 0;
    for (final element in this) {
      final result = transform(index++, element);
      if (result != null) {
        yield result;
      }
    }
  }

  /// Returns a new lazy [Iterable] of all elements yielded from results of
  /// [transform] function being invoked on each element of this collection.
  Iterable<R> flatMap<R>(Iterable<R> Function(T element) transform) sync* {
    for (final current in this) {
      yield* transform(current);
    }
  }

  /// Returns a new lazy [Iterable] which iterates over this collection [n]
  /// times.
  ///
  /// When it reaches the end, it jumps back to the beginning. If the
  /// collection is empty, this yields no elements.
  ///
  /// If [n] is omitted, the Iterable cycles forever.
  Iterable<T> cycle([int? n]) sync* {
    if (n != null && n <= 0) return;

    var it = iterator;
    if (!it.moveNext()) {
      return;
    }
    if (n == null) {
      yield it.current;
      // ignore: literal_only_boolean_expressions
      while (true) {
        while (it.moveNext()) {
          yield it.current;
        }
        it = iterator;
      }
    } else {
      var count = 0;
      yield it.current;
      while (count++ < n) {
        while (it.moveNext()) {
          yield it.current;
        }
        it = iterator;
      }
    }
  }

  /// Lazily returns the elements that are not in [elements], keeping order
  /// and duplicates.
  ///
  /// ```dart
  /// [1, 2, 2, 3].except([2]); // (1, 3)
  /// ```
  Iterable<T> except(Iterable<T> elements) sync* {
    final excluded = elements.toSet();
    for (final current in this) {
      if (!excluded.contains(current)) yield current;
    }
  }
}

/// Extra list-only utilities.
extension MyListHelpers<T> on List<T> {
  /// Index of the last element or -1 if the collection is empty.
  ///
  /// ```dart
  /// [1, 2, 3].lastIndex; // 2
  ///
  /// [].lastIndex; // -1
  /// ```
  int get lastIndex => length - 1;

  /// Returns a copy without the last [n] elements.
  ///
  /// Throws an [ArgumentError] when [n] is negative.
  ///
  /// ```dart
  /// [1, 2, 3].dropLast(2); // [1]
  /// ```
  List<T> dropLast(int n) {
    if (n < 0) throw ArgumentError.value(n, 'n', 'must not be negative');
    return n >= length ? <T>[] : sublist(0, length - n);
  }

  /// Returns a new list containing all elements except last elements that
  /// satisfy the given [predicate].
  List<T> dropLastWhile(Predicate<T> predicate) {
    int? endIndex;
    for (var i = lastIndex; i >= 0; i--) {
      if (!predicate(this[i])) {
        endIndex = i;
        break;
      }
    }
    if (endIndex == null) return [];
    return sublist(0, endIndex + 1);
  }

  /// Swaps the elements in the indices provided.
  ///
  /// ```dart
  /// final list = [1, 2, 3, 4];
  /// list.swap(0, 2); // [3, 2, 1, 4]
  /// ```
  void swap(int indexA, int indexB) {
    final temp = this[indexA];
    this[indexA] = this[indexB];
    this[indexB] = temp;
  }

  /// Replaces the first element matching [predicate] with the result of
  /// [update], in place. Returns whether an element was replaced.
  ///
  /// ```dart
  /// final list = [1, 2, 3];
  /// list.updateFirstWhere((e) => e > 1, (e) => e * 10); // list is [1, 20, 3]
  /// ```
  bool updateFirstWhere(Predicate<T> predicate, T Function(T element) update) {
    final index = indexWhere(predicate);
    if (index == -1) return false;
    this[index] = update(this[index]);
    return true;
  }

  /// Replaces every element matching [predicate] with the result of
  /// [update], in place. Returns whether any element was replaced.
  ///
  /// ```dart
  /// final list = [1, 2, 3];
  /// list.updateWhere((e) => e > 1, (e) => 0); // list is [1, 0, 0]
  /// ```
  bool updateWhere(Predicate<T> predicate, T Function(T element) update) {
    var found = false;
    for (var i = 0; i < length; i++) {
      if (predicate(this[i])) {
        this[i] = update(this[i]);
        found = true;
      }
    }
    return found;
  }
}

/// Utility methods for nullable iterables returning materialized collections.
extension MyIterableSanitizers<T> on Iterable<T>? {
  /// Returns the iterable length, or `0` when the iterable is `null`.
  int get length => this?.length ?? 0;

  /// Returns a new list with [value] added at the end, unless it is already
  /// present.
  ///
  /// When [compare] is given, [value] is added only if no element matches it.
  /// The original iterable is never changed.
  ///
  /// ```dart
  /// [1, 2].withIfAbsent(2); // [1, 2]
  /// [1, 2].withIfAbsent(3); // [1, 2, 3]
  /// ```
  List<T> withIfAbsent(T value, {Predicate<T>? compare}) {
    final list = orEmpty().toList();
    final present = compare != null ? list.any(compare) : list.contains(value);
    if (!present) list.add(value);
    return list;
  }

  /// Returns a new list with the first [value] removed if it is present, or
  /// with [value] added at the end if it is not.
  ///
  /// The original iterable is never changed.
  ///
  /// ```dart
  /// [1, 2].withToggled(2); // [1]
  /// [1, 2].withToggled(3); // [1, 2, 3]
  /// ```
  List<T> withToggled(T value) {
    final list = orEmpty().toList();
    if (!list.remove(value)) list.add(value);
    return list;
  }

  /// Returns the element at position [index] % [length].
  T? loop(int index) {
    if (isBlank) return null;

    final list = this!.toList();
    return list[index % list.length];
  }

  /// Returns the element after the first occurrence of [value], wrapping
  /// round to the first element after the last one. Returns `null` when
  /// [value] is not found.
  ///
  /// ```dart
  /// [1, 2, 3].after(1); // 2
  /// [1, 2, 3].after(3); // 1
  /// [1, 2, 3].after(9); // null
  /// ```
  T? after(T value) {
    final list = asList();
    final index = list.indexOf(value);
    return index == -1 ? null : list[(index + 1) % list.length];
  }

  /// Returns the elements with [separator] between each pair, and also
  /// before the first element when [start] is `true` and after the last
  /// one when [end] is `true`. An empty iterable stays empty.
  ///
  /// ```dart
  /// [1, 2, 3].separateBy(0); // [1, 0, 2, 0, 3]
  /// [1, 2].separateBy(0, start: true, end: true); // [0, 1, 0, 2, 0]
  /// ```
  List<T> separateBy(T separator, {bool start = false, bool end = false}) {
    if (isBlank) return <T>[];
    return [
      if (start) separator,
      ...this!.expand((element) => [separator, element]).skip(1),
      if (end) separator,
    ];
  }

  /// Returns a new list with [hugger] at the beginning and at the end.
  Iterable<T> wrapBy(T hugger) => isBlank ? <T>[] : [hugger, ...this!, hugger];

  /// Returns the first element matching [test] with an index from [start]
  /// (inclusive) to [end] (exclusive, defaults to the length), or `null`.
  ///
  /// Indices outside the list are clamped to it.
  ///
  /// ```dart
  /// final numbers = [1, 2, 3, 4, 5];
  /// numbers.find((e) => e.isEven); // 2
  /// numbers.find((e) => e.isEven, start: 2); // 4
  /// numbers.find((e) => e.isEven, start: 10); // null
  /// ```
  T? find(bool Function(T) test, {int start = 0, int? end}) {
    final list = asList();
    final to = (end ?? list.length).clamp(0, list.length);
    for (var i = start.clamp(0, list.length); i < to; i++) {
      if (test(list[i])) return list[i];
    }
    return null;
  }
}
