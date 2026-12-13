// Regression tests for bugs fixed before the 0.1.0 release.
import 'dart:convert';

// Imported without `hide`: nexa_network must not export names that clash
// with dio's public API (dio has its own `ResponseDecoder`).
import 'package:dio/dio.dart';
import 'package:nexa_network/nexa_network.dart';
import 'package:test/test.dart';

import 'support/fakes.dart';

String _segment(Object? json) =>
    base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');

String _token(Object? payload) =>
    '${_segment({'alg': 'HS256', 'typ': 'JWT'})}.${_segment(payload)}.sig';

int _epochSeconds(DateTime time) => time.millisecondsSinceEpoch ~/ 1000;

void main() {
  group('MyJwtDecoder without an exp claim', () {
    final String token = _token({'sub': 'user'});

    test('is not expired (exp is optional, RFC 7519)', () {
      expect(MyJwtDecoder.isExpired(token), isFalse);
    });

    test('has no expiration date or remaining time', () {
      expect(MyJwtDecoder.getExpirationDate(token), isNull);
      expect(MyJwtDecoder.getRemainingTime(token), isNull);
    });

    test('an explicit null exp counts as absent', () {
      expect(MyJwtDecoder.isExpired(_token({'exp': null})), isFalse);
    });

    test('getTokenTime is null without an iat claim', () {
      expect(MyJwtDecoder.getTokenTime(token), isNull);
    });

    test('a non-numeric exp is rejected rather than read as epoch', () {
      final String bad = _token({'exp': 'soon'});
      expect(() => MyJwtDecoder.isExpired(bad), throwsFormatException);
      expect(() => MyJwtDecoder.getExpirationDate(bad), throwsFormatException);
      expect(() => MyJwtDecoder.getRemainingTime(bad), throwsFormatException);
    });

    test('a token is expired at the exp instant', () {
      final int exp = _epochSeconds(DateTime.now());
      expect(MyJwtDecoder.isExpired(_token({'exp': exp})), isTrue);
    });
  });

  group('MyNetworkResponseDecoder', () {
    test('does not clash with dio ResponseDecoder', () {
      int decodeInt(Object? raw) => raw! as int;
      String decodeBody(List<int> bytes, RequestOptions o, ResponseBody b) =>
          '';
      final MyNetworkResponseDecoder<int> ours = decodeInt;
      final ResponseDecoder dios = decodeBody;
      expect(ours(3), 3);
      expect(dios, isNotNull);
    });
  });

  group('MyRetryPolicy.maxAttempts', () {
    test('below 1 is rejected', () {
      for (final int attempts in <int>[0, -1]) {
        expect(
          () => MyRetryPolicy(maxAttempts: attempts),
          throwsA(isA<AssertionError>()),
        );
        expect(
          () => MyRetryPolicy.standard.copyWith(maxAttempts: attempts),
          throwsA(isA<AssertionError>()),
        );
      }
    });

    test('1 sends exactly once', () async {
      final (:client, :adapter) = makeClient(
        (_, _) => jsonBody({}, status: 500),
        retryPolicy: fastRetry.copyWith(maxAttempts: 1),
      );
      await expectLater(
        client.send(const MyNetworkRequest(path: '/x'), decoder: asMap),
        throwsA(isA<MyServerNetworkException>()),
      );
      expect(adapter.requests, hasLength(1));
    });
  });
}
