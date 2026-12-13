import 'dart:convert';

/// Decodes JWT payloads and reads their expiry claims.
class MyJwtDecoder {
  MyJwtDecoder._();

  /// Decode a string JWT token into a `Map<String, dynamic>`
  static Map<String, dynamic>? decode(String token) {
    final splitToken = token.split('.');
    if (splitToken.length != 3) {
      throw const FormatException('Invalid token');
    }
    try {
      final payloadBase64 = splitToken[1];
      final normalizedPayload = base64.normalize(payloadBase64);
      final payloadString = utf8.decode(base64.decode(normalizedPayload));
      final decodedPayload = jsonDecode(payloadString);

      return decodedPayload as Map<String, dynamic>?;
    } catch (error) {
      throw const FormatException('Invalid payload');
    }
  }

  /// Returns null if the token is not valid
  static Map<String, dynamic>? tryDecode(String token) {
    try {
      return decode(token);
    } catch (error) {
      return null;
    }
  }

  /// Whether the token has expired.
  ///
  /// A token expires at its `exp` claim: it counts as expired from that
  /// moment on (RFC 7519, section 4.1.4). The `exp` claim is optional; a
  /// token without one never expires, so this returns `false` for it.
  ///
  /// Throws a [FormatException] if the token cannot be decoded or its `exp`
  /// claim is present but not a number.
  static bool isExpired(String token) {
    final DateTime? expirationDate = getExpirationDate(token);
    if (expirationDate == null) return false;
    return !DateTime.now().isBefore(expirationDate);
  }

  /// Returns the token's expiry date (the `exp` claim), or `null` if the
  /// token has no `exp` claim and therefore does not expire.
  ///
  /// Throws a [FormatException] if the token cannot be decoded or its `exp`
  /// claim is present but not a number.
  static DateTime? getExpirationDate(String token) =>
      _claimDate(_payload(token), 'exp');

  /// Returns how long ago the token was issued (now minus the `iat` claim),
  /// or `null` if the token has no `iat` claim.
  ///
  /// Throws a [FormatException] if the token cannot be decoded or its `iat`
  /// claim is present but not a number.
  static Duration? getTokenTime(String token) {
    final DateTime? issuedAtDate = _claimDate(_payload(token), 'iat');
    if (issuedAtDate == null) return null;
    return DateTime.now().difference(issuedAtDate);
  }

  /// Returns the time left until the token expires (negative once it has
  /// expired), or `null` if the token has no `exp` claim and therefore does
  /// not expire.
  ///
  /// Throws a [FormatException] if the token cannot be decoded or its `exp`
  /// claim is present but not a number.
  static Duration? getRemainingTime(String token) {
    final DateTime? expirationDate = getExpirationDate(token);
    if (expirationDate == null) return null;
    return expirationDate.difference(DateTime.now());
  }

  static Map<String, dynamic> _payload(String token) {
    final Map<String, dynamic>? payload = decode(token);
    if (payload == null) throw const FormatException('Invalid payload');
    return payload;
  }

  /// Reads a NumericDate claim, which may be fractional or a numeric string.
  /// Returns `null` when the claim is absent (or JSON `null`) and throws a
  /// [FormatException] when it is present but not numeric.
  static DateTime? _claimDate(Map<String, dynamic> payload, String claim) {
    final Object? value = payload[claim];
    final num? seconds = switch (value) {
      null => null,
      final num number => number,
      final String text => num.tryParse(text.trim()),
      _ => null,
    };
    if (value == null) return null;
    if (seconds == null || !seconds.isFinite) {
      throw FormatException('Invalid "$claim" claim', value.toString());
    }
    return DateTime.fromMillisecondsSinceEpoch(seconds.toInt() * 1000);
  }
}
