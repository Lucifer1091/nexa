import 'package:flutter/widgets.dart';
import 'package:local_auth/local_auth.dart';
import 'package:nexa_theme/localization.dart';

/// The outcome of [MyBiometric.authenticate].
///
/// Switch over it to handle every case:
///
/// ```dart
/// switch (await MyBiometric.authenticate(context: context)) {
///   case MyBiometricSuccess():
///     signIn();
///   case MyBiometricCancelled():
///     break;
///   case MyBiometricNotEnrolled():
///     showEnrollHint();
///   case MyBiometricLockedOut(:final permanent):
///     showLockedOut(permanent);
///   case MyBiometricUnavailable() || MyBiometricFailed():
///     usePassword();
/// }
/// ```
sealed class MyBiometricResult {
  const MyBiometricResult();

  /// Whether the user was authenticated.
  bool get isSuccess => this is MyBiometricSuccess;
}

/// The user was authenticated.
final class MyBiometricSuccess extends MyBiometricResult {
  /// Creates a success result.
  const MyBiometricSuccess();
}

/// The user, the system or a timeout cancelled the prompt, or the user chose
/// the fallback button.
final class MyBiometricCancelled extends MyBiometricResult {
  /// Creates a cancelled result.
  const MyBiometricCancelled();
}

/// The device supports authentication, but no biometrics or device
/// credentials are enrolled.
final class MyBiometricNotEnrolled extends MyBiometricResult {
  /// Creates a not-enrolled result.
  const MyBiometricNotEnrolled();
}

/// Too many failed attempts locked authentication.
final class MyBiometricLockedOut extends MyBiometricResult {
  /// Creates a locked-out result.
  const MyBiometricLockedOut({required this.permanent});

  /// Whether biometrics stay locked until the user unlocks the device with
  /// another credential. When `false`, the lock lifts after a while.
  final bool permanent;
}

/// The device has no usable authentication hardware or support.
final class MyBiometricUnavailable extends MyBiometricResult {
  /// Creates an unavailable result.
  const MyBiometricUnavailable();
}

/// Authentication failed for another reason.
final class MyBiometricFailed extends MyBiometricResult {
  /// Creates a failed result.
  const MyBiometricFailed([this.error]);

  /// The platform error, or `null` when the user simply wasn't recognized.
  final Object? error;
}

/// MyBiometric and device-credential authentication through `local_auth`.
abstract final class MyBiometric {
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
  static Future<MyBiometricResult> authenticate({
    BuildContext? context,
    String? reason,
    bool biometricOnly = false,
  }) async {
    final translations = context == null
        ? const MyEnglishTranslations()
        : MyTranslations.of(context);
    final localizedReason = reason ?? translations.biometricReason;

    if (!await isSupported) return const MyBiometricUnavailable();
    try {
      final authenticated = await _auth.authenticate(
        localizedReason: localizedReason,
        persistAcrossBackgrounding: true,
        biometricOnly: biometricOnly,
      );
      return authenticated
          ? const MyBiometricSuccess()
          : const MyBiometricFailed();
    } on LocalAuthException catch (e) {
      return switch (e.code) {
        LocalAuthExceptionCode.userCanceled ||
        LocalAuthExceptionCode.systemCanceled ||
        LocalAuthExceptionCode.timeout ||
        LocalAuthExceptionCode.userRequestedFallback =>
          const MyBiometricCancelled(),
        LocalAuthExceptionCode.noBiometricsEnrolled ||
        LocalAuthExceptionCode.noCredentialsSet =>
          const MyBiometricNotEnrolled(),
        LocalAuthExceptionCode.temporaryLockout => const MyBiometricLockedOut(
          permanent: false,
        ),
        LocalAuthExceptionCode.biometricLockout => const MyBiometricLockedOut(
          permanent: true,
        ),
        LocalAuthExceptionCode.noBiometricHardware ||
        LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable ||
        LocalAuthExceptionCode.uiUnavailable => const MyBiometricUnavailable(),
        LocalAuthExceptionCode.authInProgress ||
        LocalAuthExceptionCode.deviceError ||
        LocalAuthExceptionCode.unknownError => MyBiometricFailed(e),
      };
    }
  }
}
