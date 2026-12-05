// Writes packages/*/analysis_options.yaml from
// tool/package_analysis_options.yaml. With --check, writes nothing and exits
// 1 if a copy is out of date.
//
// Each package keeps its own copy because pana analyzes a package on its
// own, so an `include:` of a file outside the package would be lost.
import 'dart:io';

const _header =
    '# Generated from tool/package_analysis_options.yaml by\n'
    '# tool/sync_analysis_options.dart. Do not edit by hand.\n';

void main(List<String> arguments) {
  final check = arguments.contains('--check');
  final template = File('tool/package_analysis_options.yaml')
      .readAsLinesSync()
      .skipWhile((line) => line.startsWith('#'))
      .join('\n');

  final packages =
      Directory('packages').listSync().whereType<Directory>().toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  final stale = <String>[];
  for (final package in packages) {
    final pubspec = File('${package.path}/pubspec.yaml');
    if (!pubspec.existsSync()) continue;
    final usesFlutter = RegExp(
      r'^\s+flutter:\s*\n\s+sdk:\s*flutter',
      multiLine: true,
    ).hasMatch(pubspec.readAsStringSync());
    final include = usesFlutter
        ? 'package:flutter_lints/flutter.yaml'
        : 'package:lints/recommended.yaml';
    final expected = '$_header${template.replaceAll('{{include}}', include)}\n';

    final file = File('${package.path}/analysis_options.yaml');
    if (file.existsSync() && file.readAsStringSync() == expected) continue;
    stale.add(file.path);
    if (!check) file.writeAsStringSync(expected);
  }

  if (stale.isEmpty) {
    stdout.writeln('All package analysis_options.yaml files are in sync.');
  } else if (check) {
    stderr.writeln(
      'Out of date (run dart run tool/sync_analysis_options.dart):\n'
      '${stale.map((path) => '  $path').join('\n')}',
    );
    exitCode = 1;
  } else {
    stdout.writeln('Updated:\n${stale.map((path) => '  $path').join('\n')}');
  }
}
