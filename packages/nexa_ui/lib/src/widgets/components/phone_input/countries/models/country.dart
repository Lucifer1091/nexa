import '../country_data.dart';
import 'currency_info.dart';

/// A country with its codes, dial code and other reference data.
class MyCountry {
  /// Creates a country.
  const MyCountry({
    required this.name,
    required this.iso2,
    required this.iso3,
    required this.region,
    required this.flagEmoji,
    required this.dialCode,
    this.areaCodes = const <String>[],
    required this.currencies,
    required this.languages,
    required this.timezones,
  });

  /// The English name of the country.
  final String name;

  /// The ISO 3166-1 alpha-2 code, such as `US`.
  final String iso2;

  /// The ISO 3166-1 alpha-3 code, such as `USA`.
  final String iso3;

  /// The world region the country belongs to, such as `Asia`.
  final String region;

  /// The flag as an emoji.
  final String flagEmoji;

  /// The international dial code including the leading `+`.
  final String dialCode;

  /// The leading digits of the national number that identify this country
  /// when it shares [dialCode] with other countries, such as `809`, `829` and
  /// `849` for the Dominican Republic under `+1`.
  ///
  /// These digits belong to the national number, not to [dialCode]. They are
  /// used to detect the country of a pasted international number. Empty for
  /// most countries.
  final List<String> areaCodes;

  /// The currencies used in the country.
  final List<MyCurrencyInfo> currencies;

  /// The names of the languages spoken in the country.
  final List<String> languages;

  /// The IANA time zone identifiers of the country.
  final List<String> timezones;

  /// Returns the country whose ISO alpha-2 or alpha-3 code equals [code].
  ///
  /// The comparison ignores case and surrounding whitespace. Returns null if
  /// [code] is null, empty or unknown.
  static MyCountry? fromCountryCode(String? code) {
    if (code == null) return null;

    final query = code.trim().toUpperCase();
    if (query.isEmpty) return null;

    for (final country in MyCountryData.all) {
      if (country.iso2.toUpperCase() == query ||
          country.iso3.toUpperCase() == query) {
        return country;
      }
    }

    return null;
  }
}
