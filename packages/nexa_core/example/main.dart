// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:typed_data';

import 'package:nexa_core/nexa_core.dart';

Future<void> main() async {
  // String extensions: validation and conversion, all null-safe.
  print('ada@example.com'.isEmail); // true
  print('hello world'.capitalize); // Hello world
  print(1234.toWords()); // one thousand two hundred thirty-four

  // Iterable extensions.
  final orders = [
    (customer: 'ada', total: 30),
    (customer: 'bob', total: 12),
    (customer: 'ada', total: 8),
  ];
  print(orders.sumBy((o) => o.total)); // 50
  print(orders.groupBy((o) => o.customer, transform: (o) => o.total));
  // {ada: [30, 8], bob: [12]}

  // Relative time, in 31 locales.
  final posted = DateTime(2026, 12, 5, 9);
  print(
    MyTimeAgo.format(posted, clock: DateTime(2026, 12, 5, 12)),
  ); // about 3 hours ago

  // Either: a value or an error, without exceptions.
  Either<String, int> parse(String input) {
    final value = int.tryParse(input);
    return value == null ? Left('not a number: $input') : Right(value);
  }

  print(parse('42').fold((error) => error, (value) => 'got $value'));

  // MyDebouncer: run an action once input settles.
  final debouncer = MyDebouncer(const Duration(milliseconds: 50));
  for (final query in ['n', 'ne', 'nex', 'nexa']) {
    unawaitedSearch(debouncer, query);
  }
  await Future<void>.delayed(const Duration(milliseconds: 100));

  // MyPickedFile: one file model for native platforms and the web.
  final file = MyPickedFile.fromData(
    Uint8List.fromList(utf8.encode('hello')),
    name: 'hello.txt',
    mimeType: 'text/plain',
  );
  print('${file.name}: ${await file.readAsString()}'); // hello.txt: hello

  print(MyGuid.uuid()); // a random RFC 4122 v4 UUID
}

void unawaitedSearch(MyDebouncer debouncer, String query) {
  // Only the last call within 50 ms runs.
  debouncer.run(() => print('search "$query"')).ignore();
}
