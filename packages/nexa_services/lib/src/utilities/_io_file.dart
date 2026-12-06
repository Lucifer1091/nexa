// Internal: not exported from package:nexa_services.
// ignore_for_file: public_member_api_docs

import 'dart:io';

/// Returns the path of [source] when it is a `dart:io` [File], else null.
///
/// Selected with `if (dart.library.io)` over `_io_file_stub.dart`, so that
/// libraries accepting a `File` don't import `dart:io` themselves.
String? ioFilePath(Object? source) => source is File ? source.path : null;
