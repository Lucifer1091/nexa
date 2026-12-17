import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../../common/my_decoration.dart';
import '../../common/portal.dart';
import '../input/my_input.dart';
import '../select/select.dart';
import 'countries/country_data.dart';
import 'countries/models/models.dart';

/// A phone number made of a [country] and a [nationalNumber].
///
/// See [value] for the number in international format.
class MyPhoneNumber {
  /// Creates a phone number for [country] with the digits [nationalNumber].
  const MyPhoneNumber({required this.country, required this.nationalNumber});

  /// The country whose dial code prefixes the number, or null if none is
  /// selected.
  final MyCountry? country;

  /// The digits of the number without the country's dial code.
  final String nationalNumber;

  /// The number with the dial code of [country] in front, for example
  /// `+14155550123`.
  ///
  /// If [country] is null, this is just [nationalNumber].
  String get internationalNumber {
    final country = this.country;
    if (country == null) return nationalNumber;
    return '${country.dialCode}$nationalNumber';
  }

  /// The international number, or null if [country] is null or [nationalNumber]
  /// is empty.
  String? get value {
    if (country == null || nationalNumber.isEmpty) return null;
    return internationalNumber;
  }

  /// Returns a copy with the given values replaced.
  MyPhoneNumber copyWith({MyCountry? country, String? nationalNumber}) {
    return MyPhoneNumber(
      country: country ?? this.country,
      nationalNumber: nationalNumber ?? this.nationalNumber,
    );
  }

  @override
  String toString() => value ?? '';

  @override
  bool operator ==(Object other) {
    return other is MyPhoneNumber &&
        other.country == country &&
        other.nationalNumber == nationalNumber;
  }

  @override
  int get hashCode => Object.hash(country, nationalNumber);
}

/// A phone number field with a country selector.
///
/// The user picks a country by flag from a searchable list and types the
/// national number. Only digits are kept, and pasting an international number
/// that starts with `+` selects the matching country by its dial code and
/// strips it from the text. [onChanged] receives a [MyPhoneNumber] when the
/// text changes.
///
/// Screen readers announce the country selector as a button named after the
/// selected country ("Country: United Kingdom"), expanded while the list is
/// open; the flag is not read. The dial code is read before the number field.
///
/// ```dart
/// MyPhoneInput(
///   initialCountry: MyCountry.fromCountryCode('GB'),
///   onChanged: (number) => debugPrint(number?.value),
/// )
/// ```
class MyPhoneInput extends StatefulWidget {
  /// Creates a [MyPhoneInput].
  const MyPhoneInput({
    super.key,
    this.initialCountry,
    this.initialValue,
    this.controller,
    this.countries,
    this.enabled = true,
    this.readOnly = false,
    this.placeholder,
    this.searchPlaceholder,
    this.onChanged,
    this.focusNode,
    this.textInputAction,
    this.autofillHints,
    this.inputFormatters,
    this.decoration,
    this.keyboardToolbarBuilder,
  });

  /// The country selected at the start.
  ///
  /// Used if [initialValue] has no country. If neither is set, or the country
  /// is not in [countries], the United States is selected.
  final MyCountry? initialCountry;

  /// The initial country and national number.
  ///
  /// Ignored for the text when a [controller] is given.
  final MyPhoneNumber? initialValue;

  /// Controls the national number text.
  ///
  /// If null, the input creates its own controller.
  final TextEditingController? controller;

  /// The countries that can be selected.
  ///
  /// Defaults to [MyCountryData.all]. Countries without a dial code are skipped.
  final List<MyCountry>? countries;

  /// Whether the input and the country selector can be used. Defaults to true.
  final bool enabled;

  /// Whether the number is read-only. Defaults to false.
  ///
  /// The country selector is disabled as well.
  final bool readOnly;

  /// The hint shown in the number field when it is empty.
  final String? placeholder;

  /// The hint shown in the search field of the country list.
  final String? searchPlaceholder;

  /// Called with the current number when the digits or the country change.
  final ValueChanged<MyPhoneNumber?>? onChanged;

  /// The focus node of the number field, or null to let the field create one.
  final FocusNode? focusNode;

  /// The action button of the keyboard.
  final TextInputAction? textInputAction;

  /// Hints for the autofill service.
  final Iterable<String>? autofillHints;

  /// Formatters applied to the typed text, in addition to the digit-only
  /// filtering.
  final List<TextInputFormatter>? inputFormatters;

  /// The decoration of the input, or null for the default.
  final MyDecoration? decoration;

  /// Builds the keyboard toolbar, see [MyInput.keyboardToolbarBuilder].
  final WidgetBuilder? keyboardToolbarBuilder;

  @override
  State<MyPhoneInput> createState() => _MyPhoneInputState();
}

class _MyPhoneInputState extends State<MyPhoneInput> {
  late List<MyCountry> _effectiveCountries;
  late MySelectController<MyCountry> _countryController;
  late TextEditingController _controller;
  TextEditingController? _internalController;
  MyCountry? _selectedCountry;
  bool _updatingController = false;
  String _lastText = '';

  @override
  void initState() {
    super.initState();
    _effectiveCountries = _resolveCountries(widget.countries);
    _selectedCountry = _resolveInitialCountry();
    _controller = widget.controller ?? _createInternalController();
    _countryController = MySelectController<MyCountry>(
      initialValue: {?_selectedCountry},
    );
    _controller.addListener(_handleControllerChanged);
    _normalizeControllerText(emitChanged: false);
  }

  @override
  void didUpdateWidget(covariant MyPhoneInput oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.countries != widget.countries) {
      _effectiveCountries = _resolveCountries(widget.countries);
      final nextCountry =
          _countryFromEffective(_selectedCountry) ?? _resolveInitialCountry();
      _setSelectedCountry(nextCountry, emitChanged: false);
    }

    if (oldWidget.controller != widget.controller) {
      _controller.removeListener(_handleControllerChanged);
      if (oldWidget.controller == null && widget.controller != null) {
        _internalController?.dispose();
        _internalController = null;
      }
      if (oldWidget.controller != null && widget.controller == null) {
        _internalController = TextEditingController(text: _controller.text);
      }
      _controller = widget.controller ?? _internalController!;
      _controller.addListener(_handleControllerChanged);
      _normalizeControllerText(emitChanged: false);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_handleControllerChanged);
    _countryController.dispose();
    _internalController?.dispose();
    super.dispose();
  }

  TextEditingController _createInternalController() {
    return _internalController = TextEditingController(
      text: widget.initialValue?.nationalNumber ?? '',
    );
  }

  List<MyCountry> _resolveCountries(List<MyCountry>? countries) {
    final source = countries ?? MyCountryData.all;
    return source
        .where((country) => country.dialCode.trim().isNotEmpty)
        .toList(growable: false);
  }

  MyCountry? _resolveInitialCountry() {
    final preferred =
        widget.initialValue?.country ??
        widget.initialCountry ??
        MyCountry.fromCountryCode('US');
    return _countryFromEffective(preferred) ??
        _countryByCode('US') ??
        (_effectiveCountries.isEmpty ? null : _effectiveCountries.first);
  }

  MyCountry? _countryFromEffective(MyCountry? country) {
    if (country == null) return null;
    for (final candidate in _effectiveCountries) {
      if (identical(candidate, country) ||
          candidate.iso2.toUpperCase() == country.iso2.toUpperCase() ||
          candidate.iso3.toUpperCase() == country.iso3.toUpperCase()) {
        return candidate;
      }
    }
    return null;
  }

  MyCountry? _countryByCode(String code) {
    final query = code.toUpperCase();
    for (final country in _effectiveCountries) {
      if (country.iso2.toUpperCase() == query ||
          country.iso3.toUpperCase() == query) {
        return country;
      }
    }
    return null;
  }

  /// The country that is picked for a dial code shared by several countries
  /// when no area code tells them apart.
  static const Map<String, String> _primaryCountryByDialCode = {
    '+1': 'US',
    '+7': 'RU',
  };

  MyCountry? _countryByDialCode(String text) {
    final normalized = text.startsWith('+') ? text : '+$text';
    MyCountry? best;
    var bestLength = 0;
    var bestIsPrimary = false;

    for (final country in _effectiveCountries) {
      final dialCode = country.dialCode;
      if (!normalized.startsWith(dialCode)) continue;

      var length = dialCode.length;
      for (final areaCode in country.areaCodes) {
        final prefix = '$dialCode$areaCode';
        if (prefix.length > length && normalized.startsWith(prefix)) {
          length = prefix.length;
        }
      }

      final isPrimary =
          _primaryCountryByDialCode[dialCode] == country.iso2.toUpperCase();
      // Longest matching prefix wins; on a tie the primary country of the
      // dial code wins, then the first country in the list.
      if (length > bestLength ||
          (length == bestLength && isPrimary && !bestIsPrimary)) {
        best = country;
        bestLength = length;
        bestIsPrimary = isPrimary;
      }
    }
    return best;
  }

  bool _matchesCountry(MyCountry country, String? searchQuery) {
    final query = searchQuery?.trim().toLowerCase();
    if (query == null || query.isEmpty) return true;
    return country.name.toLowerCase().contains(query) ||
        country.iso2.toLowerCase().contains(query) ||
        country.iso3.toLowerCase().contains(query) ||
        country.dialCode.toLowerCase().contains(query) ||
        country.areaCodes.any(
          (areaCode) => '${country.dialCode}$areaCode'.contains(query),
        );
  }

  void _handleControllerChanged() {
    if (_updatingController) return;
    _normalizeControllerText(emitChanged: true);
  }

  void _normalizeControllerText({required bool emitChanged}) {
    final current = _controller.value;
    final rawText = current.text;
    final pastedInternationalNumber = rawText.startsWith('+');
    MyCountry? detectedCountry;
    var nationalNumber = rawText;

    if (pastedInternationalNumber) {
      detectedCountry = _countryByDialCode(rawText);
      if (detectedCountry != null) {
        nationalNumber = rawText.substring(detectedCountry.dialCode.length);
      }
    }

    nationalNumber = nationalNumber.replaceAll(RegExp(r'\D'), '');

    if (nationalNumber != rawText) {
      _updatingController = true;
      _controller.value = TextEditingValue(
        text: nationalNumber,
        selection: detectedCountry != null
            ? TextSelection.collapsed(offset: nationalNumber.length)
            : _PhoneInputTextFormatter.keptSelection(
                current,
                (_, character) => _PhoneInputTextFormatter._isDigit(character),
              ),
      );
      _updatingController = false;
    }

    if (detectedCountry != null && detectedCountry != _selectedCountry) {
      _setSelectedCountry(detectedCountry, emitChanged: false);
    }

    // Selection-only changes of the controller must not report a change.
    final textChanged = _controller.text != _lastText;
    _lastText = _controller.text;
    if (emitChanged && textChanged) {
      widget.onChanged?.call(value);
    }
  }

  void _setSelectedCountry(MyCountry? country, {required bool emitChanged}) {
    if (country == _selectedCountry) return;
    setState(() {
      _selectedCountry = country;
      _countryController.value = {?country};
    });
    if (emitChanged) {
      widget.onChanged?.call(value);
    }
  }

  MyPhoneNumber? get value {
    return MyPhoneNumber(
      country: _selectedCountry,
      nationalNumber: _controller.text,
    );
  }

  Widget _buildSelectedCountry(BuildContext context, MyCountry country) {
    // The selector is labelled with the country name; the flag would be read
    // as "flag of ..." on top of it.
    return ExcludeSemantics(child: _buildFlag(country));
  }

  Widget _buildFlag(MyCountry country) {
    return SizedBox(
      width: 24,
      child: Text(
        country.flagEmoji,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 18, height: 1),
      ),
    );
  }

  Widget _buildCountryOption(BuildContext context, MyCountry country) {
    return MyOption<MyCountry>(
      value: country,
      key: ValueKey(country.iso2),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Text(
              country.flagEmoji,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, height: 1),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(country.name, overflow: TextOverflow.ellipsis)),
          const SizedBox(width: 16),
          Text(
            country.dialCode,
            style: context.textTheme.bodyMedium.copyWith(
              color: context.colorScheme.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCountrySelector(BuildContext context) {
    // The popup opens below the flag and extends towards the reading end, so
    // its start edge lines up with the field's start edge (12px before the
    // flag). MyAnchorAuto takes physical alignments, so pick them by
    // direction.
    final isRtl = Directionality.maybeOf(context) == TextDirection.rtl;
    return SizedBox(
      key: const Key('my-phone-input-country-selector'),
      width: 28,
      height: 28,
      child: MySelect<MyCountry>.withSearch(
        controller: _countryController,
        enabled: widget.enabled && !widget.readOnly,
        initialValue: _selectedCountry,
        semanticLabel: _selectedCountry == null
            ? null
            : '${MyTranslations.of(context).country}: '
                  '${_selectedCountry!.name}',
        minWidth: 0,
        maxWidth: 250,
        maxHeight: 300,
        popupWidth: MySelectPopupWidth.minTrigger,
        decoration: MyDecoration.none,
        padding: const EdgeInsetsDirectional.only(end: 4),
        optionsPadding: const EdgeInsets.all(4),
        anchor: MyAnchorAuto(
          followerAnchor: isRtl ? Alignment.topRight : Alignment.topLeft,
          targetAnchor: isRtl ? Alignment.bottomRight : Alignment.bottomLeft,
          offset: Offset(isRtl ? 12 : -12, 8),
        ),
        showScrollToBottomChevron: false,
        showScrollToTopChevron: false,
        searchPlaceholder: widget.searchPlaceholder,
        trailing: const SizedBox.shrink(),
        selectedOptionBuilder: _buildSelectedCountry,
        placeholder: Text(MyTranslations.of(context).country),
        itemsBuilder: (context, searchQuery) {
          final countries = _effectiveCountries
              .where((country) => _matchesCountry(country, searchQuery))
              .toList(growable: false);
          // Lazily built: each search keystroke only builds the visible
          // options, not one per country.
          return MySelectItemBuilder(
            itemCount: countries.length,
            shrinkWrap: true,
            indexOfValue: (value) =>
                value is MyCountry ? countries.indexOf(value) : null,
            builder: (context, index) =>
                _buildCountryOption(context, countries[index]),
          );
        },
        onChanged: (country) {
          _setSelectedCountry(country, emitChanged: true);
        },
      ),
    );
  }

  Widget _buildPhonePrefix(BuildContext context) {
    final country = _selectedCountry;
    return SizedBox(
      height: 28,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildCountrySelector(context),
          const SizedBox(width: 8),
          Container(width: 1, height: 28, color: context.colorScheme.input),
          const SizedBox(width: 12),
          if (country != null) Text(country.dialCode),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MyInput(
      controller: _controller,
      focusNode: widget.focusNode,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      placeholder: widget.placeholder,
      keyboardType: TextInputType.phone,
      textInputAction: widget.textInputAction,
      autofillHints:
          widget.autofillHints ?? const [AutofillHints.telephoneNumber],
      inputFormatters: [
        const _PhoneInputTextFormatter(),
        ...?widget.inputFormatters,
      ],
      decoration: widget.decoration,
      keyboardToolbarBuilder: widget.keyboardToolbarBuilder,
      leading: _buildPhonePrefix(context),
    );
  }
}

class _PhoneInputTextFormatter extends TextInputFormatter {
  const _PhoneInputTextFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final buffer = StringBuffer();
    for (var i = 0; i < newValue.text.length; i++) {
      final character = newValue.text[i];
      if (_keeps(i, character)) buffer.write(character);
    }

    final text = buffer.toString();
    if (text == newValue.text) return newValue;
    return TextEditingValue(
      text: text,
      selection: keptSelection(newValue, _keeps),
    );
  }

  static bool _keeps(int index, String character) {
    return (index == 0 && character == '+') || _isDigit(character);
  }

  /// Maps the selection of [value] onto its text with the dropped characters
  /// removed, so the cursor stays where it was relative to the kept ones.
  static TextSelection keptSelection(
    TextEditingValue value,
    bool Function(int index, String character) keeps,
  ) {
    final selection = value.selection;
    int map(int offset) {
      final end = offset.clamp(0, value.text.length);
      var kept = 0;
      for (var i = 0; i < end; i++) {
        if (keeps(i, value.text[i])) kept++;
      }
      return kept;
    }

    if (!selection.isValid) {
      return TextSelection.collapsed(offset: map(value.text.length));
    }
    return TextSelection(
      baseOffset: map(selection.baseOffset),
      extentOffset: map(selection.extentOffset),
    );
  }

  static bool _isDigit(String value) {
    final codeUnit = value.codeUnitAt(0);
    return codeUnit >= 48 && codeUnit <= 57;
  }
}
