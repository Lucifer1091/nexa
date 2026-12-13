import 'dart:convert';
import 'dart:io';

/// Each family ships one variable font per style, which covers every weight
/// from 100 to 900.
const _expectedFamilies = {
  'packages/nexa_theme/Geist': {
    'packages/nexa_theme/lib/fonts/geist/Geist-Variable.ttf': 'normal',
    'packages/nexa_theme/lib/fonts/geist/Geist-Italic-Variable.ttf': 'italic',
  },
  'packages/nexa_theme/GeistMono': {
    'packages/nexa_theme/lib/fonts/geist_mono/GeistMono-Variable.ttf': 'normal',
    'packages/nexa_theme/lib/fonts/geist_mono/GeistMono-Italic-Variable.ttf':
        'italic',
  },
};

void main(List<String> arguments) {
  final manifestPath = arguments.isEmpty
      ? 'apps/gallery/build/web/assets/FontManifest.json'
      : arguments.single;
  final manifestFile = File(manifestPath);

  if (!manifestFile.existsSync()) {
    stderr.writeln('Font manifest not found: ${manifestFile.absolute.path}');
    exitCode = 1;
    return;
  }

  final manifest = (jsonDecode(
    manifestFile.readAsStringSync(),
  ) as List<dynamic>).cast<Map<String, dynamic>>();
  final entries = {
    for (final entry in manifest) entry['family'] as String: entry,
  };
  final errors = <String>[];

  for (final family in const ['Geist', 'GeistMono']) {
    if (entries.containsKey(family)) {
      errors.add('Unexpected app-local duplicate family: $family');
    }
  }

  for (final expected in _expectedFamilies.entries) {
    final entry = entries[expected.key];
    if (entry == null) {
      errors.add('Missing package font family: ${expected.key}');
      continue;
    }

    final fonts = (entry['fonts'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    final actual = {
      for (final font in fonts)
        font['asset'] as String: font['style'] as String? ?? 'normal',
    };
    final expectedAssets = expected.value;
    if (actual.length != expectedAssets.length ||
        expectedAssets.entries.any((e) => actual[e.key] != e.value)) {
      errors.add('${expected.key} has fonts $actual; expected $expectedAssets');
    }
  }

  if (errors.isNotEmpty) {
    for (final error in errors) {
      stderr.writeln(error);
    }
    exitCode = 1;
    return;
  }

  stdout.writeln(
    'Verified the package-owned Geist and GeistMono variable fonts.',
  );
}
