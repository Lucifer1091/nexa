import 'package:material_ui/material_ui.dart';
import 'package:nexa/nexa.dart';

/// A minimal app wired up with nexa: themes, the UI layer and the platform
/// services that components such as `MyUpload` and `MyLinkText` use.
void main() => runApp(const ExampleApp());

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    final light = MyColorScheme.fromName('blue');
    final dark = MyColorScheme.fromName('blue', brightness: Brightness.dark);

    return MaterialApp(
      title: 'nexa example',
      theme: light.toMaterialTheme(),
      darkTheme: dark.toMaterialTheme(),
      builder: (context, child) => MyUILayer(
        theme: light,
        darkTheme: dark,
        platform: const PlatformServices(),
        child: child,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            MyText('Signed in ${MyTimeAgo.format(DateTime.now())}'),
            const MyLinkText('Docs: https://pub.dev/packages/nexa'),
            MyButton(
              text: 'Say hello',
              onTap: () => logger.info('Hello, nexa'),
            ),
          ],
        ),
      ),
    );
  }
}
