import 'dart:convert';

import '../utilities/logger.dart';
import './string/converters.dart';
import 'date/converters.dart';

/// Decodes [source] as JSON, or returns `null` when it isn't valid JSON.
///
/// Only a [FormatException] is caught, so an error thrown by [reviver] still
/// reaches the caller.
///
/// ```dart
/// final data = tryJsonDecode('{"name": "John"}'); // {name: John}
/// tryJsonDecode('not json'); // null
/// ```
dynamic tryJsonDecode(
  String source, {
  Object? Function(Object? key, Object? value)? reviver,
}) {
  try {
    return jsonDecode(source, reviver: reviver);
  } on FormatException {
    return null;
  }
}

/// Lookups, entry helpers and debugging for maps.
extension MyMapHelpers<K, V> on Map<K, V> {
  /// `true` when this map has [key] and its value equals [value].
  ///
  /// ```dart
  /// {'a': 1}.containsEntry('a', 1); // true
  /// {'a': 1}.containsEntry('a', 2); // false
  /// ```
  bool containsEntry(Object? key, Object? value) =>
      containsKey(key) && this[key] == value;

  /// Removes [key] only when its value equals [value], and returns whether
  /// it was removed.
  ///
  /// ```dart
  /// final map = {'a': 1};
  /// map.removeEntry('a', 2); // false, map unchanged
  /// map.removeEntry('a', 1); // true, map is now {}
  /// ```
  bool removeEntry(K key, V value) {
    if (!containsEntry(key, value)) return false;
    remove(key);
    return true;
  }

  /// The value for [key], or the result of [orElse] when [key] is missing.
  ///
  /// A key that is present with a `null` value returns `null`; [orElse] is
  /// only called for missing keys.
  ///
  /// ```dart
  /// {'a': 1}.getOrElse('b', () => 0); // 0
  /// ```
  V getOrElse(K key, V Function() orElse) =>
      containsKey(key) ? this[key] as V : orElse();

  /// Removes and returns the first entry, or `null` when this map is empty.
  ///
  /// Throws an [UnsupportedError] on an unmodifiable map.
  MapEntry<K, V>? shift() {
    if (isEmpty) return null;
    final entry = entries.first;
    remove(entry.key);
    return entry;
  }

  /// A new map with keys and values swapped.
  ///
  /// When several keys share a value, the last one wins.
  ///
  /// ```dart
  /// {'a': 1, 'b': 2}.invert(); // {1: a, 2: b}
  /// {'a': 1, 'b': 1}.invert(); // {1: b}
  /// ```
  Map<V, K> invert() => {
    for (final MapEntry(:key, :value) in entries) value: key,
  };

  /// A new map that keeps only the first key for each value.
  ///
  /// ```dart
  /// {'a': 1, 'b': 1, 'c': 2}.uniqueValues(); // {a: 1, c: 2}
  /// ```
  Map<K, V> uniqueValues() {
    final seen = <V>{};
    return {
      for (final MapEntry(:key, :value) in entries)
        if (seen.add(value)) key: value,
    };
  }

  /// The number of entries for which [test] returns `true`.
  ///
  /// ```dart
  /// {'a': 1, 'b': 2, 'c': 3}.count((k, v) => v.isOdd); // 2
  /// ```
  int count(bool Function(K key, V value) test) {
    var total = 0;
    for (final MapEntry(:key, :value) in entries) {
      if (test(key, value)) total++;
    }
    return total;
  }

  /// Encodes this map as JSON.
  ///
  /// Values that JSON can't hold, such as [DateTime], throw a
  /// [JsonUnsupportedObjectError] unless [toEncodable] converts them.
  ///
  /// ```dart
  /// {'a': 1}.toJson(); // {"a":1}
  /// {'at': DateTime(2024)}.toJson(
  ///   toEncodable: (o) => o is DateTime ? o.toIso8601String() : o,
  /// );
  /// ```
  String toJson({Object? Function(Object? nonEncodable)? toEncodable}) =>
      jsonEncode(this, toEncodable: toEncodable);

  /// Logs every entry on its own line through the package logger.
  void printDebug({
    String label = 'Map',
    String separator = ': ',
    String indent = '  ',
  }) {
    final sb = StringBuffer()..writeln('$label:');
    for (final MapEntry(:key, :value) in entries) {
      sb.writeln('$indent$key$separator$value');
    }
    logger.debug(sb.toString());
  }
}

/// Filters that return a new map and never change this one.
extension MyMapFilters<K, V> on Map<K, V> {
  /// A new map with the entries for which [test] returns `true`.
  ///
  /// ```dart
  /// {'a': 1, 'b': 2}.where((k, v) => v > 1); // {b: 2}
  /// ```
  Map<K, V> where(bool Function(K key, V value) test) => {
    for (final MapEntry(:key, :value) in entries)
      if (test(key, value)) key: value,
  };

  /// A new map without the entries for which [test] returns `true`.
  ///
  /// ```dart
  /// {'a': 1, 'b': 2}.whereNot((k, v) => v > 1); // {a: 1}
  /// ```
  Map<K, V> whereNot(bool Function(K key, V value) test) =>
      where((key, value) => !test(key, value));

  /// A new map with only the entries whose key is in [keys].
  ///
  /// ```dart
  /// {'a': 1, 'b': 2}.only(['a']); // {a: 1}
  /// ```
  Map<K, V> only(Iterable<K> keys) {
    final keySet = keys.toSet();
    return where((key, _) => keySet.contains(key));
  }

  /// A new map without the entries whose key is in [keys].
  ///
  /// ```dart
  /// {'a': 1, 'b': 2}.except(['a']); // {b: 2}
  /// ```
  Map<K, V> except(Iterable<K> keys) {
    final keySet = keys.toSet();
    return where((key, _) => !keySet.contains(key));
  }

  /// A new map without `null` values.
  ///
  /// ```dart
  /// {'a': 1, 'b': null}.whereNotNull(); // {a: 1}
  /// ```
  Map<K, V> whereNotNull() => {
    for (final MapEntry(:key, :value) in entries) key: ?value,
  };

  /// A new map without `null` values, blank strings, and empty iterables
  /// or maps.
  ///
  /// ```dart
  /// {'a': 1, 'b': '  ', 'c': [], 'd': {}, 'e': null}.whereNotEmpty();
  /// // {a: 1}
  /// ```
  Map<K, V> whereNotEmpty() => where(
    (_, value) => switch (value) {
      null => false,
      final String s => s.trim().isNotEmpty,
      final Iterable<Object?> i => i.isNotEmpty,
      final Map<Object?, Object?> m => m.isNotEmpty,
      _ => true,
    },
  );
}

/// Transforms that return a new map with changed keys or values.
///
/// When two keys map to the same new key, the later entry wins.
extension MyMapTransforms<K, V> on Map<K, V> {
  /// A new map with each key replaced by [convert]'s result.
  ///
  /// ```dart
  /// {'a': 1}.mapKeys((k) => 'x_$k'); // {x_a: 1}
  /// ```
  Map<K2, V> mapKeys<K2>(K2 Function(K key) convert) => {
    for (final MapEntry(:key, :value) in entries) convert(key): value,
  };

  /// A new map with each value replaced by [convert]'s result.
  ///
  /// ```dart
  /// {'a': 'hi'}.mapValues((v) => v.toUpperCase()); // {a: HI}
  /// ```
  Map<K, V2> mapValues<V2>(V2 Function(V value) convert) => {
    for (final MapEntry(:key, :value) in entries) key: convert(value),
  };

  /// A new map with every key in camelCase.
  ///
  /// ```dart
  /// {'first_name': 'Jo'}.camelCaseKeys(); // {firstName: Jo}
  /// ```
  Map<String, V> camelCaseKeys() => mapKeys((key) => key.toString().camelCase!);

  /// A new map with every key in snake_case.
  ///
  /// ```dart
  /// {'firstName': 'Jo'}.snakeCaseKeys(); // {first_name: Jo}
  /// ```
  Map<String, V> snakeCaseKeys() => mapKeys((key) => key.toString().snakeCase!);
}

/// `true` when [T] is [S] or `S?`.
bool _isType<T, S>() => <T>[] is List<S?> && <S>[] is List<T>;

int? _asInt(Object? value) {
  final n = value is String ? value.toNumOrNull() : value;
  if (n is int) return n;
  if (n is double && n.isFinite && n == n.truncateToDouble()) return n.toInt();
  return null;
}

double? _asDouble(Object? value) {
  final n = value is String ? value.toNumOrNull() : value;
  return n is num && n.isFinite ? n.toDouble() : null;
}

num? _asNum(Object? value) {
  final n = value is String ? value.toNumOrNull() : value;
  return n is num && n.isFinite ? n : null;
}

bool? _asBool(Object? value) => switch (value) {
  final bool b => b,
  final String s => s.toBoolOrNull(),
  0 => false,
  1 => true,
  _ => null,
};

String? _asString(Object? value) => switch (value) {
  final String s => s,
  num() || bool() => value.toString(),
  _ => null,
};

DateTime? _asDateTime(Object? value) => switch (value) {
  final DateTime d => d,
  final String s => s.toDateTime(),
  _ => null,
};

/// Converts [value] to [T] the same way for single values and list items.
T? _convert<T>(Object? value) {
  if (value is T && value != null) return value;
  final Object? result = _isType<T, int>()
      ? _asInt(value)
      : _isType<T, double>()
      ? _asDouble(value)
      : _isType<T, num>()
      ? _asNum(value)
      : _isType<T, bool>()
      ? _asBool(value)
      : _isType<T, String>()
      ? _asString(value)
      : _isType<T, DateTime>()
      ? _asDateTime(value)
      : null;
  return result as T?;
}

List<T>? _asList<T>(Object? value) {
  if (value is String) value = tryJsonDecode(value);
  if (value is List<T>) return value;
  if (value is! List) return null;
  final result = <T>[];
  for (final item in value) {
    final converted = _convert<T>(item);
    if (converted == null) return null;
    result.add(converted);
  }
  return result;
}

Map<String, dynamic>? _asMap(Object? value) {
  if (value is String) value = tryJsonDecode(value);
  if (value is Map<String, dynamic>) return value;
  if (value is! Map || value.keys.any((key) => key is! String)) return null;
  return Map<String, dynamic>.from(value);
}

/// Typed reads from decoded JSON.
///
/// Each `getXOrNull` returns `null` when the key is missing or its value
/// can't be converted; each `getX` returns [value] instead. Conversions:
///
/// * numbers: from numbers or numeric text; an `int` must be a whole
///   number (`3.0` and `'3.0'` give `3`, `1.5` gives `null`);
/// * `bool`: from `true`/`false`, `'true'`/`'yes'`/`'1'` and their opposites,
///   or `1`/`0`;
/// * `String`: from text, numbers or booleans;
/// * [DateTime]: from a [DateTime] or text that `toDateTime()` can parse;
/// * lists and maps: from lists and maps, or from JSON text.
extension MyJsonGetters<K, V> on Map<K, V> {
  /// The value at [key] converted to [T], or [value] when that fails.
  ///
  /// Supports `int`, `double`, `num`, `bool`, `String` and [DateTime], and
  /// their nullable forms. Any other [T] only matches values that already
  /// are a [T].
  T parse<T>(String key, {required T value}) => parseOrNull<T>(key) ?? value;

  /// The value at [key] converted to [T], or `null` when the key is missing
  /// or the value can't be converted.
  ///
  /// ```dart
  /// {'n': '42'}.parseOrNull<int>('n'); // 42
  /// {'n': 3.0}.parseOrNull<int?>('n'); // 3
  /// ```
  T? parseOrNull<T>(String key) => _convert<T>(this[key]);

  /// The text at [key], or [value].
  String getString(String key, {required String value}) =>
      getStringOrNull(key) ?? value;

  /// The text at [key]; numbers and booleans are converted with `toString`.
  String? getStringOrNull(String key) => _asString(this[key]);

  /// The number at [key], or [value].
  num getNum(String key, {required num value}) => getNumOrNull(key) ?? value;

  /// The finite number at [key], also parsed from text.
  num? getNumOrNull(String key) => _asNum(this[key]);

  /// The whole number at [key], or [value].
  int getInt(String key, {required int value}) => getIntOrNull(key) ?? value;

  /// The whole number at [key], also parsed from text such as `'42'` or
  /// `'42.0'`. Fractions such as `1.5` give `null`.
  int? getIntOrNull(String key) => _asInt(this[key]);

  /// The number at [key] as a [double], or [value].
  double getDouble(String key, {required double value}) =>
      getDoubleOrNull(key) ?? value;

  /// The finite number at [key] as a [double], also parsed from text.
  double? getDoubleOrNull(String key) => _asDouble(this[key]);

  /// The boolean at [key], or [value].
  bool getBool(String key, {required bool value}) =>
      getBoolOrNull(key) ?? value;

  /// The boolean at [key], also from text (`'true'`, `'yes'`, `'1'`, …) or
  /// the numbers `1` and `0`.
  bool? getBoolOrNull(String key) => _asBool(this[key]);

  /// The date at [key], or [value].
  DateTime getDateTime(String key, {required DateTime value}) =>
      getDateTimeOrNull(key) ?? value;

  /// The [DateTime] at [key], also parsed from text.
  DateTime? getDateTimeOrNull(String key) => _asDateTime(this[key]);

  /// The list at [key], or [value].
  List<T> getList<T>(String key, {required List<T> value}) =>
      getListOrNull<T>(key) ?? value;

  /// The list at [key], also decoded from JSON text, with each item
  /// converted to [T] like [parseOrNull]. Returns `null` when any item
  /// can't be converted.
  ///
  /// ```dart
  /// {'ids': [1, 2.0]}.getListOrNull<int>('ids'); // [1, 2]
  /// {'ids': [1.5]}.getListOrNull<int>('ids'); // null
  /// ```
  List<T>? getListOrNull<T>(String key) => _asList<T>(this[key]);

  /// The map at [key], or [value].
  Map<String, dynamic> getMap(
    String key, {
    required Map<String, dynamic> value,
  }) => getMapOrNull(key) ?? value;

  /// The map at [key], also decoded from JSON text. Returns `null` when any
  /// key isn't a [String].
  Map<String, dynamic>? getMapOrNull(String key) => _asMap(this[key]);
}
