// Checks that each nexa package only depends on the layers below it.
//
//   nexa_core      pure Dart
//   nexa_network   pure Dart   -> nexa_core
//   nexa_theme     Flutter     -> nexa_core
//   nexa_ui        Flutter     -> nexa_core, nexa_theme
//   nexa_services  Flutter     -> nexa_core, nexa_theme, nexa_ui
//   nexa           umbrella    -> all of the above
//
// It also rejects deprecated libraries (dart:html, dart:js, dart:js_util, and
// package:flutter/material.dart and cupertino.dart since Flutter 3.47).
//
// Usage: dart run tool/check_layers.dart [workspace root]
//
// It checks the pubspec dependencies and every import, export and part URI
// (including conditional ones) in lib/, test/ and example/ of each package.
// It uses only dart:io so it runs before `pub get` and needs no dependencies.
import 'dart:io';

/// Allowed nexa dependencies for each package.
const _layers = <String, Set<String>>{
  'nexa_core': {},
  'nexa_network': {'nexa_core'},
  'nexa_theme': {'nexa_core'},
  'nexa_ui': {'nexa_core', 'nexa_theme'},
  'nexa_services': {'nexa_core', 'nexa_theme', 'nexa_ui'},
  'nexa': {
    'nexa_core',
    'nexa_network',
    'nexa_theme',
    'nexa_ui',
    'nexa_services',
  },
};

/// Packages that must run on the plain Dart VM, without Flutter.
const _pureDart = {'nexa_core', 'nexa_network'};

/// URIs that pure-Dart packages may not use.
final _flutterUri = RegExp(r'^(package:flutter(_\w+)?/|dart:ui$)');

/// Deprecated libraries and their replacements.
const _replacedUris = {
  'dart:html': 'package:web and dart:js_interop',
  'dart:js': 'dart:js_interop',
  'dart:js_util': 'dart:js_interop',
  // Deprecated since Flutter 3.47; the design libraries moved to packages.
  'package:flutter/material.dart': 'package:material_ui/material_ui.dart',
  'package:flutter/cupertino.dart': 'package:cupertino_ui/cupertino_ui.dart',
};

final _directive = RegExp(
  r'^[ \t]*(?:import|export|part)\b([^;]*);',
  multiLine: true,
);
final _quoted = RegExp('[\'"]([^\'"]+)[\'"]');
final _nexaPackage = RegExp(r'^package:(nexa(?:_\w+)?)/(.*)$');

void main(List<String> arguments) {
  final root = Directory(arguments.isEmpty ? '.' : arguments.first);
  final packagesDir = Directory('${root.path}/packages');
  if (!packagesDir.existsSync()) {
    stderr.writeln('No packages/ folder under ${root.absolute.path}.');
    exitCode = 2;
    return;
  }

  final errors = <String>[];
  final packages =
      packagesDir
          .listSync()
          .whereType<Directory>()
          .where((dir) => File('${dir.path}/pubspec.yaml').existsSync())
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  for (final dir in packages) {
    final name = _packageName(File('${dir.path}/pubspec.yaml'));
    final allowed = _layers[name];
    if (allowed == null) {
      errors.add(
        'packages/${_basename(dir)}: package "$name" has no layer rule. '
        'Add it to _layers in tool/check_layers.dart.',
      );
      continue;
    }
    errors
      ..addAll(_checkPubspec(dir, name, allowed))
      ..addAll(_checkSources(dir, name, allowed));
  }

  if (errors.isEmpty) {
    stdout.writeln('Layering is correct in ${packages.length} packages.');
    return;
  }
  stderr
    ..writeln('Layering violations:')
    ..writeAll(errors.map((error) => '  $error'), '\n')
    ..writeln();
  exitCode = 1;
}

Iterable<String> _checkPubspec(
  Directory dir,
  String name,
  Set<String> allowed,
) sync* {
  final path = 'packages/${_basename(dir)}/pubspec.yaml';
  final pubspec = File('${dir.path}/pubspec.yaml').readAsLinesSync();
  for (final section in const ['dependencies', 'dev_dependencies']) {
    for (final dependency in _section(pubspec, section)) {
      if (dependency.startsWith('nexa') &&
          _layers.containsKey(dependency) &&
          !allowed.contains(dependency)) {
        yield '$path: $section on $dependency is not allowed for $name.';
      }
      if (_pureDart.contains(name) &&
          (dependency == 'flutter' || dependency.startsWith('flutter_'))) {
        yield '$path: $name must stay pure Dart, but depends on $dependency.';
      }
    }
  }
}

Iterable<String> _checkSources(
  Directory dir,
  String name,
  Set<String> allowed,
) sync* {
  for (final folder in const ['lib', 'test', 'example']) {
    final sources = Directory('${dir.path}/$folder');
    if (!sources.existsSync()) continue;
    final files =
        sources
            .listSync(recursive: true)
            .whereType<File>()
            .where((file) => file.path.endsWith('.dart'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    for (final file in files) {
      final path = _normalize(
        file.path.substring(dir.parent.parent.path.length + 1),
      );
      for (final uri in _uris(file.readAsStringSync())) {
        if (_replacedUris[uri] case final replacement?) {
          yield '$path: uses $uri; use $replacement.';
        }
        if (_pureDart.contains(name) && _flutterUri.hasMatch(uri)) {
          yield '$path: $name must stay pure Dart, but imports $uri.';
        }
        final match = _nexaPackage.firstMatch(uri);
        if (match == null) continue;
        final target = match.group(1)!;
        if (target == name) continue;
        if (_layers.containsKey(target) && !allowed.contains(target)) {
          yield '$path: $name may not import $target ($uri).';
        }
        if (match.group(2)!.startsWith('src/')) {
          yield '$path: imports $uri; use a public library of $target.';
        }
      }
    }
  }
}

/// Every URI in the file's import, export and part directives, including the
/// alternatives of conditional imports.
Iterable<String> _uris(String source) sync* {
  for (final directive in _directive.allMatches(source)) {
    for (final uri in _quoted.allMatches(directive.group(1)!)) {
      yield uri.group(1)!;
    }
  }
}

/// The package names listed directly under [section] in a pubspec.
Iterable<String> _section(List<String> lines, String section) sync* {
  var inside = false;
  for (final line in lines) {
    if (line.trim().isEmpty || line.trimLeft().startsWith('#')) continue;
    if (!line.startsWith(' ')) {
      inside = line.startsWith('$section:');
      continue;
    }
    final entry = RegExp(r'^  ([A-Za-z_]\w*):').firstMatch(line);
    if (inside && entry != null) yield entry.group(1)!;
  }
}

String _packageName(File pubspec) {
  for (final line in pubspec.readAsLinesSync()) {
    final match = RegExp(r'^name:\s*(\S+)').firstMatch(line);
    if (match != null) return match.group(1)!;
  }
  return _basename(pubspec.parent);
}

String _basename(Directory dir) => _normalize(dir.path).split('/').last;

String _normalize(String path) => path.replaceAll(r'\', '/');
