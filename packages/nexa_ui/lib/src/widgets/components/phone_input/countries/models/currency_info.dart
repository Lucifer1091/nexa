/// A currency used by a [MyCountry].
class MyCurrencyInfo {
  /// Creates a currency.
  const MyCurrencyInfo({
    required this.code,
    required this.name,
    required this.symbol,
  });

  /// The ISO 4217 code, such as `EUR`.
  final String code;

  /// The English name of the currency.
  final String name;

  /// The currency symbol, such as `€`.
  final String symbol;
}
