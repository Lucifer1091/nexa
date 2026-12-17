import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

bool _loaded = false;

/// Loads the real fonts the components draw with, so text and icons render
/// as glyphs instead of the test font's boxes (mainly for golden tests).
///
/// Loads every family in the test bundle's `FontManifest.json` (Geist and
/// GeistMono from nexa_theme, the Lucide icons), plus Material Icons from the
/// Flutter SDK and Cupertino Icons from the `cupertino_icons` package when
/// the workspace resolves it: nexa_ui uses both icon sets, which an app ships
/// through `uses-material-design` and its own `cupertino_icons` dependency.
///
/// Runs once per test isolate; later calls return immediately.
Future<void> loadRealFonts() async {
  if (_loaded) return;
  _loaded = true;

  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  final loads = <Future<void>>[];
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(entry['family'] as String);
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    loads.add(loader.load());
  }

  final materialIcons = _materialIconsFile();
  if (materialIcons != null) {
    loads.add(_loadFile('MaterialIcons', materialIcons));
  }
  final cupertinoIcons = _packageFile(
    'cupertino_icons',
    'assets/CupertinoIcons.ttf',
  );
  if (cupertinoIcons != null) {
    loads.add(
      _loadFile('packages/cupertino_icons/CupertinoIcons', cupertinoIcons),
    );
  }
  await Future.wait(loads);
}

Future<void> _loadFile(String family, File file) {
  final bytes = file.readAsBytesSync();
  return (FontLoader(
    family,
  )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
}

/// The Material Icons font cached by the Flutter SDK running the tests.
File? _materialIconsFile() {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) return null;
  final file = File(
    '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  return file.existsSync() ? file : null;
}

/// The nearest `.dart_tool/package_config.json` at or above the current
/// directory (the workspace root's, for a workspace package).
File? _packageConfig() {
  Directory? dir = Directory.current.absolute;
  while (dir != null) {
    final file = File('${dir.path}/.dart_tool/package_config.json');
    if (file.existsSync()) return file;
    final parent = dir.parent;
    dir = parent.path == dir.path ? null : parent;
  }
  return null;
}

/// The file at [path] inside the root of [package], as resolved by the
/// workspace's package config, or `null` when it is not resolved.
File? _packageFile(String package, String path) {
  final configFile = _packageConfig();
  if (configFile == null) return null;
  final configUri = configFile.uri;
  final config = json.decode(
    File.fromUri(configUri).readAsStringSync(),
  ) as Map<String, dynamic>;
  for (final entry
      in (config['packages'] as List<dynamic>).cast<Map<String, dynamic>>()) {
    if (entry['name'] != package) continue;
    var root = entry['rootUri'] as String;
    if (!root.endsWith('/')) root = '$root/';
    final file = File.fromUri(configUri.resolve(root).resolve(path));
    return file.existsSync() ? file : null;
  }
  return null;
}
