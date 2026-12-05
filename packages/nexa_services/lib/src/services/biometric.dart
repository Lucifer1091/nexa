import 'package:flutter/widgets.dart';
import 'package:local_auth/local_auth.dart';
import 'package:nexa_theme/localization.dart';

/// The outcome of [Biometric.authenticate].
///
/// Switch over it to handle every case:
///
/// ```dart
/// switch (await Biometric.authenticate(context: context)) {
///   case BiometricSuccess():
///     signIn();
///   case BiometricCancelled():
///     break;
///   case BiometricNotEnrolled():
///     showEnrollHint();
///   case BiometricLockedOut(:final permanent):
///     showLockedOut(permanent);
///   case BiometricUnavailable() || BiometricFailed():
///     usePassword();
/// }
/// ```
sealed class BiometricResult {
  const BiometricResult();

  /// Whether the user was authenticated.
  bool get isSuccess => this is BiometricSuccess;
}

/// The user was authenticated.
final class BiometricSuccess extends BiometricResult {
  /// Creates a success result.
  const BiometricSuccess();
}

/// The user, the system or a timeout cancelled the prompt, or the user chose
/// the fallback button.
final class BiometricCancelled extends BiometricResult {
  /// Creates a cancelled result.
  const BiometricCancelled();
}

/// The device supports authentication, but no biometrics or device
/// credentials are enrolled.
final class BiometricNotEnrolled extends BiometricResult {
  /// Creates a not-enrolled result.
  const BiometricNotEnrolled();
}

/// Too many failed attempts locked authentication.
final class BiometricLockedOut extends BiometricResult {
  /// Creates a locked-out result.
  const BiometricLockedOut({required this.permanent});

  /// Whether biometrics stay locked until the user unlocks the device with
  /// another credential. When `false`, the lock lifts after a while.
  final bool permanent;
}

/// The device has no usable authentication hardware or support.
final class BiometricUnavailable extends BiometricResult {
  /// Creates an unavailable result.
  const BiometricUnavailable();
}

/// Authentication failed for another reason.
final class BiometricFailed extends BiometricResult {
  /// Creates a failed result.
  const BiometricFailed([this.error]);

  /// The platform error, or `null` when the user simply wasn't recognized.
  final Object? error;
}

/// Biometric and device-credential authentication through `local_auth`.
abstract final class Biometric {
  static final _auth = LocalAuthentication();

  /// Whether the device can authenticate with biometrics or a device
  /// credential.
  static Future<bool> get isSupported async {
    try {
      return await _auth.canCheckBiometrics || await _auth.isDeviceSupported();
    } on Exception {
      return false;
    }
  }

  /// Asks the user to authenticate.
  ///
  /// The prompt shows [reason], or else [MyTranslations.biometricReason] from
  /// [context], or else the English default. With [biometricOnly], device
  /// credentials such as a PIN are not offered.
  static Future<BiometricResult> authenticate({
    BuildContext? context,
    String? reason,
    bool biometricOnly = false,
  }) async {
    final translations = context == null
        ? const MyEnglishTranslations()
        : MyTranslations.of(context);
    final localizedReason = reason ?? translations.biometricReason;

    if (!await isSupported) return const BiometricUnavailable();
    try {
      final authenticated = await _auth.authenticate(
        localizedReason: localizedReason,
        persistAcrossBackgrounding: true,
        biometricOnly: biometricOnly,
      );
      return authenticated ? const BiometricSuccess() : const BiometricFailed();
    } on LocalAuthException catch (e) {
      return switch (e.code) {
        LocalAuthExceptionCode.userCanceled ||
        LocalAuthExceptionCode.systemCanceled ||
        LocalAuthExceptionCode.timeout ||
        LocalAuthExceptionCode.userRequestedFallback =>
          const BiometricCancelled(),
        LocalAuthExceptionCode.noBiometricsEnrolled ||
        LocalAuthExceptionCode.noCredentialsSet => const BiometricNotEnrolled(),
        LocalAuthExceptionCode.temporaryLockout => const BiometricLockedOut(
          permanent: false,
        ),
        LocalAuthExceptionCode.biometricLockout => const BiometricLockedOut(
          permanent: true,
        ),
        LocalAuthExceptionCode.noBiometricHardware ||
        LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable ||
        LocalAuthExceptionCode.uiUnavailable => const BiometricUnavailable(),
        LocalAuthExceptionCode.authInProgress ||
        LocalAuthExceptionCode.deviceError ||
        LocalAuthExceptionCode.unknownError => BiometricFailed(e),
      };
    }
  }
}
