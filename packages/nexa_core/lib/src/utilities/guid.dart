import 'dart:math';

/// Generates unique identifiers: UUIDs, ULIDs and random IDs.
///
/// ```dart
/// MyGuid.uuid(); // 'f47ac10b-58cc-4372-a567-0e02b2c3d479'
/// MyGuid.ulid(); // '01JEB8Z3M5Q7R9T1V3X5Z7B9D1'
/// MyGuid.randomId(12); // 'aZ3kP9qL2mX7'
/// ```
abstract final class MyGuid {
  static final Random _secure = Random.secure();

  /// Returns a random version 4 UUID as defined by RFC 4122, such as
  /// `f47ac10b-58cc-4372-a567-0e02b2c3d479`.
  ///
  /// The 122 random bits come from [Random.secure].
  static String uuid() {
    final bytes = List<int>.generate(16, (_) => _secure.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40; // Version 4.
    bytes[8] = (bytes[8] & 0x3f) | 0x80; // RFC 4122 variant.
    final hex = [
      for (final byte in bytes) byte.toRadixString(16).padLeft(2, '0'),
    ].join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
        '${hex.substring(20)}';
  }

  /// Returns a ULID: a 26-character, lexicographically sortable identifier.
  ///
  /// The first 10 characters encode the current time in milliseconds and the
  /// last 16 are random, both in Crockford's base 32. IDs created in a later
  /// millisecond sort after earlier ones.
  static String ulid() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    const encodingChars = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';
    String encodeTime(int time, int length) {
      final buffer = StringBuffer();
      for (var i = length - 1; i >= 0; i--) {
        // Divide instead of shifting: on the web, shifts truncate to 32 bits.
        buffer.write(encodingChars[(time ~/ pow(32, i)) % 32]);
      }
      return buffer.toString();
    }

    final timePart = encodeTime(timestamp, 10);
    final randomPart = List.generate(
      16,
      (_) => encodingChars[_secure.nextInt(encodingChars.length)],
    ).join();

    return timePart + randomPart;
  }

  /// Returns a random string of [length] letters and digits (`A–Z`, `a–z`,
  /// `0–9`), drawn from [Random.secure].
  ///
  /// Use it for short tokens and keys; use [uuid] or [ulid] when the value
  /// must follow a standard format.
  static String randomId([int length = 36]) {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    final buffer = StringBuffer();
    for (var i = 0; i < length; i++) {
      buffer.write(chars[_secure.nextInt(chars.length)]);
    }
    return buffer.toString();
  }
}
