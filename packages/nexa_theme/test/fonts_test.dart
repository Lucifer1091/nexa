import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

/// Loads the families declared in this package's pubspec, the way an app
/// does at startup.
Future<void> _loadPackageFonts() async {
  final manifest = jsonDecode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final family in manifest.cast<Map<String, dynamic>>()) {
    // Inside this package the families are not prefixed; apps see them as
    // `packages/nexa_theme/<family>`, which is what MyTypography asks for.
    final name = family['family'] as String;
    final loader = FontLoader(
      name.startsWith('packages/') ? name : 'packages/nexa_theme/$name',
    );
    for (final font in (family['fonts'] as List).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

double _width(TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: 'Hamburgefonstiv 0123456789', style: style),
    textDirection: TextDirection.ltr,
  )..layout();
  return painter.width;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_loadPackageFonts);

  for (final base in [
    MyTypography.geistSansStyle,
    MyTypography.geistMonoStyle,
  ]) {
    test('${base.fontFamily} renders every weight from one variable font', () {
      final widths = [
        for (final weight in FontWeight.values)
          _width(base.copyWith(fontSize: 40, fontWeight: weight)),
      ];
      // Monospaced glyphs keep their width, so compare sans widths only;
      // both must at least differ from the test font (one em per glyph).
      expect(widths.first, isNot(26 * 40.0));
      if (base == MyTypography.geistSansStyle) {
        for (var i = 1; i < widths.length; i++) {
          expect(widths[i], greaterThan(widths[i - 1]), reason: 'w${i + 1}00');
        }
      }
    });

    // Monospaced italics are as wide as the upright glyphs, so only the sans
    // italic can be told apart by width.
    if (base != MyTypography.geistSansStyle) continue;
    test('${base.fontFamily} has an italic', () {
      final upright = base.copyWith(fontSize: 40);
      final italic = upright.copyWith(fontStyle: FontStyle.italic);
      expect(_width(italic), isNot(_width(upright)));
    });
  }
}
