import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

void main() => runApp(const UiExample());

/// A small form built from nexa_ui components.
///
/// `MyUILayer` installs the theme, overlays (toasts, dialogs, popovers) and
/// translations once at the root. Apps that use the `nexa_services` plugins
/// pass `platform: const MyPlatformServices()` so `MyUpload` and `MyLinkText`
/// can pick files and open links.
class UiExample extends StatelessWidget {
  const UiExample({super.key});

  @override
  Widget build(BuildContext context) {
    final light = MyColorScheme.fromName('violet');
    final dark = MyColorScheme.fromName('violet', brightness: Brightness.dark);

    return MaterialApp(
      theme: light.toMaterialTheme(),
      darkTheme: dark.toMaterialTheme(),
      builder: (context, child) =>
          MyUILayer(theme: light, darkTheme: dark, child: child),
      home: const SignUpPage(),
    );
  }
}

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  String _email = '';
  bool _newsletter = true;

  void _submit() {
    MyToast.show(
      context: context,
      title: MyText(
        _email.isEmail ? 'Welcome, $_email' : 'Enter a valid email',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              Text('Create an account', style: context.textTheme.titleLarge),
              MyInput(
                placeholder: 'Email',
                keyboardType: TextInputType.emailAddress,
                onChanged: (value) => setState(() => _email = value),
              ),
              Row(
                children: [
                  const Expanded(child: MyText('Send me product news')),
                  MySwitch(
                    isOn: _newsletter,
                    onChanged: (value) {
                      setState(() => _newsletter = value);
                      return value;
                    },
                  ),
                ],
              ),
              MyButton(text: 'Sign up', isExpanded: true, onTap: _submit),
              MyButton(
                text: 'Cancel',
                type: MyButtonType.ghost,
                isExpanded: true,
                onTap: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}
