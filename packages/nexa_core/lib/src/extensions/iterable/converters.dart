import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;

import '../../constants/types.dart';
import './sanitizers.dart';
import './validators.dart';

/// The zero of type [T]: `0.0` for [double], otherwise `0`.
///
/// Using `0` for `num` keeps sums of ints as ints when [T] is inferred as
/// `num`.
T _zero<T extends num>() => T == double ? 0.0 as T : 0 as T;

/// The one of type [T]: `1.0` for [double], otherwise `1`.
T _one<T extends num>() => T == double ? 1.0 as T : 1 as T;

/// Statistical and aggregation helpers for nullable numeric iterables.
///
/// Most methods return fallbacks when the iterable is `null` or empty.
extension MyNumIterable<T extends num> on Iterable<T>? {
  /// The sum of the elements, or `0` when empty.
  ///
  /// The result keeps the element type, so a `List<int>` gives an `int`.
  ///
  /// ```dart
  /// [1, 2, 3].sum(); // 6
  /// <double>[].sum(); // 0.0
  /// ```
  T sum() => orEmpty().fold<T>(_zero<T>(), (a, b) => a + b as T);

  /// The product of the elements, or `1` when empty.
  ///
  /// ```dart
  /// [2, 3, 4].prod(); // 24
  /// ```
  T prod() => orEmpty().fold<T>(_one<T>(), (a, b) => a * b as T);

  /// The arithmetic mean of the elements, or `null` when empty.
  ///
  /// ```dart
  /// [1, 2, 3, 4].averageOrNull(); // 2.5
  /// ```
  double? averageOrNull() => isBlank ? null : sum() / length;

  /// The largest element, or `null` when empty.
  ///
  /// ```dart
  /// [3, 9, 1].maxOrNull(); // 9
  /// ```
  T? maxOrNull() => isBlank ? null : this!.reduce(math.max);

  /// The index of the first largest element, or `-1` when empty.
  ///
  /// ```dart
  /// [3, 9, 1, 9].maxIndex; // 1
  /// ```
  int get maxIndex => _extremeIndex((a, b) => a > b);

  /// The smallest element, or `null` when empty.
  ///
  /// ```dart
  /// [3, 9, 1].minOrNull(); // 1
  /// ```
  T? minOrNull() => isBlank ? null : this!.reduce(math.min);

  /// The index of the first smallest element, or `-1` when empty.
  ///
  /// ```dart
  /// [3, 1, 9, 1].minIndex; // 1
  /// ```
  int get minIndex => _extremeIndex((a, b) => a < b);

  int _extremeIndex(bool Function(T a, T b) better) {
    var index = -1, i = 0;
    late T best;
    for (final value in orEmpty()) {
      if (index == -1 || better(value, best)) (index, best) = (i, value);
      i++;
    }
    return index;
  }

  /// Calculates the median of all elements in the list.
  ///
  /// Returns `null` when the list is empty.
  ///
  /// Example:
  /// ```dart
  /// List<int> numbers = [1, 2, 3, 4];
  /// print(numbers.median()); // Output: 2.5
  /// ```
  num? median() {
    if (isBlank) return null;

    final sorted = [...this!]..sort();
    final middle = length ~/ 2;

    if (length.isEven) return (sorted[middle - 1] + sorted[middle]) / 2;

    return sorted[middle];
  }

  /// Finds the mode(s) of the numbers in the iterable.
  ///
  /// Returns a list of numbers that appear most frequently.
  List<num>? mode() {
    if (isBlank) return null;

    final frequencyMap = <num, int>{};
    for (final value in this!) {
      frequencyMap[value] = (frequencyMap[value] ?? 0) + 1;
    }

    final maxFrequency = frequencyMap.values.reduce(math.max);
    return frequencyMap.entries
        .where((entry) => entry.value == maxFrequency)
        .map((entry) => entry.key)
        .toList();
  }

  /// The population variance of the elements (dividing by the count, not
  /// count − 1), or `null` when empty.
  ///
  /// ```dart
  /// [2, 4, 4, 4, 5, 5, 7, 9].variance(); // 4.0
  /// ```
  double? variance() {
    final mean = averageOrNull();
    if (mean == null) return null;
    return orEmpty().map((value) => math.pow(value - mean, 2)).averageOrNull();
  }

  /// The population standard deviation (the square root of [variance]), or
  /// `null` when empty.
  ///
  /// ```dart
  /// [2, 4, 4, 4, 5, 5, 7, 9].standardDeviation(); // 2.0
  /// ```
  double? standardDeviation() {
    final v = variance();
    return v == null ? null : math.sqrt(v);
  }

  /// Returns the [percentile] (0–100) of the elements using the
  /// nearest-rank method, or `null` when empty.
  ///
  /// Throws a [RangeError] when [percentile] is outside 0–100.
  ///
  /// ```dart
  /// [1, 2, 3, 4, 5].percentile(50); // 3
  /// ```
  num? percentile(double percentile) {
    if (percentile < 0 || percentile > 100) {
      throw RangeError.range(percentile, 0, 100, 'percentile');
    }
    if (isBlank) return null;
    final sorted = List<num>.of(this!)..sort();
    return sorted[((percentile / 100) * (sorted.length - 1)).round()];
  }
}

/// Common extensions for iterables composed of enums
extension MyEnumIterable<T extends Enum> on Iterable<T> {
  /// Returns the enum in the iterable with the same name as [name], if found.
  ///
  /// Searches through the iterable to find an enum whose `name` property
  /// matches the provided [name].
  ///
  /// Returns `null` if no matching enum is found.
  ///
  /// Example:
  /// ```dart
  ///
  /// enum Fruit {
  ///   apple,
  ///   banana,
  ///   orange,
  /// }
  ///
  /// Fruit? foundFruit = Fruit.values.byNameOrNull('banana'); // Returns Fruit.banana
  /// ```
  T? byNameOrNull(String name) {
    for (final value in this) {
      if (value.name == name) return value;
    }
    return null;
  }

  /// Returns the enum value whose `name` equals [name], or [orElse] if there is
  /// none.
  T byNameOr(String name, T orElse) => byNameOrNull(name) ?? orElse;
}

/// General-purpose functional helpers for nullable iterables.
extension MyIterableAggregates<T> on Iterable<T>? {
  /// Returns the sum of [selector] over the elements; `0` when empty.
  ///
  /// ```dart
  /// orders.sumBy((o) => o.total);
  /// ```
  R sumBy<R extends num>(Transformer<T, R> selector) => orEmpty().fold<R>(
    _zero<R>(),
    (previous, element) => previous + selector(element) as R,
  );

  /// Returns the product of [selector] over the elements; `1` when empty.
  ///
  /// ```dart
  /// [2, 3].prodBy((e) => e); // 6
  /// ```
  R prodBy<R extends num>(Transformer<T, R> selector) => orEmpty().fold<R>(
    _one<R>(),
    (previous, element) => previous * selector(element) as R,
  );

  /// Returns the average of [selector] over the elements; `0` when empty.
  ///
  /// ```dart
  /// orders.averageBy((o) => o.total);
  /// ```
  double averageBy<R extends num>(Transformer<T, R> selector) =>
      isBlank ? 0 : sumBy(selector) / length;

  /// Returns the element with the largest [key], or `null` when empty.
  ///
  /// When several elements share the largest key, the first one wins.
  ///
  /// ```dart
  /// ['bb', 'a', 'ccc'].maxBy((s) => s.length); // 'ccc'
  /// users.maxBy((u) => u.age); // the oldest user
  /// ```
  T? maxBy<K extends Comparable<Object>>(K Function(T element) key) =>
      _extremeBy(key, (order) => order > 0);

  /// Returns the element with the smallest [key], or `null` when empty.
  ///
  /// When several elements share the smallest key, the first one wins.
  ///
  /// ```dart
  /// ['bb', 'a', 'ccc'].minBy((s) => s.length); // 'a'
  /// users.minBy((u) => u.age); // the youngest user
  /// ```
  T? minBy<K extends Comparable<Object>>(K Function(T element) key) =>
      _extremeBy(key, (order) => order < 0);

  T? _extremeBy<K extends Comparable<Object>>(
    K Function(T element) key,
    bool Function(int order) better,
  ) {
    (T, K)? best;
    for (final element in orEmpty()) {
      final k = key(element);
      if (best == null || better(k.compareTo(best.$2))) best = (element, k);
    }
    return best?.$1;
  }

  /// Returns a map that contains [MapEntry]s provided by a [transform] function.
  ///
  /// If two elements share the same key, the last one gets added to the map.
  ///
  /// Example:
  /// ```dart
  /// [1, 2, 3].associate((e) => MapEntry('key_$e', e * 100)); // {'key_1': 100, 'key_2': 200, 'key_3': 300}
  /// ```
  Map<K, V> associate<K, V>(Transformer<T, MapEntry<K, V>> transform) {
    if (isBlank) return <K, V>{};

    return Map.fromEntries(this!.map(transform));
  }

  /// Returns a map where every element is associated by a key produced from
  /// the [transform] function.
  ///
  /// If two elements share the same key, the last one gets added to the map.
  ///
  /// Example:
  /// ```dart
  /// ['a', 'ab', 'abc'].associateBy((e) => e.length); // {1: 'a', 2: 'ab', 3: 'abc'}
  /// ```
  Map<K, T> associateBy<K>(Transformer<T, K> transform) {
    if (isBlank) return <K, T>{};

    final map = <K, T>{};
    for (final element in this!) {
      final key = transform(element);
      map[key] = element;
    }
    return map;
  }

  /// Returns a map where every element is used as a key that is associated
  /// with a value produced by the [transform] function.
  ///
  /// Example:
  /// ```dart
  /// [1, 2, 3].associateWith((e) => e * 1000); // {1: 1000, 2: 2000, 3: 3000}
  /// ```
  Map<T, V> associateWith<V>(Transformer<T, V> transform) {
    if (isBlank) return <T, V>{};

    final map = <T, V>{};
    for (final element in this!) {
      map[element] = transform(element);
    }
    return map;
  }

  /// Groups the elements by the key returned by [selector].
  ///
  /// Each group keeps the elements in iteration order. If [transform] is given,
  /// the group stores `transform(element)` instead of the element itself.
  /// Returns an empty map when the iterable is `null` or empty.
  Map<K, List<V>> groupBy<K, V>(
    Transformer<T, K> selector, {
    Transformer<T, V>? transform,
  }) {
    if (isBlank) return <K, List<V>>{};

    final transformFn = transform ?? (element) => element as V;

    final map = <K, List<V>>{};

    for (final element in this!) {
      final key = selector(element);

      if (!map.containsKey(key)) map[key] = [];

      map[key]!.add(transformFn(element));
    }

    return map;
  }

  /// Returns the distinct elements, keeping the first of each, in order.
  ///
  /// ```dart
  /// [1, 2, 1, 3].distinct(); // [1, 2, 3]
  /// ```
  Iterable<T> distinct() => {...?this}.toList();

  /// Returns the elements with a distinct [selector] key, keeping the first
  /// element for each key, in order.
  ///
  /// ```dart
  /// ['apple', 'avocado', 'banana'].distinctBy((s) => s[0]); // [apple, banana]
  /// ```
  Iterable<T> distinctBy<K>(Transformer<T, K> selector) {
    final seen = <K>{};
    return orEmpty().where((element) => seen.add(selector(element))).toList();
  }

  /// Returns a set of the elements that are also in [other].
  ///
  /// ```dart
  /// [1, 2, 3].intersect([2, 3, 4]); // {2, 3}
  /// ```
  Set<T> intersect(Iterable<T> other) => {...?this}..retainAll(other);

  /// Returns a set of the elements that are not in [other].
  ///
  /// ```dart
  /// [1, 2, 3].subtract([2]); // {1, 3}
  /// ```
  Set<T> subtract(Iterable<T> other) => {...?this}..removeAll(other);

  /// Returns a set of the elements in this or [other].
  ///
  /// ```dart
  /// [1, 2].union([2, 3]); // {1, 2, 3}
  /// ```
  Set<T> union(Iterable<T> other) => {...?this, ...other};

  /// Returns the number of elements matching the given [predicate].
  int count([Predicate<T>? predicate]) {
    if (isBlank) return 0;
    if (predicate == null) return length;

    return this!.where(predicate).length;
  }

  /// Lazily calls [action] on each element as it is iterated, passing the
  /// element through unchanged.
  ///
  /// ```dart
  /// final doubled = [1, 2].onEach(print).map((e) => e * 2).toList();
  /// ```
  Iterable<T> onEach(void Function(T value) action) sync* {
    for (final element in orEmpty()) {
      action(element);
      yield element;
    }
  }
}

/// Read helpers for nullable iterables, including safe index accessors and
/// utility transformations.
extension MyIterableGetters<T> on Iterable<T>? {
  /// Returns this Iterable if it's not `null` and the empty list otherwise.
  Iterable<T> orEmpty() => this ?? [];

  /// Returns this iterable as a list, or an empty list when `null`.
  List<T> asList() => this?.toList() ?? <T>[];

  /// Returns the element at [index], or the result of [orElse] when [index]
  /// is out of range.
  ///
  /// ```dart
  /// final list = [1, 2, 3, 4];
  /// final first = list.getOrElse(0, (_) => -1); // 1
  /// final fifth = list.getOrElse(4, (_) => -1); // -1
  /// ```
  T getOrElse(int index, Transformer<int, T> orElse) {
    if (index >= 0) {
      var i = 0;
      for (final element in orEmpty()) {
        if (i++ == index) return element;
      }
    }
    return orElse(index);
  }

  /// Returns the first element matching the given [predicate], or `null` if no
  /// such element was found.
  ///
  /// ```dart
  /// final list = ['a', 'Test'];
  /// final firstLong= list.firstWhereOrNull((e) => e.length > 1); // 'Test'
  /// final firstVeryLong = list.firstWhereOrNull((e) => e.length > 5); // null
  /// ```
  T? firstWhereOrNull(Predicate<T> predicate) {
    if (isBlank) return null;

    for (final element in this!) {
      if (predicate(element)) return element;
    }
    return null;
  }

  /// Returns the last element matching [predicate], or `null` if none does.
  ///
  /// ```dart
  /// [1, 2, 3, 4].lastWhereOrNull((e) => e.isEven); // 4
  /// ```
  T? lastWhereOrNull(Predicate<T> predicate) {
    T? match;
    for (final element in orEmpty()) {
      if (predicate(element)) match = element;
    }
    return match;
  }

  /// Runs [action] for each element one at a time, waiting for each call to
  /// finish before starting the next.
  ///
  /// ```dart
  /// await ids.forEachAsync(api.delete);
  /// ```
  Future<void> forEachAsync(FutureOr<void> Function(T e) action) async {
    for (final item in orEmpty()) {
      await action(item);
    }
  }

  /// Maps each element with [action] one at a time, waiting for each call to
  /// finish before starting the next, and returns the results in order.
  ///
  /// To run the calls concurrently, use `Future.wait(items.map(action))`.
  ///
  /// ```dart
  /// final users = await ids.asyncMap(api.fetchUser);
  /// ```
  Future<List<S>> asyncMap<S>(FutureOr<S> Function(T e) action) async {
    final results = <S>[];
    for (final item in orEmpty()) {
      results.add(await action(item));
    }
    return results;
  }

  /// Returns a random element, or `null` when empty.
  ///
  /// Pass [random] (for example `Random(42)`) for repeatable results.
  ///
  /// ```dart
  /// [1, 2, 3].randomOrNull(); // 1, 2 or 3
  /// ```
  T? randomOrNull([math.Random? random]) =>
      isBlank ? null : this!.random(random);

  /// Returns a random element, or [value] when empty.
  ///
  /// ```dart
  /// <int>[].randomOr(0); // 0
  /// ```
  T randomOr(T value, [math.Random? random]) =>
      isBlank ? value : this!.random(random);

  /// Returns up to [count] distinct elements in random order.
  ///
  /// ```dart
  /// [1, 2, 3, 4].randomSublist(2); // e.g. [3, 1]
  /// ```
  List<T> randomSublist(int count, [math.Random? random]) =>
      (List<T>.of(orEmpty())..shuffle(random)).take(count).toList();

  /// Returns an [Iterable] containing the first [end] elements of [Iterable],
  /// excluding the first [start] elements.
  ///
  /// This method is a generalization of [List.getRange] to [Iterable]s,
  /// and obeys the same contract.
  ///
  /// Example:
  /// ```dart
  /// {3, 8, 12, 4, 1}.getRange(2, 4); // [12, 4]
  /// ```
  Iterable<T> getRange(int start, int end) {
    if (isBlank) return Iterable.empty();

    RangeError.checkValidRange(start, end, length);
    return this!.skip(start).take(end - start);
  }

  /// Returns a new lazy [Iterable] of values built from the elements of this
  /// collection and the [other] collection with the same index.
  ///
  /// Using the provided [transform] function applied to each pair of elements.
  /// The returned list has length of the shortest collection.
  ///
  /// Example (with added type definitions for [transform] parameters):
  ///
  /// ```dart
  ///final amounts = [2, 3, 4];
  ///final animals = ['dogs', 'birds', 'cats'];
  ///final all = amounts.zip(
  ///  animals,
  ///  (int amount, String animal) => '$amount $animal'
  ///);  // returns: ['2 dogs', '3 birds', '4 cats']
  /// ```
  Iterable<V> zip<R, V>(
    Iterable<R> other,
    V Function(T a, R b) transform,
  ) sync* {
    if (isBlank || other.isBlank) return;

    final it1 = this!.iterator;
    final it2 = other.iterator;

    while (it1.moveNext() && it2.moveNext()) {
      yield transform(it1.current, it2.current);
    }
  }

  /// Returns the elements from [start] (inclusive) to [end] (exclusive),
  /// like JavaScript's `slice`.
  ///
  /// Negative indices count from the end, and [end] defaults to the length.
  /// Throws a [RangeError] when the resolved range is invalid.
  ///
  /// ```dart
  /// [1, 2, 3, 4].slice(1); // [2, 3, 4]
  /// [1, 2, 3, 4].slice(1, 3); // [2, 3]
  /// [1, 2, 3, 4].slice(-2); // [3, 4]
  /// [1, 2, 3, 4].slice(0, -1); // [1, 2, 3]
  /// ```
  List<T> slice(int start, [int? end]) {
    final list = this is List<T> ? this! as List<T> : List<T>.of(orEmpty());
    final from = start < 0 ? start + list.length : start;
    final to = end == null ? list.length : (end < 0 ? end + list.length : end);
    return list.sublist(from, to);
  }

  /// Splits the elements into lists of [size]; the last one may be shorter.
  ///
  /// When [fill] is given, the last list is padded with its results up to
  /// [size]. An empty iterable gives no chunks. Throws an [ArgumentError]
  /// when [size] is not positive.
  ///
  /// ```dart
  /// [1, 2, 3, 4, 5].chunks(2); // [[1, 2], [3, 4], [5]]
  /// [1, 2, 3].chunks(2, fill: () => 0); // [[1, 2], [3, 0]]
  /// ```
  Iterable<List<T>> chunks(int size, {T Function()? fill}) sync* {
    if (size <= 0) throw ArgumentError.value(size, 'size', 'must be positive');
    var chunk = <T>[];
    for (final element in orEmpty()) {
      chunk.add(element);
      if (chunk.length == size) {
        yield chunk;
        chunk = <T>[];
      }
    }
    if (chunk.isEmpty) return;
    if (fill != null) {
      while (chunk.length < size) {
        chunk.add(fill());
      }
    }
    yield chunk;
  }

  /// Splits the elements into runs, starting a new run whenever [predicate]
  /// returns `false` for two neighbours. An empty iterable gives no runs.
  ///
  /// ```dart
  /// [1, 2, 4, 5, 7].chunkWhile((a, b) => b == a + 1); // [[1, 2], [4, 5], [7]]
  /// ```
  Iterable<List<T>> chunkWhile(bool Function(T, T) predicate) sync* {
    final iterator = orEmpty().iterator;
    if (!iterator.moveNext()) return;
    var previous = iterator.current;
    var chunk = <T>[previous];
    while (iterator.moveNext()) {
      final element = iterator.current;
      if (predicate(previous, element)) {
        chunk.add(element);
      } else {
        yield chunk;
        chunk = <T>[element];
      }
      previous = element;
    }
    yield chunk;
  }

  /// Splits this collection into a lazy [Iterable], where each split will be
  /// created if [predicate] returns `true` for a pair of consecutive entries.
  ///
  /// For example, one could split the iterable at each changed value like this:
  /// ```dart
  /// final list = [1, 1, 1, 2, 2, 1, 4, 4];
  /// final split = list.splitWhen((a, b) => a != b);
  /// ```
  ///
  /// In that example, `split` would consist of `[1, 1, 1]`, `[2, 2]`,
  /// `[1]`, `[4, 4]`.
  ///
  /// See also:
  ///  - [chunkWhile], which works similarly but with a reverted [predicate].
  Iterable<List<T>> splitWhen(bool Function(T, T) predicate) {
    return chunkWhile((a, b) => !predicate(a, b));
  }

  /// Splits this collection at every element matching [isSeparator].
  ///
  /// The separators are dropped, and so are empty groups between consecutive
  /// separators.
  ///
  /// ```dart
  /// [1, 2, 0, 3, 4, 0, 5].splitWhere((e) => e == 0); // [[1, 2], [3, 4], [5]]
  /// ```
  List<List<T>> splitWhere(Predicate<T> isSeparator) {
    final groups = <List<T>>[];
    var current = <T>[];
    for (final element in orEmpty()) {
      if (!isSeparator(element)) {
        current.add(element);
      } else if (current.isNotEmpty) {
        groups.add(current);
        current = <T>[];
      }
    }
    if (current.isNotEmpty) groups.add(current);
    return groups;
  }

  /// Returns a new lazy [Iterable] of windows of the given [size] sliding along
  /// this collection with the given [step].
  ///
  /// Partial windows are included only when [partialWindows] is `true`.
  ///
  /// Both [size] and [step] must be positive and can be greater than the number
  /// of elements in this collection. An empty iterable gives no windows.
  Iterable<List<T>> windowed(
    int size, {
    int step = 1,
    bool partialWindows = false,
  }) sync* {
    if (size <= 0 || step <= 0) {
      throw ArgumentError(
        'Size and step must be positive integers greater than 0.',
      );
    }

    if (isBlank) return;

    final gap = step - size;

    if (gap >= 0) {
      var buffer = <T>[];
      var skip = 0;
      for (final element in this!) {
        if (skip > 0) {
          skip -= 1;
          continue;
        }
        buffer.add(element);
        if (buffer.length == size) {
          yield buffer;
          buffer = <T>[];
          skip = gap;
        }
      }
      if (buffer.isNotEmpty && (partialWindows || buffer.length == size)) {
        yield buffer;
      }
    } else {
      final buffer = ListQueue<T>(size);
      for (final element in this!) {
        buffer.add(element);
        if (buffer.length == size) {
          yield buffer.toList();
          for (var i = 0; i < step; i++) {
            buffer.removeFirst();
          }
        }
      }
      if (partialWindows) {
        while (buffer.length > step) {
          yield buffer.toList();
          for (var i = 0; i < step; i++) {
            buffer.removeFirst();
          }
        }
        if (buffer.isNotEmpty) {
          yield buffer.toList();
        }
      }
    }
  }

  /// Calls [action] with the index and value of each element.
  ///
  /// ```dart
  /// ['a', 'b'].forEachIndexed((i, e) => print('$i: $e'));
  /// ```
  void forEachIndexed(MapIndexedValue<T, void> action) {
    var index = 0;
    for (final element in orEmpty()) {
      action(index++, element);
    }
  }
}

/// Convenience helpers for non-null iterables.
extension MyIterableRandom<T> on Iterable<T> {
  /// Returns a random element. Throws a [StateError] when empty.
  ///
  /// Pass [random] (for example `Random(42)`) for repeatable results.
  ///
  /// ```dart
  /// [1, 2, 3].random(); // 1, 2 or 3
  /// ```
  T random([math.Random? random]) {
    if (isEmpty) throw StateError('No element');
    return elementAt((random ?? math.Random()).nextInt(length));
  }

  /// Returns a new, randomly shuffled list.
  ///
  /// If [random] is given, it is being used for random number generation.
  List<T> shuffled([math.Random? random]) => toList()..shuffle(random);
}
