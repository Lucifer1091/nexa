import 'dart:math';

import '../constants/types.dart';
import './guid.dart';

/// Generates fake data such as names, emails and placeholder text, for tests
/// and prototypes.
///
/// The data is safe to use with real services: emails use the reserved
/// `example.com`, `example.org` and `example.net` domains (RFC 2606), and
/// phone numbers use the `555-0100` to `555-0199` range set aside for
/// fiction.
///
/// ```dart
/// MyFaker.random = Random(42); // repeatable output
/// final users = MyFaker.users(count: 10);
/// final body = MyFaker.paragraph();
/// ```
abstract final class MyFaker {
  /// The random source for every generator. Set it to a seeded [Random] for
  /// repeatable output.
  ///
  /// ```dart
  /// MyFaker.random = Random(42);
  /// ```
  static Random random = Random();

  static const List<String> _lorem = [
    'Lorem',
    'ipsum',
    'dolor',
    'sit',
    'amet,',
    'consectetur',
    'adipiscing',
    'elit,',
    'sed',
    'do',
    'eiusmod',
    'tempor',
    'incididunt',
    'ut',
    'labore',
    'et',
    'dolore',
    'magna',
    'aliqua.',
    'Ut',
    'enim',
    'ad',
    'minim',
    'veniam,',
    'quis',
    'nostrud',
    'exercitation',
    'ullamco',
    'laboris',
    'nisi',
    'ut',
    'aliquip',
    'ex',
    'ea',
    'commodo',
    'consequat.',
    'Duis',
    'aute',
    'irure',
    'dolor',
    'in',
    'reprehenderit',
    'in',
    'voluptate',
    'velit',
    'esse',
    'cillum',
    'dolore',
    'eu',
    'fugiat',
    'nulla',
    'pariatur.',
    'Excepteur',
    'sint',
    'occaecat',
    'cupidatat',
    'non',
    'proident,',
    'sunt',
    'in',
    'culpa',
    'qui',
    'officia',
    'deserunt',
    'mollit',
    'anim',
    'id',
    'est',
    'laborum.',
  ];

  /// [_lorem] in lower case without punctuation, for [sentence].
  static final List<String> _plainLorem = [
    for (final word in _lorem)
      word.replaceAll(RegExp('[,.]'), '').toLowerCase(),
  ];

  // Each name has an ASCII spelling for emails. The mix includes accents,
  // non-Latin scripts and long names, which show layout and font problems.
  static const List<(String, String)> _firstNames = [
    ('John', 'john'),
    ('Jane', 'jane'),
    ('Michael', 'michael'),
    ('Emily', 'emily'),
    ('David', 'david'),
    ('Sarah', 'sarah'),
    ('José', 'jose'),
    ('Zoë', 'zoe'),
    ('Chloé', 'chloe'),
    ('Søren', 'soren'),
    ('Aiko', 'aiko'),
    ('Priya', 'priya'),
    ('Oluwaseun', 'oluwaseun'),
    ('Mohammed', 'mohammed'),
    ('Wei', 'wei'),
    ('Анна', 'anna'),
    ('محمد', 'muhammad'),
    ('美咲', 'misaki'),
    ('Bartholomew', 'bartholomew'),
    ('Maximiliana', 'maximiliana'),
  ];

  static const List<(String, String)> _lastNames = [
    ('Smith', 'smith'),
    ('Johnson', 'johnson'),
    ('Williams', 'williams'),
    ('Brown', 'brown'),
    ('Jones', 'jones'),
    ('García', 'garcia'),
    ('Müller', 'muller'),
    ('Nguyen', 'nguyen'),
    ('Kowalski', 'kowalski'),
    ('Okafor', 'okafor'),
    ('Tanaka', 'tanaka'),
    ('Patel', 'patel'),
    ('Иванова', 'ivanova'),
    ('李', 'li'),
    ('O’Connor', 'oconnor'),
    ('Wolfeschlegelsteinhausen', 'wolfeschlegelsteinhausen'),
  ];

  static const List<String> _emailDomains = [
    'example.com',
    'example.org',
    'example.net',
  ];

  static const List<String> _streets = [
    'Main St',
    'Oak Ave',
    'Cedar Dr',
    'Pine Rd',
    'Elm St',
    'Maple Ln',
  ];

  // Matching city, state and zip code.
  static const List<(String, String, String)> _places = [
    ('New York', 'NY', '10001'),
    ('Los Angeles', 'CA', '90001'),
    ('Chicago', 'IL', '60601'),
    ('Houston', 'TX', '77001'),
    ('Phoenix', 'AZ', '85001'),
    ('Seattle', 'WA', '98101'),
    ('Denver', 'CO', '80202'),
    ('Boston', 'MA', '02108'),
  ];

  static T _pick<T>(List<T> items) => items[random.nextInt(items.length)];

  /// Returns [words] words of Lorem Ipsum, always starting with
  /// "Lorem ipsum dolor", or `''` when [words] is 0 or less.
  static String loremIpsum({int words = 50}) =>
      [for (var i = 0; i < words; i++) _lorem[i % _lorem.length]].join(' ');

  /// Returns a sentence of random Lorem Ipsum words, capitalised and ending
  /// with a full stop. [words] defaults to a random count from 6 to 12.
  static String sentence({int? words}) {
    final count = words ?? 6 + random.nextInt(7);
    if (count <= 0) return '';
    final text = [for (var i = 0; i < count; i++) _pick(_plainLorem)].join(' ');
    return '${text[0].toUpperCase()}${text.substring(1)}.';
  }

  /// Returns a paragraph of random [sentence]s. [sentences] defaults to a
  /// random count from 3 to 6.
  static String paragraph({int? sentences}) => [
    for (var i = 0; i < (sentences ?? 3 + random.nextInt(4)); i++) sentence(),
  ].join(' ');

  /// Returns a random full name, such as `Jane Smith` or `José García`.
  static String name() => _person().name;

  /// Returns a random email address on a reserved example domain, such as
  /// `jane.smith42@example.com`.
  ///
  /// With [name], the user part is built from its ASCII letters and digits,
  /// falling back to `user` when there are none.
  static String email({String? name}) {
    final String user;
    if (name == null) {
      user = _person().emailUser;
    } else {
      final parts = name
          .toLowerCase()
          .split(RegExp(r'\s+'))
          .map((p) => p.replaceAll(RegExp('[^a-z0-9]'), ''))
          .where((p) => p.isNotEmpty);
      user = parts.isEmpty ? 'user' : parts.join('.');
    }
    return _emailFor(user);
  }

  /// Returns a random fictional US phone number in the `NXX-555-01XX`
  /// format, such as `415-555-0123`.
  static String phoneNumber() {
    final area =
        '${2 + random.nextInt(8)}${random.nextInt(10)}'
        '${random.nextInt(10)}';
    return '$area-555-01${random.nextInt(100).toString().padLeft(2, '0')}';
  }

  /// Returns a random US address whose city, state and zip code match, such
  /// as `742 Elm St, Chicago, IL 60601`.
  static String address() {
    final (city, state, zip) = _pick(_places);
    return '${1 + random.nextInt(9999)} ${_pick(_streets)}, $city, $state $zip';
  }

  /// Returns a random placeholder image URL from picsum.photos. The same
  /// [seed] always gives the same picture; by default it is random.
  static String imageUrl({int width = 300, int height = 300, String? seed}) =>
      'https://picsum.photos/seed/${seed ?? MyGuid.uuid(random: random)}/$width/$height';

  /// Returns a random user aged [minAge] to [maxAge], as a [Json] map with
  /// `id`, `name`, `image`, `age`, `birthday`, `email`, `phone` and
  /// `address`.
  ///
  /// `id` is a UUID built from [random], so a seeded [random] repeats every
  /// field. `birthday` is an ISO `yyyy-MM-dd` date that gives `age` as of
  /// today, so it changes with the current date.
  ///
  /// Throws an [ArgumentError] when [minAge] is greater than [maxAge].
  static Json user({int minAge = 18, int maxAge = 65}) {
    if (minAge > maxAge) {
      throw ArgumentError('minAge ($minAge) must not exceed maxAge ($maxAge)');
    }
    final person = _person();
    final id = MyGuid.uuid(random: random);
    final age = minAge + random.nextInt(maxAge - minAge + 1);
    return {
      'id': id,
      'name': person.name,
      'image': imageUrl(seed: id),
      'age': age,
      'birthday': _birthday(age),
      'email': _emailFor(person.emailUser),
      'phone': phoneNumber(),
      'address': address(),
    };
  }

  /// Returns [count] random [user]s.
  static List<Json> users({int count = 5, int minAge = 18, int maxAge = 65}) =>
      List.generate(count, (_) => user(minAge: minAge, maxAge: maxAge));

  static ({String name, String emailUser}) _person() {
    final (first, firstAscii) = _pick(_firstNames);
    final (last, lastAscii) = _pick(_lastNames);
    return (name: '$first $last', emailUser: '$firstAscii.$lastAscii');
  }

  /// Adds a number to [user], so emails rarely repeat.
  static String _emailFor(String user) =>
      '$user${random.nextInt(1000)}@${_pick(_emailDomains)}';

  static String _birthday(int age) {
    final today = DateTime.now();
    // Between exactly [age] years and one day short of [age] + 1 years ago.
    final date = DateTime(
      today.year - age,
      today.month,
      today.day - random.nextInt(365),
    );
    String two(int n) => n.toString().padLeft(2, '0');
    return '${date.year.toString().padLeft(4, '0')}-${two(date.month)}-'
        '${two(date.day)}';
  }
}
