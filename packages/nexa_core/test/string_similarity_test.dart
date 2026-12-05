import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

void main() {
  setUp(StringSimilarity.clearCache);

  group('levenshteinDistance', () {
    final cases = <(String, String), int>{
      ('kitten', 'sitting'): 3,
      ('flaw', 'lawn'): 2,
      ('abc', 'xabcx'): 2,
      ('xabcx', 'abc'): 2,
      ('same', 'same'): 0,
      ('', 'abc'): 3,
      ('abc', ''): 3,
      ('Hello', 'hello'): 0, // lower-cased by default
    };
    cases.forEach((pair, expected) {
      test('${pair.$1} -> ${pair.$2} = $expected', () {
        expect(
          StringSimilarity.levenshteinDistance(pair.$1, pair.$2),
          expected,
        );
        expect(pair.$1.levenshteinDistance(pair.$2), expected);
      });
    });

    test('respects toLowerCase: false', () {
      const config = StringSimilarityConfig(toLowerCase: false);
      expect('Hello'.levenshteinDistance('hello', config), 1);
    });
  });

  group('jaro / jaroWinkler', () {
    test('textbook values', () {
      expect(StringSimilarity.jaro('martha', 'marhta'), closeTo(0.9444, 1e-4));
      expect('martha'.jaroWinkler('marhta'), closeTo(0.9611, 1e-4));
      expect('dixon'.jaro('dicksonx'), closeTo(0.7667, 1e-4));
      expect('dixon'.jaroWinkler('dicksonx'), closeTo(0.8133, 1e-4));
      expect('dwayne'.jaro('duane'), closeTo(0.8222, 1e-4));
      expect('dwayne'.jaroWinkler('duane'), closeTo(0.84, 1e-4));
    });

    test('edge cases', () {
      expect('abc'.jaro('abc'), 1.0);
      expect(''.jaro(''), 1.0);
      expect('abc'.jaro(''), 0.0);
      expect('abc'.jaro('xyz'), 0.0);
      expect(''.jaroWinkler(''), 1.0);
      expect('abc'.jaroWinkler(''), 0.0);
      expect('a'.jaroWinkler('b'), 0.0);
    });

    test('winkler adds no boost below the 0.7 threshold', () {
      final jaro = 'abcdef'.jaro('azzzzf');
      expect(jaro, lessThan(0.7));
      expect('abcdef'.jaroWinkler('azzzzf'), jaro);
    });

    test('prefix scale is configurable', () {
      final none = 'martha'.jaroWinkler(
        'marhta',
        const StringSimilarityConfig(jaroPrefixScale: 0),
      );
      expect(none, closeTo('martha'.jaro('marhta'), 1e-12));
    });

    test('rejects a prefix scale above 0.25', () {
      expect(
        () => StringSimilarityConfig(jaroPrefixScale: 0.3),
        throwsA(isA<AssertionError>()),
      );
    });
  });

  group('diceCoefficient', () {
    test('textbook values', () {
      expect('night'.diceCoefficient('nacht'), closeTo(0.25, 1e-9));
      expect('abc'.diceCoefficient('abc'), 1.0);
      expect('abcd'.diceCoefficient('wxyz'), 0.0);
    });

    test('counts repeated bigrams', () {
      // 'aaaa' -> aa x3, 'aa' -> aa x1: 2 * 1 / (3 + 1)
      expect('aaaa'.diceCoefficient('aa'), closeTo(0.5, 1e-9));
    });

    test('edge cases', () {
      expect(''.diceCoefficient(''), 1.0);
      expect(''.diceCoefficient('a'), 0.0);
      expect('a'.diceCoefficient('b'), 0.0);
      expect('A'.diceCoefficient('a'), 1.0);
    });

    test('chunked bigrams for long strings give the same score', () {
      final a = 'the quick brown fox jumps over the lazy dog' * 3;
      final b = 'the quick brown cat jumps over the lazy fox' * 3;
      final normal = StringSimilarity.diceCoefficient(a, b);
      final chunked = StringSimilarity.diceCoefficient(
        a,
        b,
        const StringSimilarityConfig(chunkSize: 7, enableCache: false),
      );
      expect(chunked, closeTo(normal, 1e-12));
    });
  });

  group('cosine', () {
    test('ignores word order', () {
      expect('I love apples'.cosine('Apples I love'), closeTo(1, 1e-9));
    });

    test('scores partial overlap', () {
      expect('a b'.cosine('a c'), closeTo(0.5, 1e-9));
      expect('a a b'.cosine('a b b'), closeTo(0.8, 1e-9));
    });

    test('single words are compared as whole tokens', () {
      expect('hello'.cosine('hello'), 1.0);
      expect('hello'.cosine('help'), 0.0);
      expect('hello'.cosine('hello world'), closeTo(0.7071, 1e-4));
    });

    test('edge cases', () {
      expect(''.cosine(''), 1.0);
      expect('a b'.cosine(''), 0.0);
    });
  });

  group('soundex', () {
    final cases = {
      'Robert': 'R163',
      'Rupert': 'R163',
      'Rubin': 'R150',
      'Ashcraft': 'A261',
      'Pfister': 'P236',
      'Smith': 'S530',
      'Smyth': 'S530',
      'Lee': 'L000',
      'Tymczak': 'T522',
      'Honeyman': 'H555',
      "O'Hara": 'O600',
      '': '',
      '1234': '',
    };
    cases.forEach((input, expected) {
      test("'$input' -> '$expected'", () {
        expect(input.soundex(), expected);
        expect(StringSimilarity.soundex(input), expected);
      });
    });
  });

  group('normalization options', () {
    test('removeAccents', () {
      const config = StringSimilarityConfig(removeAccents: true);
      expect('café'.levenshteinDistance('cafe', config), 0);
      expect('café'.levenshteinDistance('cafe'), 1);
      expect(
        StringSimilarity.removeDiacriticsWithPackage('crème brûlée straße'),
        'creme brulee strasse',
      );
    });

    test('removeSpaces and removeSpecialChars', () {
      expect(
        'a b c'.levenshteinDistance(
          'abc',
          const StringSimilarityConfig(removeSpaces: true),
        ),
        0,
      );
      expect(
        'a-b!c'.levenshteinDistance(
          'abc',
          const StringSimilarityConfig(removeSpecialChars: true),
        ),
        0,
      );
    });

    test('trimWhitespace', () {
      expect('  abc  '.levenshteinDistance('abc'), 0);
      expect(
        ' abc'.levenshteinDistance(
          'abc',
          const StringSimilarityConfig(trimWhitespace: false),
        ),
        1,
      );
    });

    test('normalize: false compares raw input', () {
      expect(
        'ABC '.levenshteinDistance(
          'abc',
          const StringSimilarityConfig(normalize: false),
        ),
        4,
      );
    });

    test('pre- and post-processors run around normalization', () {
      final config = StringSimilarityConfig(
        preProcessor: (s) => s.replaceAll('0', 'o'),
        postProcessor: (s) => s.replaceAll('x', ''),
      );
      expect('F00x'.levenshteinDistance('foo', config), 0);
    });
  });

  group('compare', () {
    test('normalizes distances into 0..1 scores', () {
      expect(
        StringSimilarity.compare(
          'kitten',
          'sitting',
          SimilarityAlgorithm.levenshteinDistance,
        ),
        closeTo(1 - 3 / 7, 1e-9),
      );
      expect(
        StringSimilarity.compare(
          '',
          '',
          SimilarityAlgorithm.levenshteinDistance,
        ),
        1.0,
      );
    });

    test('soundex compares phonetic codes', () {
      expect(
        StringSimilarity.compare('Smith', 'Smyth', SimilarityAlgorithm.soundex),
        1.0,
      );
      expect(
        StringSimilarity.compare('Smith', 'Jones', SimilarityAlgorithm.soundex),
        0.0,
      );
      expect(
        StringSimilarity.compare('12', '34', SimilarityAlgorithm.soundex),
        1.0,
      );
      expect(
        StringSimilarity.compare('12', 'Al', SimilarityAlgorithm.soundex),
        0.0,
      );
    });

    test('every algorithm scores identical strings as 1', () {
      for (final algorithm in SimilarityAlgorithm.values) {
        expect(
          StringSimilarity.compare('Hello there', 'hello there', algorithm),
          1.0,
          reason: algorithm.name,
        );
      }
    });

    test('compareAsync matches compare', () async {
      expect(
        await StringSimilarity.compareAsync(
          'martha',
          'marhta',
          SimilarityAlgorithm.jaroWinkler,
        ),
        StringSimilarity.compare(
          'martha',
          'marhta',
          SimilarityAlgorithm.jaroWinkler,
        ),
      );
    });
  });

  group('compareWithDetails / generateReport', () {
    test('levenshtein metadata', () {
      final result = StringSimilarity.compareWithDetails(
        'Kitten',
        'sitting',
        SimilarityAlgorithm.levenshteinDistance,
      );
      expect(result.score, closeTo(1 - 3 / 7, 1e-9));
      expect(result.firstString, 'Kitten');
      expect(result.normalizedFirst, 'kitten');
      expect(result.normalizedSecond, 'sitting');
      expect(result.metadata, {'levenshteinDistance': 3, 'maxLength': 7});
    });

    test('soundex metadata', () {
      final result = StringSimilarity.compareWithDetails(
        'Robert',
        'Rupert',
        SimilarityAlgorithm.soundex,
      );
      expect(result.metadata, {
        'firstSoundex': 'R163',
        'secondSoundex': 'R163',
      });
    });

    test('other algorithms have no metadata', () {
      final result = StringSimilarity.compareWithDetails(
        'a',
        'a',
        SimilarityAlgorithm.cosine,
      );
      expect(result.metadata, isEmpty);
    });

    test('report contains the details', () {
      final report = StringSimilarity.generateReport(
        'Robert',
        'Rupert',
        SimilarityAlgorithm.soundex,
      );
      expect(report, contains('Similarity Score: 1.000'));
      expect(report, contains('First String: Robert'));
      expect(report, contains('Algorithm: SimilarityAlgorithm.soundex'));
      expect(report, contains('Normalized First: robert'));
      expect(report, contains('firstSoundex: R163'));
    });

    test('report omits empty sections', () {
      const result = SimilarityResult(
        score: 0.5,
        firstString: 'a',
        secondString: 'b',
        algorithm: SimilarityAlgorithm.jaro,
      );
      final report = result.toReport();
      expect(report, contains('Similarity Score: 0.500'));
      expect(report, isNot(contains('Normalized')));
      expect(report, isNot(contains('Additional Details')));
    });
  });

  group('batch and search helpers', () {
    const candidates = ['apple', 'apply', 'banana', 'grape'];

    test('compareBatch sequential and chunked give the same results', () {
      final pairs = [
        ['kitten', 'sitting'],
        ['abc', 'abc'],
        ['abc', 'xyz'],
      ];
      final sequential = StringSimilarity.compareBatch(
        pairs,
        SimilarityAlgorithm.levenshteinDistance,
      );
      expect(sequential, [closeTo(1 - 3 / 7, 1e-9), 1.0, 0.0]);
      expect(
        StringSimilarity.compareBatch(
          pairs,
          SimilarityAlgorithm.levenshteinDistance,
          parallel: true,
          config: const StringSimilarityConfig(chunkSize: 2),
        ),
        sequential,
      );
    });

    test('compareBatch rejects malformed pairs', () {
      for (final parallel in [false, true]) {
        expect(
          () => StringSimilarity.compareBatch(
            [
              ['only one'],
            ],
            SimilarityAlgorithm.jaro,
            parallel: parallel,
          ),
          throwsA(
            isA<StringSimilarityError>().having(
              (e) => e.toString(),
              'toString',
              startsWith('StringSimilarityError: '),
            ),
          ),
        );
      }
    });

    test('findMatches filters by threshold', () {
      expect(
        StringSimilarity.findMatches(
          'appel',
          candidates,
          SimilarityAlgorithm.jaroWinkler,
          threshold: 0.85,
        ),
        ['apple', 'apply'],
      );
    });

    test('findBestMatch returns the closest candidate', () {
      final best = StringSimilarity.findBestMatch(
        'aple',
        candidates,
        SimilarityAlgorithm.levenshteinDistance,
      );
      expect(best!.key, 'apple');
      expect(best.value, closeTo(0.8, 1e-9));
      expect(
        StringSimilarity.findBestMatch(
          'aple',
          const [],
          SimilarityAlgorithm.jaro,
        ),
        isNull,
      );
      expect(
        StringSimilarity.findBestMatch(
          'zzz',
          candidates,
          SimilarityAlgorithm.jaro,
          threshold: 0.9,
        ),
        isNull,
      );
    });

    test('rankByRelevance sorts by descending score', () {
      final ranked = 'apple'.rankByRelevance(
        candidates,
        SimilarityAlgorithm.levenshteinDistance,
        threshold: 0.5,
      );
      expect(ranked.map((e) => e.key), ['apple', 'apply']);
      expect(ranked.first.value, 1.0);
    });

    test('mostSimilarTo', () {
      expect(
        'banan'.mostSimilarTo(candidates, SimilarityAlgorithm.jaro),
        'banana',
      );
      expect(
        'qqq'.mostSimilarTo(
          candidates,
          SimilarityAlgorithm.jaro,
          threshold: 0.5,
        ),
        isNull,
      );
    });
  });

  group('caching', () {
    test('caches are created on use and can be cleared', () {
      'hello'.diceCoefficient('hallo');
      'hello'.diceCoefficient('hallo');
      var stats = StringSimilarity.getCacheStats();
      expect(stats['bigramCacheEnabled'], isTrue);
      expect(stats['bigramCacheSize'], greaterThan(0));
      expect(stats['normalizationCacheEnabled'], isTrue);
      expect(stats['normalizationCacheSize'], greaterThan(0));

      StringSimilarity.clearCache();
      stats = StringSimilarity.getCacheStats();
      expect(stats['bigramCacheSize'], 0);
      expect(stats['normalizationCacheSize'], 0);
    });

    test('cached and uncached results agree', () {
      final cached = 'night'.diceCoefficient('nacht');
      final again = 'night'.diceCoefficient('nacht');
      final uncached = 'night'.diceCoefficient(
        'nacht',
        const StringSimilarityConfig(enableCache: false),
      );
      expect(again, cached);
      expect(uncached, cached);
    });

    test('a new capacity recreates the caches', () {
      const config = StringSimilarityConfig(
        bigramCacheCapacity: 1,
        normalizationCacheCapacity: 1,
      );
      'abc'.diceCoefficient('abd', config);
      'abc'.diceCoefficient('abd', config);
      final stats = StringSimilarity.getCacheStats();
      expect(stats['bigramCacheSize'], 1);
      expect(stats['normalizationCacheSize'], 1);
    });
  });

  group('LRUCache', () {
    test('evicts the least recently used entry', () {
      final cache = LRUCache<String, int>(2)
        ..put('a', 1)
        ..put('b', 2);
      expect(cache.get('a'), 1); // 'a' is now most recent
      cache.put('c', 3);
      expect(cache.containsKey('b'), isFalse);
      expect(cache.containsKey('a'), isTrue);
      expect(cache.get('c'), 3);
      expect(cache.size, 2);
    });

    test('put updates existing keys without evicting', () {
      final cache = LRUCache<String, int>(2)
        ..put('a', 1)
        ..put('b', 2)
        ..put('a', 10);
      expect(cache.size, 2);
      expect(cache.get('a'), 10);
      expect(cache.get('b'), 2);
    });

    test('get returns null for missing keys and clear empties', () {
      final cache = LRUCache<String, int>(1)..put('a', 1);
      expect(cache.get('z'), isNull);
      cache.clear();
      expect(cache.size, 0);
    });

    test('rejects non-positive capacity', () {
      expect(
        () => LRUCache<String, int>(0),
        throwsA(isA<InvalidConfigurationError>()),
      );
    });
  });

  group('configuration', () {
    test('defaults', () {
      const config = StringSimilarityConfig();
      expect(config.normalize, isTrue);
      expect(config.toLowerCase, isTrue);
      expect(config.trimWhitespace, isTrue);
      expect(config.removeSpaces, isFalse);
      expect(config.enableCache, isTrue);
      expect(config.jaroPrefixScale, 0.1);
      expect(config.chunkSize, 5000);
    });

    test('copyWith replaces only the given fields', () {
      String pre(String s) => s;
      String post(String s) => s;
      final copy = const StringSimilarityConfig().copyWith(
        normalize: false,
        removeSpaces: true,
        toLowerCase: false,
        removeSpecialChars: true,
        removeAccents: true,
        trimWhitespace: false,
        locale: 'el',
        enableCache: false,
        cacheCapacity: 1,
        bigramCacheCapacity: 2,
        normalizationCacheCapacity: 3,
        jaroPrefixScale: 0.2,
        preProcessor: pre,
        postProcessor: post,
        chunkSize: 10,
      );
      expect(copy.normalize, isFalse);
      expect(copy.removeSpaces, isTrue);
      expect(copy.toLowerCase, isFalse);
      expect(copy.removeSpecialChars, isTrue);
      expect(copy.removeAccents, isTrue);
      expect(copy.trimWhitespace, isFalse);
      expect(copy.locale, 'el');
      expect(copy.enableCache, isFalse);
      expect(copy.cacheCapacity, 1);
      expect(copy.bigramCacheCapacity, 2);
      expect(copy.normalizationCacheCapacity, 3);
      expect(copy.jaroPrefixScale, 0.2);
      expect(copy.preProcessor, same(pre));
      expect(copy.postProcessor, same(post));
      expect(copy.chunkSize, 10);

      final unchanged = copy.copyWith();
      expect(unchanged.locale, 'el');
      expect(unchanged.chunkSize, 10);
    });

    test('builder sets every field', () {
      String pre(String s) => s;
      String post(String s) => s;
      final config = StringSimilarityConfig.builder
          .setNormalize(false)
          .setRemoveSpaces(true)
          .setToLowerCase(false)
          .setRemoveSpecialChars(true)
          .setRemoveAccents(true)
          .setTrimWhitespace(false)
          .setLocale('de')
          .setEnableCache(false)
          .setCacheCapacity(5)
          .setBigramCacheCapacity(6)
          .setNormalizationCacheCapacity(7)
          .setJaroPrefixScale(0.25)
          .setChunkSize(8)
          .setPreProcessor(pre)
          .setPostProcessor(post)
          .build();
      expect(config.normalize, isFalse);
      expect(config.removeSpaces, isTrue);
      expect(config.toLowerCase, isFalse);
      expect(config.removeSpecialChars, isTrue);
      expect(config.removeAccents, isTrue);
      expect(config.trimWhitespace, isFalse);
      expect(config.locale, 'de');
      expect(config.enableCache, isFalse);
      expect(config.cacheCapacity, 5);
      expect(config.bigramCacheCapacity, 6);
      expect(config.normalizationCacheCapacity, 7);
      expect(config.jaroPrefixScale, 0.25);
      expect(config.chunkSize, 8);
      expect(config.preProcessor, same(pre));
      expect(config.postProcessor, same(post));
    });

    test('setCacheCapacity sets all capacities', () {
      final config = StringSimilarityConfig.builder.setCacheCapacity(9).build();
      expect(config.cacheCapacity, 9);
      expect(config.bigramCacheCapacity, 9);
      expect(config.normalizationCacheCapacity, 9);
    });
  });
}
