import 'dart:convert';

import 'package:nexa_network/nexa_network.dart';
import 'package:test/test.dart';

String _segment(Object? json) =>
    base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');

String _token(Object? payload) =>
    '${_segment({'alg': 'HS256', 'typ': 'JWT'})}.${_segment(payload)}.sig';

int _epochSeconds(DateTime time) => time.millisecondsSinceEpoch ~/ 1000;

void main() {
  group('decode', () {
    test('returns the payload claims', () {
      final String token = _token({'sub': '42', 'name': 'Ann', 'admin': true});
      expect(JwtDecoder.decode(token), {
        'sub': '42',
        'name': 'Ann',
        'admin': true,
      });
    });

    test('handles base64url characters and missing padding', () {
      // '??>' and '~~~' encode to '-' and '_' in base64url.
      final Map<String, Object?> payload = {'s': '??>~~~', 'n': 'é'};
      final String token = _token(payload);
      expect(token.split('.')[1], anyOf(contains('-'), contains('_')));
      expect(JwtDecoder.decode(token), payload);
    });

    test('throws for a token without three parts', () {
      expect(
        () => JwtDecoder.decode('a.b'),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            'Invalid token',
          ),
        ),
      );
      expect(() => JwtDecoder.decode(''), throwsFormatException);
      expect(() => JwtDecoder.decode('a.b.c.d'), throwsFormatException);
    });

    test('throws for a payload that is not base64 JSON', () {
      for (final String token in <String>[
        'a.%%%.c',
        'a.${base64Url.encode(utf8.encode('not json'))}.c',
        'a.${_segment([1, 2])}.c',
      ]) {
        expect(
          () => JwtDecoder.decode(token),
          throwsA(
            isA<FormatException>().having(
              (e) => e.message,
              'message',
              'Invalid payload',
            ),
          ),
          reason: token,
        );
      }
    });

    test('tryDecode returns null instead of throwing', () {
      expect(JwtDecoder.tryDecode('nope'), isNull);
      expect(JwtDecoder.tryDecode('a.%%%.c'), isNull);
      expect(JwtDecoder.tryDecode(_token({'a': 1})), {'a': 1});
    });
  });

  group('expiry', () {
    test('a token that expires in the future is not expired', () {
      final DateTime exp = DateTime.now().add(const Duration(hours: 1));
      final String token = _token({'exp': _epochSeconds(exp)});

      expect(JwtDecoder.isExpired(token), isFalse);
      expect(
        JwtDecoder.getExpirationDate(token)!.millisecondsSinceEpoch,
        _epochSeconds(exp) * 1000,
      );
      expect(
        JwtDecoder.getRemainingTime(token),
        isA<Duration>().having(
          (d) => d.inMinutes,
          'minutes',
          inInclusiveRange(58, 60),
        ),
      );
    });

    test('a token that expired in the past is expired', () {
      final String token = _token({'exp': _epochSeconds(DateTime.now()) - 60});
      expect(JwtDecoder.isExpired(token), isTrue);
      expect(JwtDecoder.getRemainingTime(token)!.isNegative, isTrue);
    });

    test('accepts exp as a numeric string', () {
      final int exp = _epochSeconds(DateTime.now()) + 3600;
      expect(JwtDecoder.isExpired(_token({'exp': '$exp'})), isFalse);
    });

    test('accepts a fractional exp (NumericDate allows fractions)', () {
      final double exp = _epochSeconds(DateTime.now()) + 3600.5;
      final String token = _token({'exp': exp});
      expect(JwtDecoder.isExpired(token), isFalse);
      expect(
        JwtDecoder.getExpirationDate(token)!.millisecondsSinceEpoch,
        exp.toInt() * 1000,
      );
    });

    test('getTokenTime is the time since iat', () {
      final String token = _token({'iat': _epochSeconds(DateTime.now()) - 120});
      expect(
        JwtDecoder.getTokenTime(token)!.inSeconds,
        inInclusiveRange(119, 122),
      );
    });

    test('expiry helpers throw for malformed tokens', () {
      expect(() => JwtDecoder.isExpired('bad'), throwsFormatException);
      expect(() => JwtDecoder.getTokenTime('bad'), throwsFormatException);
    });
  });
}
