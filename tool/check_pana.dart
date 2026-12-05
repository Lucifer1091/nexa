// Scores each package with pana (the pub.dev scoring tool) and fails if one
// scores below the minimum.
//
//   dart pub global activate pana
//   dart run tool/check_pana.dart [--min 150] [packages/nexa_core ...]
//
// pana resolves dependencies from pub.dev and ignores dependency overrides,
// so a package is skipped while one of the nexa packages it depends on is
// not published yet.
import 'dart:convert';
import 'dart:io';

Future<void> main(List<String> arguments) async {
  var minimum = 150;
  final packages = <String>[];
  for (var i = 0; i < arguments.length; i++) {
    if (arguments[i] == '--min') {
      minimum = int.parse(arguments[++i]);
    } else {
      packages.add(arguments[i]);
    }
  }
  if (packages.isEmpty) {
    packages.addAll(
      Directory('packages')
          .listSync()
          .whereType<Directory>()
          .where((dir) => File('${dir.path}/pubspec.yaml').existsSync())
          .map((dir) => dir.path)
          .toList()
        ..sort(),
    );
  }

  final published = <String, bool>{};
  final failures = <String>[];
  for (final package in packages) {
    final pubspec = File('$package/pubspec.yaml').readAsStringSync();
    final unpublished = <String>[];
    for (final name in _nexaDependencies(pubspec)) {
      if (!(published[name] ??= await _isPublished(name))) {
        unpublished.add(name);
      }
    }
    if (unpublished.isNotEmpty) {
      stdout.writeln(
        'SKIP $package: ${unpublished.join(', ')} not on pub.dev yet.',
      );
      continue;
    }

    final result = await Process.run(Platform.resolvedExecutable, [
      'pub',
      'global',
      'run',
      'pana',
      '--json',
      '--no-warning',
      package,
    ]);
    final Map<String, Object?> report;
    try {
      report = jsonDecode(result.stdout as String) as Map<String, Object?>;
    } on FormatException {
      stderr
        ..writeln('pana failed on $package:')
        ..writeln(result.stderr);
      failures.add(package);
      continue;
    }
    final scores = report['scores']! as Map<String, Object?>;
    final granted = scores['grantedPoints']! as int;
    final max = scores['maxPoints']! as int;
    final ok = granted >= minimum;
    stdout.writeln('${ok ? 'PASS' : 'FAIL'} $package: $granted/$max');
    if (!ok) {
      failures.add(package);
      _printLostPoints(report);
    }
  }

  if (failures.isNotEmpty) {
    stderr.writeln('Below $minimum points (or pana failed): $failures');
    exitCode = 1;
  }
}

/// The nexa packages listed under `dependencies:` (not dev_dependencies).
Iterable<String> _nexaDependencies(String pubspec) sync* {
  var inDependencies = false;
  for (final line in const LineSplitter().convert(pubspec)) {
    if (!line.startsWith(' ') && line.trim().isNotEmpty) {
      inDependencies = line.startsWith('dependencies:');
      continue;
    }
    final match = RegExp(r'^  (nexa(?:_\w+)?):').firstMatch(line);
    if (inDependencies && match != null) yield match.group(1)!;
  }
}

Future<bool> _isPublished(String name) async {
  final client = HttpClient();
  try {
    final request = await client.getUrl(
      Uri.https('pub.dev', '/api/packages/$name'),
    );
    final response = await request.close();
    await response.drain<void>();
    return response.statusCode == 200;
  } finally {
    client.close();
  }
}

void _printLostPoints(Map<String, Object?> report) {
  final sections =
      (report['report']! as Map<String, Object?>)['sections']! as List<Object?>;
  for (final section in sections.cast<Map<String, Object?>>()) {
    if (section['grantedPoints'] != section['maxPoints']) {
      stdout
        ..writeln('--- ${section['title']}')
        ..writeln(section['summary']);
    }
  }
}
