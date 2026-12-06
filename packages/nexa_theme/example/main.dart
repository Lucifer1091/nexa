import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

void main() => runApp(const ThemeExample());

/// Shows a nexa color scheme and the Geist typography, in light and dark.
class ThemeExample extends StatefulWidget {
  const ThemeExample({super.key});

  @override
  State<ThemeExample> createState() => _ThemeExampleState();
}

class _ThemeExampleState extends State<ThemeExample> {
  Brightness _brightness = Brightness.light;

  @override
  Widget build(BuildContext context) {
    // A neutral base with a blue accent; any of the 7 bases and 26 accents
    // can be combined.
    final scheme = MyColorScheme.fromParts(
      base: MyBaseColor.zinc,
      accent: MyAccentColor.blue,
      brightness: _brightness,
    );

    return MyTheme(
      data: MyThemeData(colorScheme: scheme),
      // Material widgets pick up the same colors and Geist fonts.
      child: MaterialApp(
        theme: scheme.toMaterialTheme(),
        home: Builder(
          builder: (context) => Scaffold(
            backgroundColor: context.theme.colorScheme.background,
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('nexa_theme', style: context.textTheme.displayLarge),
                  Text(
                    'Geist, with the zinc + blue scheme.',
                    style: context.textTheme.bodyMedium.copyWith(
                      color: context.theme.colorScheme.mutedForeground,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => setState(() {
                      _brightness = _brightness == Brightness.light
                          ? Brightness.dark
                          : Brightness.light;
                    }),
                    child: const Text('Toggle brightness'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
