import 'dart:collection';

import '../../constants/types.dart';
import './sanitizers.dart';

/// Arithmetic-like operators for iterables.
///
/// Adds `*`, `+`, and `-` semantics for repetition, append, and exclusion.
extension MyIterableOperators<T> on Iterable<T> {
  /// Returns a new list with this collection repeated [times] times.
  ///
  /// ```dart
  /// [1, 2] * 3; // [1, 2, 1, 2, 1, 2]
  /// ```
  List<T> operator *(int times) => [for (var i = 0; i < times; i++) ...this];

  /// Returns a new list with the elements of [elements] after this
  /// collection's.
  ///
  /// On a `List`, Dart's own `List.+` is used instead, which gives the same
  /// result but only accepts another `List`.
  ///
  /// ```dart
  /// {1, 2} + [3]; // [1, 2, 3]
  /// ```
  List<T> operator +(Iterable<T> elements) => append(elements).toList();

  /// Returns a new list containing all elements of this collection except the
  /// elements contained in the given [elements] collection.
  List<T> operator -(Iterable<T> elements) => except(elements).toList();
}

/// Utility mutations and partitioning helpers for nullable lists.
extension MyNullableListHelpers<T> on List<T>? {
  /// Removes every element equal to [item], in place.
  ///
  /// ```dart
  /// final list = [1, 2, 1];
  /// list.removeEvery(1); // list is [2]
  /// ```
  void removeEvery(T item) => this?.removeWhere((element) => element == item);
}

/// Supercharged extensions on [Iterable] like [List] and [Set].
extension MyIterableReplace<T> on Iterable<T> {
  /// Lazily returns all values without the last one.
  ///
  /// Example:
  /// ```dart
  /// [1, 2, 3].withoutLast(); // [1, 2]
  /// [].withoutLast(); // [];
  /// ```
  Iterable<T> withoutLast() sync* {
    final iter = iterator;

    final hasFirst = iter.moveNext();

    if (!hasFirst) return;

    while (true) {
      final value = iter.current;
      final isLastOne = !iter.moveNext();
      if (!isLastOne) {
        yield value;
      } else {
        break;
      }
    }
  }

  /// Replaces every element that matches the [comparator] with [replacement].
  ///
  /// Example:
  /// ```dart
  /// [1, 2, 3].replaceWhere((n) => n < 3, 0); // [0, 0, 3]
  /// ```
  Iterable<T> replaceWhere(Predicate<T> comparator, T replacement) sync* {
    final it = iterator;

    while (it.moveNext()) {
      if (comparator(it.current)) {
        yield replacement;
      } else {
        yield it.current;
      }
    }
  }

  /// Replaces the first element that matches the [comparator] with [replacement].
  ///
  /// Example:
  /// ```dart
  /// [1, 2, 3].replaceFirstWhere((n) => n < 3, 0); // [0, 2, 3]
  /// ```
  Iterable<T> replaceFirstWhere(Predicate<T> comparator, T replacement) sync* {
    final it = iterator;
    while (it.moveNext()) {
      if (comparator(it.current)) {
        yield replacement;
        while (it.moveNext()) {
          yield it.current;
        }
      } else {
        yield it.current;
      }
    }
  }

  /// Replaces an item in the list with [replacement] where [comparator] returns
  /// true. Returns true if an item is replaced, false otherwise.
  Iterable<T> replaceLastWhere(Predicate<T> comparator, T replacement) sync* {
    final list = toList();
    final index = list.lastIndexWhere(comparator);
    if (index == -1) {
      yield* list;
      return;
    }

    list[index] = replacement;
    yield* list;
  }
}

/// Mutation-like utilities for non-null lists.
extension MyListUtils<T> on List<T> {
  /// Returns a new list with the elements of this list followed by [other].
  ///
  /// When [unique] is `true`, elements of [other] already in the result are
  /// skipped. Equality uses `==`/`hashCode`, or [compare] when given; with
  /// [compare] each element is checked against the whole result, so prefer the
  /// default for large lists.
  ///
  /// ```dart
  /// [1, 2].mergeWith([2, 3]); // [1, 2, 2, 3]
  /// [1, 2].mergeWith([2, 3], unique: true); // [1, 2, 3]
  /// ```
  List<T> mergeWith(List<T> other, {bool unique = false, IsEqual<T>? compare}) {
    if (!unique) return [...this, ...other];

    final list = <T>[...this];
    if (compare != null) {
      for (final item in other) {
        if (!list.any((e) => compare(e, item))) list.add(item);
      }
    } else {
      final seen = list.toSet();
      for (final item in other) {
        if (seen.add(item)) list.add(item);
      }
    }
    return list;
  }

  /// Remove null or empty elements from the list.
  /// Returns a new list with null or empty elements removed.
  List<T> compact() {
    final list = <T>[];
    for (final item in this) {
      if (item == null) {
        continue;
      } else if (item is String) {
        if (item.isNotEmpty) list.add(item);
      } else if (item is Iterable) {
        if (item.isNotEmpty) list.add(item);
      } else if (item is Map) {
        if (item.isNotEmpty) list.add(item);
      } else {
        list.add(item);
      }
    }
    return list;
  }

  /// Replaces the contents of this list with [other], in place.
  ///
  /// Passing this list itself leaves it unchanged.
  ///
  /// ```dart
  /// final list = [1, 2];
  /// list.clearAndAddAll([3]); // list is [3]
  /// ```
  void clearAndAddAll(Iterable<T> other) {
    if (identical(this, other)) return;
    final items = List<T>.of(other);
    clear();
    addAll(items);
  }
}

/// Extension methods for any [List].
extension MyListMutations<T> on List<T> {
  /// Adds [value] to the end of this list
  /// only if it's not null.
  ///
  /// The list must be growable.
  bool addIfNotNull(T? value) {
    if (value != null) {
      add(value);
      return true;
    } else {
      return false;
    }
  }
}

/// Duplicate-handling and identity-based update helpers for iterables.
extension MyIterableExtras<T> on Iterable<T> {
  /// Restricts some item to one of those present in this iterable.
  ///
  /// Returns the [item] itself, if it's present in this iterable. Otherwise,
  /// return [orElse]. For example:
  ///
  /// ```dart
  /// var primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31];
  /// primes.restrict(14, orElse: -1); // Returns -1.
  /// primes.restrict(7, orElse: -1); // Returns 7.
  /// ```
  ///
  T restrict(T? item, {required T orElse}) =>
      contains(item) ? item as T : orElse;

  /// Finds duplicates and then returns a [Set] with the duplicated elements.
  /// If there are no duplicates, an empty [Set] is returned.
  Set<T> findDuplicates() {
    final Set<T> duplicates = <T>{};
    final Set<T> auxSet = HashSet<T>();
    for (final T element in this) {
      if (!auxSet.add(element)) duplicates.add(element);
    }
    return duplicates;
  }

  /// Returns a copy where each element whose [id] matches one in [newItems]
  /// is replaced by that item; the remaining [newItems] are added at the end.
  ///
  /// ```dart
  /// users.updateById([updatedUser, newUser], (u) => u.id);
  /// ```
  List<T> updateById<K>(Iterable<T> newItems, K Function(T item) id) {
    final pending = <K, T>{for (final item in newItems) id(item): item};
    return [
      for (final item in this)
        if (pending.containsKey(id(item)))
          pending.remove(id(item)) as T
        else
          item,
      ...pending.values,
    ];
  }
}

/// Additional functional helpers for non-null iterables.
extension MyIterableConcat<T> on Iterable<T> {
  /// Returns a new lazy [Iterable] containing all elements of [elements]
  /// followed by all elements of this collection.
  Iterable<T> prepend(Iterable<T> elements) sync* {
    yield* elements;
    yield* this;
  }

  /// Returns a new lazy [Iterable] containing all elements of this collection
  /// followed by all elements of [elements].
  Iterable<T> append(Iterable<T> elements) sync* {
    yield* this;
    yield* elements;
  }

  /// Returns a new [Stream] with all elements of this collection.
  Stream<T> asStream() => Stream.fromIterable(this);

  /// Splits the elements into those matching [predicate] and the rest,
  /// keeping order.
  ///
  /// ```dart
  /// final (evens, odds) = [1, 2, 3, 4].partition((e) => e.isEven);
  /// // evens: [2, 4], odds: [1, 3]
  /// ```
  (List<T>, List<T>) partition(bool Function(T element) predicate) {
    final matching = <T>[], rest = <T>[];
    for (final element in this) {
      (predicate(element) ? matching : rest).add(element);
    }
    return (matching, rest);
  }
}
