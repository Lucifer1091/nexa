import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

const _schemeNames = [
  'amber',
  'blue',
  'brown',
  'cyan',
  'emerald',
  'fuchsia',
  'gold',
  'green',
  'indigo',
  'lime',
  'mauve',
  'mist',
  'neutral',
  'olive',
  'orange',
  'pink',
  'purple',
  'red',
  'rose',
  'sky',
  'stone',
  'taupe',
  'teal',
  'violet',
  'yellow',
  'zinc',
];

/// Every [MyTranslations] string, by field name.
final Map<String, String Function(MyTranslations t)> _strings = {
  'loading': (t) => t.loading,
  'retry': (t) => t.retry,
  'error': (t) => t.error,
  'filePickFailed': (t) => t.filePickFailed,
  'invalidFileFormat': (t) => t.invalidFileFormat,
  'linkLaunchFailed': (t) => t.linkLaunchFailed,
  'dismiss': (t) => t.dismiss,
  'uploadImage': (t) => t.uploadImage,
  'uploadImagePrompt': (t) => t.uploadImagePrompt,
  'captureFromCamera': (t) => t.captureFromCamera,
  'uploadFromGallery': (t) => t.uploadFromGallery,
  'uploadFile': (t) => t.uploadFile,
  'uploadFilePrompt': (t) => t.uploadFilePrompt,
  'chooseFile': (t) => t.chooseFile,
  'cancel': (t) => t.cancel,
  'biometricReason': (t) => t.biometricReason,
  'confirm': (t) => t.confirm,
  'ok': (t) => t.ok,
  'next': (t) => t.next,
  'previous': (t) => t.previous,
  'back': (t) => t.back,
  'save': (t) => t.save,
  'apply': (t) => t.apply,
  'clear': (t) => t.clear,
  'top': (t) => t.top,
  'tryAgain': (t) => t.tryAgain,
  'firstPage': (t) => t.firstPage,
  'lastPage': (t) => t.lastPage,
  'pageIndicatorLabel': (t) => t.pageIndicatorLabel,
  'switchOn': (t) => t.switchOn,
  'switchOff': (t) => t.switchOff,
  'noData': (t) => t.noData,
  'noOptions': (t) => t.noOptions,
  'errorWithMessage': (t) => t.errorWithMessage,
  'gallery': (t) => t.gallery,
  'country': (t) => t.country,
  'pressBackAgainToExit': (t) => t.pressBackAgainToExit,
  'readMore': (t) => t.readMore,
  'readLess': (t) => t.readLess,
  'pullToRefresh': (t) => t.pullToRefresh,
  'releaseToRefresh': (t) => t.releaseToRefresh,
  'refreshing': (t) => t.refreshing,
  'refreshComplete': (t) => t.refreshComplete,
  'uploadRetry': (t) => t.uploadRetry,
  'uploadError': (t) => t.uploadError,
  'errorTitle': (t) => t.errorTitle,
  'errorSubtitle': (t) => t.errorSubtitle,
  'emptyTitle': (t) => t.emptyTitle,
  'emptySubtitle': (t) => t.emptySubtitle,
  'noInternetTitle': (t) => t.noInternetTitle,
  'noInternetSubtitle': (t) => t.noInternetSubtitle,
  'restrictedTitle': (t) => t.restrictedTitle,
  'restrictedSubtitle': (t) => t.restrictedSubtitle,
  'pageNotFoundTitle': (t) => t.pageNotFoundTitle,
  'pageNotFoundSubtitle': (t) => t.pageNotFoundSubtitle,
  'selectDate': (t) => t.selectDate,
  'selectMonth': (t) => t.selectMonth,
  'selectYear': (t) => t.selectYear,
  'selectTime': (t) => t.selectTime,
  'selectTimeRange': (t) => t.selectTimeRange,
  'selectDateRange': (t) => t.selectDateRange,
  'selectDuration': (t) => t.selectDuration,
  'selectColor': (t) => t.selectColor,
  'from': (t) => t.from,
  'to': (t) => t.to,
  'lastDays': (t) => t.lastDays,
  'lastMonths': (t) => t.lastMonths,
  'thisMonth': (t) => t.thisMonth,
  'lastMonth': (t) => t.lastMonth,
  'thisYear': (t) => t.thisYear,
  'lastYear': (t) => t.lastYear,
  'millisecondsUnit': (t) => t.millisecondsUnit,
  'secondsUnit': (t) => t.secondsUnit,
  'minutesUnit': (t) => t.minutesUnit,
  'hoursUnit': (t) => t.hoursUnit,
  'secondsSymbol': (t) => t.secondsSymbol,
  'minutesSymbol': (t) => t.minutesSymbol,
  'hoursSymbol': (t) => t.hoursSymbol,
  'daysSymbol': (t) => t.daysSymbol,
  'keyControl': (t) => t.keyControl,
  'keyAlt': (t) => t.keyAlt,
  'keyShift': (t) => t.keyShift,
  'keyMeta': (t) => t.keyMeta,
  'themePickerTitle': (t) => t.themePickerTitle,
  'themePickerDescription': (t) => t.themePickerDescription,
  'themeMode': (t) => t.themeMode,
  'themeModeSystem': (t) => t.themeModeSystem,
  'themeModeLight': (t) => t.themeModeLight,
  'themeModeDark': (t) => t.themeModeDark,
  'themeModeSystemDescription': (t) => t.themeModeSystemDescription,
  'themeModeLightDescription': (t) => t.themeModeLightDescription,
  'themeModeDarkDescription': (t) => t.themeModeDarkDescription,
  'themeModeLabel': (t) => t.themeModeLabel,
  'baseColor': (t) => t.baseColor,
  'baseColorDescription': (t) => t.baseColorDescription,
  'baseColorLabel': (t) => t.baseColorLabel,
  'accentColor': (t) => t.accentColor,
  'accentColorDescription': (t) => t.accentColorDescription,
  'accentColorLabel': (t) => t.accentColorLabel,
  'base': (t) => t.base,
  'sameAsBase': (t) => t.sameAsBase,
  'sameAsBaseAccentLabel': (t) => t.sameAsBaseAccentLabel,
  'foundationLabel': (t) => t.foundationLabel,
  'closeThemePicker': (t) => t.closeThemePicker,
};

/// The English default of every [MyTranslations] string.
const Map<String, String> _english = {
  'loading': 'Loading…',
  'retry': 'Retry',
  'error': 'Something went wrong.',
  'filePickFailed': 'Could not pick the file.',
  'invalidFileFormat': 'Unsupported file format.',
  'linkLaunchFailed': 'Could not open link. Please try again later.',
  'dismiss': 'Dismiss',
  'uploadImage': 'Upload image',
  'uploadImagePrompt': 'How would you like to add the image?',
  'captureFromCamera': 'Capture from camera',
  'uploadFromGallery': 'Choose from gallery',
  'uploadFile': 'Upload file',
  'uploadFilePrompt': 'How would you like to add the file?',
  'chooseFile': 'Choose file',
  'cancel': 'Cancel',
  'biometricReason': 'Confirm it’s you to continue.',
  'confirm': 'Confirm',
  'ok': 'OK',
  'next': 'Next',
  'previous': 'Previous',
  'back': 'Back',
  'save': 'Save',
  'apply': 'Apply',
  'clear': 'Clear',
  'top': 'Top',
  'tryAgain': 'Try again',
  'firstPage': 'First page',
  'lastPage': 'Last page',
  'pageIndicatorLabel': 'Indicator {index} of {count}',
  'switchOn': 'Open',
  'switchOff': 'Close',
  'noData': 'No data available',
  'noOptions': 'No options found',
  'errorWithMessage': 'Error: {message}',
  'gallery': 'Gallery',
  'country': 'Country',
  'pressBackAgainToExit': 'Press back again to exit',
  'readMore': 'read more',
  'readLess': 'read less',
  'pullToRefresh': 'Pull to refresh',
  'releaseToRefresh': 'Release to refresh',
  'refreshing': 'Refreshing…',
  'refreshComplete': 'Refresh complete',
  'uploadRetry': 'Upload again',
  'uploadError': 'Error',
  'errorTitle': 'Something went wrong',
  'errorSubtitle': 'The application has encountered an unknown error.\nPlease try again later.',
  'emptyTitle': 'No records found',
  'emptySubtitle': 'If using a custom view, try adjusting the filters.\nOtherwise, create some data.',
  'noInternetTitle': 'No internet connection',
  'noInternetSubtitle': 'Please check your internet connection and try again.',
  'restrictedTitle': 'Restricted access',
  'restrictedSubtitle': 'Please refer to your system administrator.',
  'pageNotFoundTitle': '404: Page not found',
  'pageNotFoundSubtitle': "The page you are looking for doesn't seem to exist.",
  'selectDate': 'Select date',
  'selectMonth': 'Select month',
  'selectYear': 'Select year',
  'selectTime': 'Select time',
  'selectTimeRange': 'Select time range',
  'selectDateRange': 'Select range',
  'selectDuration': 'Select duration',
  'selectColor': 'Select color',
  'from': 'From',
  'to': 'To',
  'lastDays': 'Last {count} days',
  'lastMonths': 'Last {count} months',
  'thisMonth': 'This month',
  'lastMonth': 'Last month',
  'thisYear': 'This year',
  'lastYear': 'Last year',
  'millisecondsUnit': 'ms.',
  'secondsUnit': 'sec.',
  'minutesUnit': 'min.',
  'hoursUnit': 'hr.',
  'secondsSymbol': 's',
  'minutesSymbol': 'm',
  'hoursSymbol': 'h',
  'daysSymbol': 'd',
  'keyControl': 'Ctrl',
  'keyAlt': 'Alt',
  'keyShift': 'Shift',
  'keyMeta': 'Meta',
  'themePickerTitle': 'Theme',
  'themePickerDescription':
      'Choose how the app feels: mode, foundation, and accent.',
  'themeMode': 'Mode',
  'themeModeSystem': 'System',
  'themeModeLight': 'Light',
  'themeModeDark': 'Dark',
  'themeModeSystemDescription': 'Following your device appearance.',
  'themeModeLightDescription': 'Using the light theme preview.',
  'themeModeDarkDescription': 'Using the dark theme preview.',
  'themeModeLabel': '{mode} theme mode',
  'baseColor': 'Base color',
  'baseColorDescription':
      'Restrained surfaces, text, borders, and focus rings.',
  'baseColorLabel': '{name} base color',
  'accentColor': 'Accent color',
  'accentColorDescription': 'Primary actions, selection, and chart palette.',
  'accentColorLabel': '{name} accent color',
  'base': 'Base',
  'sameAsBase': 'Same as base',
  'sameAsBaseAccentLabel': 'Same as base accent color. Uses {name} as accent',
  'foundationLabel': '{name} foundation',
  'closeThemePicker': 'Close theme picker',
};

void main() {
  group('MyTypography', () {
    test('Geist is served from the nexa_theme package', () {
      expect(MyTypography.fontPackage, 'nexa_theme');
      expect(MyTypography.kDefaultFontFamily, 'packages/nexa_theme/Geist');
      expect(
        MyTypography.kDefaultFontFamilyMono,
        'packages/nexa_theme/GeistMono',
      );
      expect(
        const MyTypography.geist().bodyMedium.fontFamily,
        'packages/nexa_theme/Geist',
      );
    });
  });

  group('MyColorScheme', () {
    for (final name in _schemeNames) {
      test('$name builds light and dark variants', () {
        final light = MyColorScheme.fromName(name);
        final dark = MyColorScheme.fromName(name, brightness: Brightness.dark);
        expect(light.brightness, Brightness.light);
        expect(dark.brightness, Brightness.dark);
        expect(light.background, isNot(dark.background));
      });
    }

    test('fromName is case-insensitive and rejects unknown names', () {
      expect(MyColorScheme.fromName('BLUE').brightness, Brightness.light);
      expect(() => MyColorScheme.fromName('plaid'), throwsArgumentError);
    });

    test('copyWith replaces only the given tokens', () {
      final base = MyColorScheme.fromName('blue');
      final changed = base.copyWith(primary: const Color(0xFF123456));
      expect(changed.primary, const Color(0xFF123456));
      expect(changed.background, base.background);
      expect(changed.brightness, base.brightness);
    });
  });

  group('MyThemeData', () {
    test('lerp returns the end points at t = 0 and t = 1', () {
      final a = MyThemeData(colorScheme: MyColorScheme.fromName('blue'));
      final b = MyThemeData(colorScheme: MyColorScheme.fromName('rose'));
      expect(
        MyThemeData.lerp(a, b, 0).colorScheme.primary,
        a.colorScheme.primary,
      );
      expect(
        MyThemeData.lerp(a, b, 1).colorScheme.primary,
        b.colorScheme.primary,
      );
    });

    test('toMaterialColorScheme maps surfaces, outlines and the scrim', () {
      final scheme = MyColorScheme.fromName('blue');
      final material = scheme.toMaterialColorScheme();
      expect(material.scrim, Colors.black);
      expect(material.outlineVariant, scheme.border);
      expect(material.surfaceContainerLow, scheme.card);
      expect(material.surfaceContainerHigh, scheme.popover);
      expect(material.surfaceContainerHighest, scheme.muted);
    });

    test('toMaterialTheme keeps brightness and the Geist font', () {
      final dark = MyColorScheme.fromName('zinc', brightness: Brightness.dark);
      final material = dark.toMaterialTheme();
      expect(material.brightness, Brightness.dark);
      expect(
        material.textTheme.bodyMedium?.fontFamily,
        'packages/nexa_theme/Geist',
      );
    });
  });

  testWidgets('context.theme reads the nearest MyTheme', (tester) async {
    final data = MyThemeData(
      colorScheme: MyColorScheme.fromName('teal', brightness: Brightness.dark),
    );
    late MyThemeData seen;
    late MyTranslations strings;

    await tester.pumpWidget(
      MyTheme(
        data: data,
        child: Builder(
          builder: (context) {
            seen = context.theme;
            strings = MyTranslations.of(context);
            return const SizedBox();
          },
        ),
      ),
    );

    expect(seen, data);
    expect(seen.brightness, Brightness.dark);
    expect(strings.retry, 'Retry');
  });

  group('MyTranslations', () {
    test('every string defaults to English', () {
      const defaults = MyTranslations();
      expect(_strings.keys, unorderedEquals(_english.keys));
      for (final MapEntry(:key, value: read) in _strings.entries) {
        expect(read(defaults), _english[key], reason: key);
      }
    });

    test('MyEnglishTranslations matches the defaults', () {
      const english = MyEnglishTranslations();
      for (final MapEntry(:key, value: read) in _strings.entries) {
        expect(read(english), _english[key], reason: key);
      }
    });

    test('every string can be overridden', () {
      const custom = MyTranslations(
        confirm: 'Valider',
        firstPage: 'Première page',
        switchOn: 'Oui',
        noData: 'Aucune donnée',
        lastDays: '{count} derniers jours',
      );
      expect(custom.confirm, 'Valider');
      expect(custom.firstPage, 'Première page');
      expect(custom.switchOn, 'Oui');
      expect(custom.noData, 'Aucune donnée');
      expect(custom.lastDays, '{count} derniers jours');
      expect(custom.cancel, 'Cancel');
    });

    test('strings with placeholders keep them', () {
      const t = MyTranslations();
      expect(t.lastDays, contains('{count}'));
      expect(t.lastMonths, contains('{count}'));
      expect(
        t.pageIndicatorLabel,
        allOf(contains('{index}'), contains('{count}')),
      );
      expect(t.errorWithMessage, contains('{message}'));
      expect(t.themeModeLabel, contains('{mode}'));
      expect(t.baseColorLabel, contains('{name}'));
      expect(t.accentColorLabel, contains('{name}'));
      expect(t.sameAsBaseAccentLabel, contains('{name}'));
      expect(t.foundationLabel, contains('{name}'));
    });

    testWidgets('MyLocalizationsDelegate loads the resolved translations', (
      tester,
    ) async {
      const custom = MyTranslations(ok: 'D’accord');
      expect(
        await MyLocalizationsDelegate(resolver: (_) => custom)
            .load(const Locale('fr')),
        same(custom),
      );
      final fallback = await const MyLocalizationsDelegate().load(
        const Locale('fr'),
      );
      expect(fallback, isA<MyEnglishTranslations>());
      expect(fallback.ok, 'OK');
    });
  });
}
