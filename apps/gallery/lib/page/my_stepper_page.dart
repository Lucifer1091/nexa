import 'package:material_ui/material_ui.dart';

import 'package:nexa_gallery/nexa_catalog.dart';

import '../base/example_widget.dart';

class MyStepperPage extends StatefulWidget {
  const MyStepperPage({super.key});

  @override
  State<MyStepperPage> createState() => _MyStepperPageState();
}

class _MyStepperPageState extends State<MyStepperPage> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // Tapping outside a field dismisses the keyboard; not a control for
      // screen readers.
      excludeFromSemantics: true,
      onTap: () {
        var currentFocus = FocusScope.of(context);

        if (!currentFocus.hasPrimaryFocus &&
            currentFocus.focusedChild != null) {
          FocusManager.instance.primaryFocus!.unfocus();
        }
      },
      child: ExamplePage(
        title: myTitle(),
        desc: 'Used for increasing or decreasing quantity.',
        exampleCodeGroup: 'stepper',
        children: [
          ExampleModule(
            title: 'Component Types',
            children: [
              ExampleItem(desc: 'Base Stepper', builder: _buildStepperWithBase),
            ],
          ),
          ExampleModule(
            title: 'Component State',
            children: [
              ExampleItem(
                desc: 'Maximum and Minimum Status',
                builder: _buildStepperWithMaxMinStatus,
              ),
              ExampleItem(
                desc: 'Disabled Status',
                builder: _buildStepperWithDisableStatus,
              ),
            ],
          ),
          ExampleModule(
            title: 'Component Style',
            children: [
              ExampleItem(
                desc: 'Stepper Style',
                builder: _buildStepperWithTheme,
              ),
              ExampleItem(desc: 'Stepper Size', builder: _buildStepperWithSize),
            ],
          ),
        ],
        test: [
          ExampleItem(desc: 'Custom stepValue', builder: _customStepperValue),
        ],
      ),
    );
  }

  Widget _buildStepperWithBase(BuildContext context) {
    return _buildRow(context, [
      const MyStepper(theme: MyStepperTheme.filled, semanticLabel: 'Quantity'),
    ]);
  }

  Widget _buildStepperWithMaxMinStatus(BuildContext context) {
    return _buildRow(context, [
      const MyStepper(theme: MyStepperTheme.filled, value: 0, min: 0),
      const MyStepper(theme: MyStepperTheme.filled, value: 999, max: 999),
    ]);
  }

  Widget _buildStepperWithDisableStatus(BuildContext context) {
    return _buildRow(context, [
      const MyStepper(theme: MyStepperTheme.filled, disabled: true),
    ]);
  }

  Widget _buildStepperWithTheme(BuildContext context) {
    return _buildRow(context, [
      const MyStepper(theme: MyStepperTheme.filled, value: 3),
      const MyStepper(theme: MyStepperTheme.outline, value: 3),
      const MyStepper(theme: MyStepperTheme.normal, value: 3),
    ]);
  }

  Widget _buildStepperWithSize(BuildContext context) {
    return _buildRow(context, [
      const MyStepper(
        size: MyStepperSize.large,
        theme: MyStepperTheme.filled,
        value: 3,
      ),
      const MyStepper(
        size: MyStepperSize.medium,
        theme: MyStepperTheme.filled,
        value: 3,
      ),
      const MyStepper(
        size: MyStepperSize.small,
        theme: MyStepperTheme.filled,
        value: 3,
      ),
    ]);
  }

  Widget _buildRow(BuildContext context, List<Widget> stepperItems) {
    return Container(
      decoration: BoxDecoration(color: context.colorScheme.background),
      child: Padding(
        padding: const EdgeInsets.all(16),
        // One stepper per line: with 48x48 buttons three don't fit side by
        // side on a phone.
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: stepperItems,
        ),
      ),
    );
  }

  var controller = MyStepperController()..value = 1;

  Widget _customStepperValue(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        MyStepper(theme: MyStepperTheme.filled, controller: controller),
        MyButton(
          text: 'value * 2',
          onTap: () {
            controller.value *= 2;
          },
        ),
      ],
    );
  }
}
