import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import 'golden_helpers.dart';

void main() {
  goldenGroup('forms', () {
    goldenScene(
      'buttons',
      (context) => Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final type in MyButtonType.values)
            MyButton(text: type.name, type: type, onTap: () {}),
          for (final size in MyButtonSize.values)
            MyButton(text: size.name, size: size, onTap: () {}),
          const MyButton(text: 'disabled', enabled: false),
          const MyButton(
            text: 'disabled',
            type: MyButtonType.outline,
            enabled: false,
          ),
          MyButton(text: 'Next', icon: LucideIcons.arrowRight, onTap: () {}),
          MyButton(
            text: 'Back',
            icon: LucideIcons.arrowLeft,
            type: MyButtonType.secondary,
            onTap: () {},
          ),
          MyButton(
            text: 'End icon',
            icon: LucideIcons.chevronRight,
            iconPosition: MyButtonIconPosition.end,
            type: MyButtonType.outline,
            onTap: () {},
          ),
          MyButton(
            icon: LucideIcons.plus,
            shape: MyButtonShape.circle,
            onTap: () {},
          ),
          MyButton(
            icon: LucideIcons.settings,
            shape: MyButtonShape.square,
            type: MyButtonType.outline,
            onTap: () {},
          ),
        ],
      ),
      size: const Size(400, 320),
    );

    goldenScene(
      'input',
      (context) => Column(
        spacing: 12,
        children: [
          const MyInput(placeholder: 'Empty'),
          MyInput(
            initialValue: 'Ada Lovelace',
            leading: Icon(
              LucideIcons.user,
              size: 18,
              color: context.colorScheme.mutedForeground,
            ),
          ),
          MyInputFormField(
            initialValue: 'not-an-email',
            label: const Text('Email'),
            forceErrorText: 'Enter a valid email address',
          ),
          const MyInput(initialValue: 'Disabled', enabled: false),
        ],
      ),
      size: const Size(400, 300),
    );

    goldenScene(
      'checkbox_radio_switch',
      (context) => Column(
        spacing: 8,
        children: [
          const MyCheckbox(title: 'Unchecked', checked: false),
          const MyCheckbox(title: 'Checked', checked: true),
          const MyCheckbox(title: 'Mixed', tristate: true),
          const MyCheckbox(
            title: 'Disabled checked',
            checked: true,
            enabled: false,
          ),
          MyRadioGroup(
            selectId: 'b',
            direction: Axis.horizontal,
            radios: const [
              MyRadio(id: 'a', title: 'One'),
              MyRadio(id: 'b', title: 'Two'),
              MyRadio(id: 'c', title: 'Off', enabled: false),
            ],
          ),
          Row(
            spacing: 12,
            children: [
              MySwitch(onChanged: (value) => value),
              MySwitch(isOn: true, onChanged: (value) => value),
              const MySwitch(enable: false),
              const MySwitch(isOn: true, enable: false),
              MySwitch(
                isOn: true,
                type: MySwitchType.text,
                onChanged: (value) => value,
              ),
            ],
          ),
        ],
      ),
      size: const Size(400, 420),
    );

    goldenScene(
      'select_closed',
      (context) => Column(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MySelect<String>(
            minWidth: 220,
            placeholder: const Text('Select a fruit'),
            options: [
              for (final f in const ['Apple', 'Banana', 'Cherry'])
                MyOption(value: f, child: Text(f)),
            ],
            selectedOptionBuilder: (context, value) => Text(value),
          ),
          MySelect<String>(
            minWidth: 220,
            initialValue: 'Cherry',
            options: [
              for (final f in const ['Apple', 'Banana', 'Cherry'])
                MyOption(value: f, child: Text(f)),
            ],
            selectedOptionBuilder: (context, value) => Text(value),
          ),
          MySelect<String>(
            minWidth: 220,
            enabled: false,
            placeholder: const Text('Disabled'),
            options: const [MyOption(value: 'x', child: Text('x'))],
            selectedOptionBuilder: (context, value) => Text(value),
          ),
        ],
      ),
      size: const Size(400, 200),
    );

    goldenScene(
      'slider',
      (context) => Column(
        spacing: 16,
        children: [
          MySlider(
            sliderThemeData: MySliderThemeData(
              context: context,
              min: 0,
              max: 100,
            ),
            value: 30,
            leadingLabel: '0',
            trailingLabel: '100',
            onChanged: (_) {},
          ),
          MySlider(
            sliderThemeData: MySliderThemeData(
              context: context,
              min: 0,
              max: 100,
              divisions: 5,
              showThumbValue: true,
            ),
            value: 60,
            onChanged: (_) {},
          ),
          MyRangeSlider(
            sliderThemeData: MySliderThemeData(
              context: context,
              min: 0,
              max: 100,
              showThumbValue: true,
            ),
            value: const RangeValues(20, 70),
            leadingLabel: '0',
            trailingLabel: '100',
            onChanged: (_) {},
          ),
        ],
      ),
      size: const Size(400, 280),
    );

    goldenScene(
      'rating_stepper',
      (context) => Column(
        spacing: 16,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MyRatingBar(initialRating: 3.5, onRatingChanged: (_) {}),
          MyRatingBar(
            initialRating: 4,
            allowHalfRating: false,
            showRatingText: true,
            onRatingChanged: (_) {},
          ),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final theme in MyStepperTheme.values)
                MyStepper(value: 3, max: 10, theme: theme),
              const MyStepper(value: 0, size: MyStepperSize.small),
              const MyStepper(value: 5, disabled: true),
            ],
          ),
        ],
      ),
      size: const Size(400, 480),
    );
  });
}
