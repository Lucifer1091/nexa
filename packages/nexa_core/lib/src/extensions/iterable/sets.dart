import 'dart:math' as math;

import '../../constants/types.dart';
import './validators.dart';

/// Comparisons and helpers for sets.
///
/// A `null` set, on either side, is treated as an empty set.
extension MySetHelpers<T> on Set<T>? {
  /// Returns `true` if this set and [other] contain exactly the same elements.
  ///
  /// Example:
  /// ```dart
  /// var set = {'a', 'b', 'c'};
  /// set.isEqualTo({'b', 'a', 'c'}); // true
  /// set.isEqualTo({'b', 'a', 'f'}); // false
  /// set.isEqualTo({'a', 'b'}); // false
  /// set.isEqualTo({'a', 'b', 'c', 'd'}); // false
  /// ```
  bool isEqualTo(Set<Object?>? other) {
    final (a, b) = (_orEmpty, other ?? const {});
    return a.length == b.length && a.containsAll(b);
  }

  /// Returns `true` if this set and [other] have no elements in common.
  ///
  /// Example:
  /// ```dart
  /// var set = {'a', 'b', 'c'};
  /// set.isDisjointWith({'d', 'e', 'f'}); // true
  /// set.isDisjointWith({'d', 'e', 'b'}); // false
  /// ```
  bool isDisjointWith(Set<Object?>? other) => !isIntersectingWith(other);

  /// Returns `true` if this set and [other] have at least one element in common.
  ///
  /// Example:
  /// ```dart
  /// var set = {'a', 'b', 'c'};
  /// set.isIntersectingWith({'d', 'e', 'b'}); // true
  /// set.isIntersectingWith({'d', 'e', 'f'}); // false
  /// ```
  bool isIntersectingWith(Set<Object?>? other) =>
      other != null && other.any(_orEmpty.contains);

  /// Returns `true` if every element of this set is contained in [other].
  ///
  /// Example:
  /// ```dart
  /// var set = {'a', 'b', 'c'};
  /// set.isSubsetOf({'a', 'b', 'c', 'd'}); // true
  /// set.isSubsetOf({'a', 'b', 'c'}); // true
  /// set.isSubsetOf({'a', 'b', 'f'}); // false
  /// ```
  bool isSubsetOf(Set<Object?>? other) {
    final (a, b) = (_orEmpty, other ?? const {});
    return a.length <= b.length && b.containsAll(a);
  }

  /// Returns `true` if every element of [other] is contained in this set.
  ///
  /// ```dart
  /// var set = {'a', 'b', 'c'};
  /// set.isSupersetOf({'a', 'b'}); // true
  /// set.isSupersetOf({'a', 'b', 'c'}); // true
  /// set.isSupersetOf({'a', 'b', 'f'}); // false
  /// ```
  bool isSupersetOf(Set<Object?>? other) {
    final (a, b) = (_orEmpty, other ?? const {});
    return a.length >= b.length && a.containsAll(b);
  }

  /// Returns `true` if every element of this set is contained in [other] and
  /// at least one element of [other] is not contained in this set.
  ///
  /// Example:
  /// ```dart
  /// var set = {'a', 'b', 'c'};
  /// set.isStrictSubsetOf({'a', 'b', 'c', 'd'}); // true
  /// set.isStrictSubsetOf({'a', 'b', 'c'}); // false
  /// set.isStrictSubsetOf({'a', 'b', 'f'}); // false
  /// ```
  bool isStrictSubsetOf(Set<Object?>? other) {
    final (a, b) = (_orEmpty, other ?? const {});
    return a.length < b.length && b.containsAll(a);
  }

  /// Returns `true` if every element of [other] is contained in this set and
  /// at least one element of this set is not contained in [other].
  ///
  /// ```dart
  /// var set = {'a', 'b', 'c'};
  /// set.isStrictSupersetOf({'a', 'b'}); // true
  /// set.isStrictSupersetOf({'a', 'b', 'c'}); // false
  /// set.isStrictSupersetOf({'a', 'b', 'f'}); // false
  /// ```
  bool isStrictSupersetOf(Set<Object?>? other) {
    final (a, b) = (_orEmpty, other ?? const {});
    return a.length > b.length && a.containsAll(b);
  }

  Set<Object?> get _orEmpty => this ?? const {};

  /// Removes a random element of this set and returns it.
  ///
  /// Returns `null` if the set is empty.
  ///
  /// Pass [random] (for example `Random(42)`) for repeatable results.
  T? takeRandom([math.Random? random]) {
    if (isBlank) return null;

    final element = this!.elementAt(
      (random ?? math.Random()).nextInt(this!.length),
    );
    this!.remove(element);
    return element;
  }

  /// Returns a map grouping all elements of this set with the same value for
  /// [classifier].
  ///
  /// Example:
  /// ```dart
  /// {'aaa', 'bbb', 'cc', 'a', 'bb'}.classify<int>((e) => e.length);
  /// // Returns {
  /// //   1: {'a'},
  /// //   2: {'cc', 'bb'},
  /// //   3: {'aaa', 'bbb'}
  /// // }
  /// ```
  Map<K, Set<T>> classify<K>(Transformer<T, K> classifier) {
    if (isBlank) return {};

    final groups = <K, Set<T>>{};
    for (final e in this!) {
      groups.putIfAbsent(classifier(e), () => <T>{}).add(e);
    }
    return groups;
  }
}
