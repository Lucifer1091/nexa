import '../string/converters.dart';

/// Price and percentage formatting for numeric strings.
extension MyStringCurrency on String? {
  /// Formats this numeric string as a price with [dp] decimals.
  ///
  /// Text that is not a number counts as `0`. See [MyNumCurrency.toPrice].
  ///
  /// ```dart
  /// '12.5'.toPrice(withSymbol: true); // $12.50
  /// 'x'.toPrice(); // 0.00
  /// ```
  String toPrice({bool withSymbol = false, String unit = r'$', int dp = 2}) =>
      toNumOrNull().toPrice(withSymbol: withSymbol, unit: unit, dp: dp);

  /// Formats this numeric string as a percentage with [dp] decimals.
  ///
  /// Text that is not a number counts as `0`.
  ///
  /// ```dart
  /// '12'.toPercentage(); // 12%
  /// ```
  String toPercentage({bool withSymbol = true, int dp = 0}) =>
      toNumOrNull().toPercentage(withSymbol: withSymbol, dp: dp);
}

/// Price and percentage formatting for numbers.
extension MyNumCurrency on num? {
  /// Formats this value as a price with [dp] decimals.
  ///
  /// When [withSymbol] is `true`, [unit] is put directly in front of the
  /// amount; include a space in it if you want one, as in `'Rs '`.
  /// `null`, `NaN` and infinity count as `0`. For grouping separators or a
  /// locale's currency format, use `NumberFormat.currency` from `intl`.
  ///
  /// ```dart
  /// 12.5.toPrice(withSymbol: true); // $12.50
  /// 3.toPrice(withSymbol: true, unit: '€', dp: 0); // €3
  /// ```
  String toPrice({bool withSymbol = false, String unit = r'$', int dp = 2}) =>
      '${withSymbol ? unit : ''}${_finiteOrZero.toStringAsFixed(dp)}';

  /// Formats this value as a percentage with [dp] decimals, followed by `%`
  /// when [withSymbol] is `true`.
  ///
  /// `null`, `NaN` and infinity count as `0`.
  ///
  /// ```dart
  /// 12.toPercentage(); // 12%
  /// 12.345.toPercentage(dp: 1, withSymbol: false); // 12.3
  /// ```
  String toPercentage({bool withSymbol = true, int dp = 0}) =>
      '${_finiteOrZero.toStringAsFixed(dp)}${withSymbol ? '%' : ''}';

  num get _finiteOrZero => this != null && this!.isFinite ? this! : 0;
}
