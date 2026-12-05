import 'dart:async';

import 'package:flutter/widgets.dart';

/// Visible strings used by the design system.
///
/// Applications can subclass this type or return a customized instance from
/// [MyLocalizationsDelegate.resolver].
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
    this.cancel = 'Cancel',
    this.biometricReason = 'Confirm it’s you to continue.',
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

  /// Label of buttons that dismiss a message.
  final String dismiss;

  /// Title of the dialog that asks how to add an image.
  final String uploadImage;

  /// Message of the dialog that asks how to add an image.
  final String uploadImagePrompt;

  /// Label of the option that captures an image with the camera.
  final String captureFromCamera;

  /// Label of the option that chooses an image from the gallery.
  final String uploadFromGallery;

  /// Label of buttons that cancel the current action.
  final String cancel;

  /// The reason shown in the system biometric prompt.
  final String biometricReason;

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
