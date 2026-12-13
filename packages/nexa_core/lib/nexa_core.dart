/// Pure Dart building blocks for the nexa family: extensions, utilities,
/// data types, timeago and a file model that works on every platform.
///
/// This library has no Flutter dependency, so it can be used in Dart servers,
/// CLIs and isolates as well as in Flutter apps.
///
/// Part of the [nexa](https://github.com/Lucifer1091/nexa) package family.
library;

export 'src/constants/regex.dart';
export 'src/constants/types.dart';
export 'src/data_types/either.dart';
export 'src/data_types/stack.dart';
export 'src/extensions/date/index.dart';
export 'src/extensions/generic/index.dart';
export 'src/extensions/iterable/index.dart';
export 'src/extensions/map.dart';
export 'src/extensions/misc/bool.dart';
export 'src/extensions/misc/duration.dart';
export 'src/extensions/misc/file.dart';
export 'src/extensions/num/index.dart';
export 'src/extensions/string/index.dart';
export 'src/models/picked_file.dart' show MyPickedFile;
export 'src/utilities/cache.dart';
export 'src/utilities/cancelable_retry.dart';
export 'src/utilities/debouncer.dart';
export 'src/utilities/faker.dart';
export 'src/utilities/guid.dart';
export 'src/utilities/logger.dart';
export 'src/utilities/run_catching.dart';
export 'src/utilities/stopwatch.dart';
export 'src/utilities/timeago/index.dart';
