# nexa_core

Pure Dart building blocks: null-safe extensions for strings, numbers, dates,
iterables and maps, plus utilities (debouncing, retries, caching, IDs,
relative time) and a file model that works on every platform. No Flutter
dependency, so it runs on the server, in CLIs and on the web.

Part of the [nexa](https://pub.dev/packages/nexa) family.

## Install

```sh
dart pub add nexa_core
```

## Usage

```dart
import 'package:nexa_core/nexa_core.dart';

'ada@example.com'.isEmail; // true
1234.toWords(); // one thousand two hundred thirty-four
orders.sumBy((o) => o.total);
orders.groupBy((o) => o.customer, transform: (o) => o.total);

MyTimeAgo.format(postedAt); // about 3 hours ago (31 locales)

final debouncer = MyDebouncer(const Duration(milliseconds: 300));
debouncer.run(() => search(query)); // only the last call within 300 ms runs

MyGuid.uuid(); // RFC 4122 version 4 UUID
MyGuid.ulid(); // sortable 26-character ID
```

Smaller libraries are available when you only need one area:
`package:nexa_core/string.dart`, `number.dart`, `date.dart`, `duration.dart`,
`iterable.dart` and `map.dart`.

### Highlights

- **Extensions** for `String?`, `num`, `DateTime`, `Duration`, `Iterable`,
  `List` and `Map`: validation (`isEmail`, `isUrl`, `isStrongPassword`, …),
  conversion (`toWords`, `ordinal`, `asFraction`, `timeAgo`, …), and Kotlin-
  style collection helpers (`sumBy`, `groupBy`, `distinctBy`, `chunks`,
  `joinToString`, …).
- **`Either<L, R>`** for results without exceptions.
- **Utilities:** `MyDebouncer`, `MyThrottler`, `MyCancelableRetry`,
  `MyCache`, `MyTimer.runWithTimeout`, `MyGuid`, `MyTimeAgo`, `MyFaker` for test
  data, and a `logger`.
- **`MyPickedFile`**: one file interface for `dart:io` paths, web `blob:`
  URLs and bytes in memory.

See [example/main.dart](example/main.dart) for a runnable tour.

## License

MIT. See [LICENSE](LICENSE).
