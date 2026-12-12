import 'dart:math';

/// Generates unique identifiers: UUIDs, ULIDs and random IDs.
///
/// Which one to use:
///
/// | Method | Looks like | Sorts by creation time | Use for |
/// |---|---|---|---|
/// | [uuid] | `f47ac10b-58cc-4372-a567-0e02b2c3d479` | no | IDs in the standard format |
/// | [uuidV7] | `0193a3c2-1f4e-7a01-9c2b-5d8e3f6a7b90` | yes | database keys in the standard format |
/// | [ulid] | `01JEB8Z3M5Q7R9T1V3X5Z7B9D1` | yes | compact sortable keys |
/// | [randomId] | `V1StGXR8Z5jdHi6BmyT2k` | no | short tokens, invite codes, OTPs |
///
/// All of them draw from [Random.secure] by default.
abstract final class MyGuid {
  static final Random _secure = Random.secure();

  static const String _crockford = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';

  /// The letters and digits `A–Z`, `a–z` and `0–9`, [randomId]'s default
  /// alphabet.
  static const String alphanumeric =
      'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';

  /// Returns a random version 4 UUID as defined by RFC 9562, such as
  /// `f47ac10b-58cc-4372-a567-0e02b2c3d479`.
  ///
  /// The 122 random bits come from [random], or [Random.secure] by default.
  /// Pass a seeded [Random] only for repeatable test data.
  static String uuid({Random? random}) {
    final rnd = random ?? _secure;
    final bytes = List<int>.generate(16, (_) => rnd.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40; // Version 4.
    bytes[8] = (bytes[8] & 0x3f) | 0x80; // RFC 9562 variant.
    return _formatUuid(bytes);
  }

  static int _v7LastTime = -1;
  static int _v7Counter = 0;

  /// Returns a version 7 UUID as defined by RFC 9562, such as
  /// `0193a3c2-1f4e-7a01-9c2b-5d8e3f6a7b90`.
  ///
  /// The first 48 bits are the current time in milliseconds, so UUIDs sort
  /// by creation time, which keeps database indexes compact. Within the same
  /// millisecond the next 12 bits act as a counter, so IDs created in a
  /// burst still sort in creation order. The remaining 62 bits are random.
  static String uuidV7() {
    var time = DateTime.now().millisecondsSinceEpoch;
    if (time <= _v7LastTime) {
      // Same millisecond, or the clock went back: count up from the last ID.
      time = _v7LastTime;
      _v7Counter++;
      if (_v7Counter > 0xfff) {
        // The counter is full: borrow the next millisecond.
        time++;
        _v7Counter = _secure.nextInt(0x800);
      }
    } else {
      // Start low, leaving room to count up within this millisecond.
      _v7Counter = _secure.nextInt(0x800);
    }
    _v7LastTime = time;

    final bytes = List<int>.generate(16, (_) => _secure.nextInt(256));
    // Divide instead of shifting: on the web, shifts truncate to 32 bits.
    var t = time;
    for (var i = 5; i >= 0; i--) {
      bytes[i] = t % 256;
      t ~/= 256;
    }
    bytes[6] = 0x70 | (_v7Counter >> 8); // Version 7 + counter high bits.
    bytes[7] = _v7Counter & 0xff;
    bytes[8] = (bytes[8] & 0x3f) | 0x80; // RFC 9562 variant.
    return _formatUuid(bytes);
  }

  static int _ulidLastTime = -1;
  static final List<int> _ulidLastRandom = List<int>.filled(16, 0);

  /// Returns a ULID: a 26-character, lexicographically sortable identifier
  /// such as `01JEB8Z3M5Q7R9T1V3X5Z7B9D1`.
  ///
  /// The first 10 characters encode the current time in milliseconds and the
  /// last 16 are random, both in Crockford's base 32. ULIDs are monotonic:
  /// within the same millisecond, each one adds 1 to the previous random
  /// part, so IDs created in a burst still sort in creation order.
  static String ulid() {
    var time = DateTime.now().millisecondsSinceEpoch;
    if (time <= _ulidLastTime) {
      // Same millisecond, or the clock went back: count up from the last ID.
      time = _ulidLastTime;
      _incrementUlidRandom();
    } else {
      for (var i = 0; i < 16; i++) {
        _ulidLastRandom[i] = _secure.nextInt(32);
      }
    }
    _ulidLastTime = time;

    final chars = List<String>.filled(26, '');
    // Divide instead of shifting: on the web, shifts truncate to 32 bits.
    var t = time;
    for (var i = 9; i >= 0; i--) {
      chars[i] = _crockford[t % 32];
      t ~/= 32;
    }
    for (var i = 0; i < 16; i++) {
      chars[10 + i] = _crockford[_ulidLastRandom[i]];
    }
    return chars.join();
  }

  /// Adds 1 to the 80-bit random part, carrying from the last digit.
  static void _incrementUlidRandom() {
    for (var i = 15; i >= 0; i--) {
      if (_ulidLastRandom[i] < 31) {
        _ulidLastRandom[i]++;
        return;
      }
      _ulidLastRandom[i] = 0;
    }
    // All 2^80 values used in one millisecond; never happens in practice.
    throw StateError('ULID random part overflowed within one millisecond');
  }

  /// Returns a random string of [length] characters from [alphabet], drawn
  /// from [Random.secure].
  ///
  /// The default 21 alphanumeric characters carry about 125 random bits, as
  /// much as a UUID. Pass a smaller [alphabet] for codes people type, such
  /// as digits for an OTP:
  ///
  /// ```dart
  /// MyGuid.randomId();                                // 'V1StGXR8Z5jdHi6BmyT2k'
  /// MyGuid.randomId(length: 6, alphabet: '0123456789'); // '482916'
  /// ```
  ///
  /// Throws an [ArgumentError] when [length] is negative or [alphabet] is
  /// empty.
  static String randomId({int length = 21, String alphabet = alphanumeric}) {
    if (length < 0) {
      throw ArgumentError.value(length, 'length', 'must not be negative');
    }
    if (alphabet.isEmpty) {
      throw ArgumentError.value(alphabet, 'alphabet', 'must not be empty');
    }
    final chars = alphabet.runes.map(String.fromCharCode).toList();
    return List.generate(
      length,
      (_) => chars[_secure.nextInt(chars.length)],
    ).join();
  }

  static String _formatUuid(List<int> bytes) {
    final hex = [
      for (final byte in bytes) byte.toRadixString(16).padLeft(2, '0'),
    ].join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
        '${hex.substring(20)}';
  }
}
