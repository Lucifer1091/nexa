import 'dart:async';

import 'package:flutter/widgets.dart';

/// Visible strings used by the design system.
///
/// Every text that nexa_ui and nexa_services show by default comes from here,
/// so an application can translate them in one place. Applications can
/// subclass this type or return a customized instance from
/// [MyLocalizationsDelegate.resolver]. Strings that contain a placeholder in
/// braces, such as `{count}`, have it replaced before they are shown.
@immutable
class MyTranslations {
  /// Creates a set of translations, each string defaulting to English.
  const MyTranslations({
    this.loading = 'Loading…',
    this.retry = 'Retry',
    this.error = 'Something went wrong.',
    this.filePickFailed = 'Could not pick the file.',
    this.invalidFileFormat = 'Unsupported file format.',
    this.linkLaunchFailed = 'Could not open link. Please try again later.',
    this.dismiss = 'Dismiss',
    this.uploadImage = 'Upload image',
    this.uploadImagePrompt = 'How would you like to add the image?',
    this.captureFromCamera = 'Capture from camera',
    this.uploadFromGallery = 'Choose from gallery',
    this.uploadFile = 'Upload file',
    this.uploadFilePrompt = 'How would you like to add the file?',
    this.chooseFile = 'Choose file',
    this.cancel = 'Cancel',
    this.biometricReason = 'Confirm it’s you to continue.',
    this.confirm = 'Confirm',
    this.ok = 'OK',
    this.next = 'Next',
    this.previous = 'Previous',
    this.back = 'Back',
    this.save = 'Save',
    this.apply = 'Apply',
    this.clear = 'Clear',
    this.top = 'Top',
    this.tryAgain = 'Try Again',
    this.firstPage = 'First page',
    this.lastPage = 'Last page',
    this.pageIndicatorLabel = 'Indicator {index} of {count}',
    this.switchOn = 'Open',
    this.switchOff = 'Close',
    this.noData = 'No data available',
    this.noOptions = 'No options found',
    this.errorWithMessage = 'Error: {message}',
    this.gallery = 'Gallery',
    this.country = 'Country',
    this.pressBackAgainToExit = 'Press back again to exit',
    this.readMore = 'read more',
    this.readLess = 'read less',
    this.pullToRefresh = 'Pull to refresh',
    this.releaseToRefresh = 'Release to refresh',
    this.refreshing = 'Refreshing...',
    this.refreshComplete = 'Refresh complete',
    this.uploadRetry = 'Re-Upload',
    this.uploadError = 'Error',
    this.errorTitle = 'Something Went Wrong !!',
    this.errorSubtitle = 'The application has encountered an unknown error.\nPlease try again later.',
    this.emptyTitle = 'No Records Found !!',
    this.emptySubtitle = 'If using a custom view, try adjusting the filters.\nOtherwise, create some data !',
    this.noInternetTitle = 'No Internet Connection !!',
    this.noInternetSubtitle =
        'Please check your internet connection and try again.',
    this.restrictedTitle = 'Restricted Access !!',
    this.restrictedSubtitle = 'Please refer to your system administrator.',
    this.pageNotFoundTitle = '404, Page Not Found !!',
    this.pageNotFoundSubtitle =
        "The page you are looking for doesn't seem to exist.",
    this.selectDate = 'Select Date',
    this.selectMonth = 'Select Month',
    this.selectYear = 'Select Year',
    this.selectTime = 'Select Time',
    this.selectTimeRange = 'Select Time Range',
    this.selectDateRange = 'Select Range',
    this.selectDuration = 'Select Duration',
    this.selectColor = 'Select Color',
    this.from = 'From',
    this.to = 'To',
    this.lastDays = 'Last {count} days',
    this.lastMonths = 'Last {count} Months',
    this.thisMonth = 'This Month',
    this.lastMonth = 'Last Month',
    this.thisYear = 'This Year',
    this.lastYear = 'Last Year',
    this.millisecondsUnit = 'ms.',
    this.secondsUnit = 'sec.',
    this.minutesUnit = 'min.',
    this.hoursUnit = 'hr.',
    this.secondsSymbol = 's',
    this.minutesSymbol = 'm',
    this.hoursSymbol = 'h',
    this.daysSymbol = 'd',
    this.keyControl = 'Ctrl',
    this.keyAlt = 'Alt',
    this.keyShift = 'Shift',
    this.keyMeta = 'Meta',
    this.themePickerTitle = 'Theme',
    this.themePickerDescription =
        'Choose how the app feels: mode, foundation, and accent.',
    this.themeMode = 'Mode',
    this.themeModeSystem = 'System',
    this.themeModeLight = 'Light',
    this.themeModeDark = 'Dark',
    this.themeModeSystemDescription = 'Following your device appearance.',
    this.themeModeLightDescription = 'Using the light theme preview.',
    this.themeModeDarkDescription = 'Using the dark theme preview.',
    this.themeModeLabel = '{mode} theme mode',
    this.baseColor = 'Base color',
    this.baseColorDescription =
        'Restrained surfaces, text, borders, and focus rings.',
    this.baseColorLabel = '{name} base color',
    this.accentColor = 'Accent color',
    this.accentColorDescription =
        'Primary actions, selection, and chart palette.',
    this.accentColorLabel = '{name} accent color',
    this.base = 'Base',
    this.sameAsBase = 'Same as base',
    this.sameAsBaseAccentLabel =
        'Same as base accent color. Uses {name} as accent',
    this.foundationLabel = '{name} foundation',
    this.closeThemePicker = 'Close theme picker',
  });

  /// Text shown while content is loading.
  final String loading;

  /// Label of buttons that retry a failed action.
  final String retry;

  /// Generic message shown when something went wrong.
  final String error;

  /// Message shown when a file could not be picked.
  final String filePickFailed;

  /// Message shown when a picked file has an unsupported format.
  final String invalidFileFormat;

  /// Message shown when a link could not be opened.
  final String linkLaunchFailed;

  /// Label of buttons that dismiss a message, and the semantic label of
  /// dialog barriers.
  final String dismiss;

  /// Title of the dialog that asks how to add an image.
  final String uploadImage;

  /// Message of the dialog that asks how to add an image.
  final String uploadImagePrompt;

  /// Label of the option that captures an image with the camera.
  final String captureFromCamera;

  /// Label of the option that chooses an image from the gallery.
  final String uploadFromGallery;

  /// Title of the dialog that asks how to add a file.
  final String uploadFile;

  /// Message of the dialog that asks how to add a file.
  final String uploadFilePrompt;

  /// Label of the option that chooses a file from the device.
  final String chooseFile;

  /// Label of buttons that cancel the current action.
  final String cancel;

  /// The reason shown in the system biometric prompt.
  final String biometricReason;

  /// Label of buttons that confirm the current action.
  final String confirm;

  /// Label of buttons that accept a choice and close a dialog.
  final String ok;

  /// Label of buttons that go to the next step, page or item.
  final String next;

  /// Label of buttons that go to the previous page or item.
  final String previous;

  /// Label of buttons that go back one step.
  final String back;

  /// Label of buttons that save a change.
  final String save;

  /// Label of buttons that apply a change.
  final String apply;

  /// Label of options that clear the current selection.
  final String clear;

  /// Label of the back-to-top button.
  final String top;

  /// Label of the button of an error or empty state.
  final String tryAgain;

  /// Tooltip of the button that goes to the first page.
  final String firstPage;

  /// Tooltip of the button that goes to the last page.
  final String lastPage;

  /// Semantic label of a page indicator dot. `{index}` is replaced by the
  /// one-based position and `{count}` by the number of pages.
  final String pageIndicatorLabel;

  /// Text shown on a text switch when it is on.
  final String switchOn;

  /// Text shown on a text switch when it is off.
  final String switchOff;

  /// Message shown when there is no data to display.
  final String noData;

  /// Message shown when a select has no options to show.
  final String noOptions;

  /// Message shown for a failed data load. `{message}` is replaced by the
  /// error message.
  final String errorWithMessage;

  /// Title of the full-screen image gallery.
  final String gallery;

  /// Placeholder of the country selector of a phone number field.
  final String country;

  /// Message shown after the first back press when a second one exits.
  final String pressBackAgainToExit;

  /// Link that expands a collapsed text.
  final String readMore;

  /// Link that collapses an expanded text.
  final String readLess;

  /// Text shown while the user pulls to refresh.
  final String pullToRefresh;

  /// Text shown when releasing the pull starts a refresh.
  final String releaseToRefresh;

  /// Text shown while refreshing.
  final String refreshing;

  /// Text shown when a refresh has finished.
  final String refreshComplete;

  /// Text shown on a file whose upload can be retried.
  final String uploadRetry;

  /// Text shown on a file whose upload failed.
  final String uploadError;

  /// Title of the generic error state.
  final String errorTitle;

  /// Explanation of the generic error state.
  final String errorSubtitle;

  /// Title of the empty state.
  final String emptyTitle;

  /// Explanation of the empty state.
  final String emptySubtitle;

  /// Title of the no-connection state.
  final String noInternetTitle;

  /// Explanation of the no-connection state.
  final String noInternetSubtitle;

  /// Title of the restricted-access state.
  final String restrictedTitle;

  /// Explanation of the restricted-access state.
  final String restrictedSubtitle;

  /// Title of the page-not-found state.
  final String pageNotFoundTitle;

  /// Explanation of the page-not-found state.
  final String pageNotFoundSubtitle;

  /// Title of the date picker.
  final String selectDate;

  /// Title of the month picker.
  final String selectMonth;

  /// Title of the year picker.
  final String selectYear;

  /// Title of the time picker.
  final String selectTime;

  /// Title of the time range picker.
  final String selectTimeRange;

  /// Title of the date range picker.
  final String selectDateRange;

  /// Title of the duration picker.
  final String selectDuration;

  /// Title of the color picker dialog.
  final String selectColor;

  /// Label of the start of a range.
  final String from;

  /// Label of the end of a range.
  final String to;

  /// Quick date range covering the last days. `{count}` is replaced by the
  /// number of days.
  final String lastDays;

  /// Quick date range covering the last months. `{count}` is replaced by the
  /// number of months.
  final String lastMonths;

  /// Quick date range covering the current month.
  final String thisMonth;

  /// Quick date range covering the previous month.
  final String lastMonth;

  /// Quick date range covering the current year.
  final String thisYear;

  /// Quick date range covering the previous year.
  final String lastYear;

  /// Unit shown by the duration picker when counting milliseconds.
  final String millisecondsUnit;

  /// Unit shown by the duration picker when counting seconds.
  final String secondsUnit;

  /// Unit shown by the duration picker when counting minutes.
  final String minutesUnit;

  /// Unit shown by the duration picker when counting hours.
  final String hoursUnit;

  /// Short suffix for whole seconds in the duration picker.
  final String secondsSymbol;

  /// Short suffix for whole minutes in the duration picker.
  final String minutesSymbol;

  /// Short suffix for whole hours in the duration picker.
  final String hoursSymbol;

  /// Short suffix for whole days in the duration picker.
  final String daysSymbol;

  /// Name of the Control key in keyboard shortcuts.
  final String keyControl;

  /// Name of the Alt key in keyboard shortcuts.
  final String keyAlt;

  /// Name of the Shift key in keyboard shortcuts.
  final String keyShift;

  /// Name of the Meta key in keyboard shortcuts.
  final String keyMeta;

  /// Title of the theme picker.
  final String themePickerTitle;

  /// Description of the theme picker.
  final String themePickerDescription;

  /// Title of the theme mode section of the theme picker.
  final String themeMode;

  /// Name of the theme mode that follows the device.
  final String themeModeSystem;

  /// Name of the light theme mode.
  final String themeModeLight;

  /// Name of the dark theme mode.
  final String themeModeDark;

  /// Description of the theme mode that follows the device.
  final String themeModeSystemDescription;

  /// Description of the light theme mode.
  final String themeModeLightDescription;

  /// Description of the dark theme mode.
  final String themeModeDarkDescription;

  /// Semantic label of a theme mode option. `{mode}` is replaced by the mode
  /// name.
  final String themeModeLabel;

  /// Title of the base color section of the theme picker.
  final String baseColor;

  /// Description of the base color section of the theme picker.
  final String baseColorDescription;

  /// Semantic label of a base color option. `{name}` is replaced by the color
  /// name.
  final String baseColorLabel;

  /// Title of the accent color section of the theme picker.
  final String accentColor;

  /// Description of the accent color section of the theme picker.
  final String accentColorDescription;

  /// Semantic label of an accent color option. `{name}` is replaced by the
  /// color name.
  final String accentColorLabel;

  /// Label of the accent option that reuses the base color.
  final String base;

  /// Tooltip of the accent option that reuses the base color.
  final String sameAsBase;

  /// Semantic label of the accent option that reuses the base color.
  /// `{name}` is replaced by the base color name.
  final String sameAsBaseAccentLabel;

  /// Title of the theme preview. `{name}` is replaced by the base color name.
  final String foundationLabel;

  /// Semantic label of the button that closes the theme picker.
  final String closeThemePicker;

  /// Returns the [MyTranslations] of the closest [Localizations] ancestor, or
  /// English when there is none.
  static MyTranslations of(BuildContext context) {
    return Localizations.of<MyTranslations>(context, MyTranslations) ??
        const MyEnglishTranslations();
  }
}

/// Built-in English fallback.
class MyEnglishTranslations extends MyTranslations {
  /// Creates the English translations.
  const MyEnglishTranslations();
}

/// Resolves the [MyTranslations] for a [locale].
///
/// Returning `null` selects the English fallback.
typedef MyTranslationsResolver = FutureOr<MyTranslations?> Function(
  Locale locale,
);

/// Loads host-provided translations and falls back to English.
class MyLocalizationsDelegate extends LocalizationsDelegate<MyTranslations> {
  /// Creates a delegate that loads translations through [resolver].
  const MyLocalizationsDelegate({this.resolver});

  /// Provides the translations for a locale, or `null` to use English.
  final MyTranslationsResolver? resolver;

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MyTranslations> load(Locale locale) async {
    return await resolver?.call(locale) ?? const MyEnglishTranslations();
  }

  @override
  bool shouldReload(covariant MyLocalizationsDelegate old) {
    return old.resolver != resolver;
  }
}
