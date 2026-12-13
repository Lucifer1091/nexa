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
      expect(MyJwtDecoder.decode(token), {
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
      expect(MyJwtDecoder.decode(token), payload);
    });

    test('throws for a token without three parts', () {
      expect(
        () => MyJwtDecoder.decode('a.b'),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            'Invalid token',
          ),
        ),
      );
      expect(() => MyJwtDecoder.decode(''), throwsFormatException);
      expect(() => MyJwtDecoder.decode('a.b.c.d'), throwsFormatException);
    });

    test('throws for a payload that is not base64 JSON', () {
      for (final String token in <String>[
        'a.%%%.c',
        'a.${base64Url.encode(utf8.encode('not json'))}.c',
        'a.${_segment([1, 2])}.c',
      ]) {
        expect(
          () => MyJwtDecoder.decode(token),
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
      expect(MyJwtDecoder.tryDecode('nope'), isNull);
      expect(MyJwtDecoder.tryDecode('a.%%%.c'), isNull);
      expect(MyJwtDecoder.tryDecode(_token({'a': 1})), {'a': 1});
    });
  });

  group('expiry', () {
    test('a token that expires in the future is not expired', () {
      final DateTime exp = DateTime.now().add(const Duration(hours: 1));
      final String token = _token({'exp': _epochSeconds(exp)});

      expect(MyJwtDecoder.isExpired(token), isFalse);
      expect(
        MyJwtDecoder.getExpirationDate(token)!.millisecondsSinceEpoch,
        _epochSeconds(exp) * 1000,
      );
      expect(
        MyJwtDecoder.getRemainingTime(token),
        isA<Duration>().having(
          (d) => d.inMinutes,
          'minutes',
          inInclusiveRange(58, 60),
        ),
      );
    });

    test('a token that expired in the past is expired', () {
      final String token = _token({'exp': _epochSeconds(DateTime.now()) - 60});
      expect(MyJwtDecoder.isExpired(token), isTrue);
      expect(MyJwtDecoder.getRemainingTime(token)!.isNegative, isTrue);
    });

    test('accepts exp as a numeric string', () {
      final int exp = _epochSeconds(DateTime.now()) + 3600;
      expect(MyJwtDecoder.isExpired(_token({'exp': '$exp'})), isFalse);
    });

    test('accepts a fractional exp (NumericDate allows fractions)', () {
      final double exp = _epochSeconds(DateTime.now()) + 3600.5;
      final String token = _token({'exp': exp});
      expect(MyJwtDecoder.isExpired(token), isFalse);
      expect(
        MyJwtDecoder.getExpirationDate(token)!.millisecondsSinceEpoch,
        exp.toInt() * 1000,
      );
    });

    test('getTokenTime is the time since iat', () {
      final String token = _token({'iat': _epochSeconds(DateTime.now()) - 120});
      expect(
        MyJwtDecoder.getTokenTime(token)!.inSeconds,
        inInclusiveRange(119, 122),
      );
    });

    test('expiry helpers throw for malformed tokens', () {
      expect(() => MyJwtDecoder.isExpired('bad'), throwsFormatException);
      expect(() => MyJwtDecoder.getTokenTime('bad'), throwsFormatException);
    });
  });
}
