import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_core/nexa_core.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../widgets/animations/animated_on_tap.dart';
import '../widgets/common/a11y.dart';
import '../widgets/components/button/my_button.dart';
import '../widgets/components/dialog/my_dialog.dart';
import '../widgets/components/dialog/my_dialog_config.dart';
import '../widgets/components/dialog/my_dialog_widget.dart';
import '../widgets/components/divider/my_divider.dart';
import '../widgets/packages/gap/src/widgets/gap.dart';

/// The selection made in a [MyThemePicker]: a theme mode, a base color and an
/// optional accent color.
@immutable
class MyThemePickerValue {
  /// Creates a picker value.
  const MyThemePickerValue({
    required this.mode,
    required this.baseColor,
    this.accentColor,
  });

  /// Whether to follow the system, or use the light or dark theme.
  final ThemeMode mode;

  /// The neutral palette used as the base of the color scheme.
  final MyBaseColor baseColor;

  /// The accent palette that tints primary and chart colors, or `null` to use
  /// the one of [baseColor].
  final MyAccentColor? accentColor;

  /// The accent color in use: [accentColor], or the accent with the same name
  /// as [baseColor] when it is `null`.
  MyAccentColor get effectiveAccentColor {
    return accentColor ??
        MyAccentColor.values.firstWhere(
          (accent) => accent.name == baseColor.name,
        );
  }

  /// Returns the [MyColorScheme] that results from this value for [brightness].
  MyColorScheme colorScheme({Brightness brightness = Brightness.light}) {
    return MyColorScheme.fromParts(
      base: baseColor,
      accent: accentColor,
      brightness: brightness,
    );
  }

  /// Returns a copy with the given fields replaced.
  ///
  /// The [accentColor] is reset to `null` when [clearAccentColor] is `true`.
  MyThemePickerValue copyWith({
    ThemeMode? mode,
    MyBaseColor? baseColor,
    MyAccentColor? accentColor,
    bool clearAccentColor = false,
  }) {
    return MyThemePickerValue(
      mode: mode ?? this.mode,
      baseColor: baseColor ?? this.baseColor,
      accentColor: clearAccentColor ? null : accentColor ?? this.accentColor,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is MyThemePickerValue &&
        other.mode == mode &&
        other.baseColor == baseColor &&
        other.accentColor == accentColor;
  }

  @override
  int get hashCode => Object.hash(mode, baseColor, accentColor);

  @override
  String toString() {
    return 'MyThemePickerValue(mode: $mode, baseColor: $baseColor, '
        'accentColor: $accentColor)';
  }
}

/// A panel for choosing the theme mode, base color and accent color.
///
/// It is controlled: it shows the current selection and reports changes through
/// the callbacks. Use [MyThemePicker.showDialog] to show it in a dialog with
/// Cancel and Apply buttons.
class MyThemePicker extends StatelessWidget {
  /// Creates a theme picker showing the given selection.
  const MyThemePicker({
    required this.selectedMode,
    required this.selectedBaseColor,
    required this.selectedAccentColor,
    required this.onModeChanged,
    required this.onBaseColorChanged,
    required this.onAccentColorChanged,
    super.key,
    this.onClose,
    this.padding = const EdgeInsets.all(24),
  });

  /// The currently selected theme mode.
  final ThemeMode selectedMode;

  /// The currently selected base color.
  final MyBaseColor selectedBaseColor;

  /// The currently selected accent color, or `null` for none.
  final MyAccentColor? selectedAccentColor;

  /// Called when the user selects a theme mode.
  final ValueChanged<ThemeMode> onModeChanged;

  /// Called when the user selects a base color.
  final ValueChanged<MyBaseColor> onBaseColorChanged;

  /// Called when the user selects an accent color, or `null` when the accent is
  /// cleared.
  final ValueChanged<MyAccentColor?> onAccentColorChanged;

  /// Called when the user closes the picker, if it shows a close action.
  final VoidCallback? onClose;

  /// Padding around the content of the picker.
  final EdgeInsetsGeometry padding;

  /// Shows the picker in a dialog initialised with [value].
  ///
  /// Returns the new value when the user presses Apply, or `null` if the dialog
  /// is cancelled or dismissed. The dialog can be dismissed by tapping outside
  /// when [barrierDismissible] is `true`.
  static Future<MyThemePickerValue?> showDialog({
    required BuildContext context,
    required MyThemePickerValue value,
    bool barrierDismissible = true,
  }) {
    final theme = context.theme;

    return MyDialog.show<MyThemePickerValue>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (_) => MyTheme(
        data: theme,
        child: MyThemePickerDialog(value: value),
      ),
    );
  }

  /// The accent colors that are not also base colors, as an unmodifiable list.
  static List<MyAccentColor> get explicitAccentColors {
    final baseNames = MyColorScheme.baseColors.map((base) => base.name).toSet();

    return List<MyAccentColor>.unmodifiable(
      MyColorScheme.accentColors.where(
        (accent) => !baseNames.contains(accent.name),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = MyTranslations.of(context);
    final colors = context.colorScheme;
    final previewBrightness = _previewBrightness(context, selectedMode);
    final previewScheme = MyColorScheme.fromParts(
      base: selectedBaseColor,
      accent: selectedAccentColor,
      brightness: previewBrightness,
    );

    return Padding(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    t.themePickerTitle,
                    style: context.textTheme.titleLarge.copyWith(
                      fontSize: 20,
                      color: colors.popoverForeground,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              if (onClose != null) _CloseButton(onTap: onClose!),
            ],
          ),
          const MyGap(8),
          Text(
            t.themePickerDescription,
            style: context.textTheme.bodyMedium.copyWith(
              color: colors.mutedForeground,
            ),
          ),
          const MyGap(12),
          _ThemePreview(
            scheme: previewScheme,
            baseLabel: _enumLabel(selectedBaseColor),
            accentLabel: selectedAccentColor == null
                ? t.sameAsBase
                : _enumLabel(selectedAccentColor!),
          ),
          const MyGap(12),
          const MyDivider(),
          const MyGap(12),
          _SectionTitle(
            title: t.themeMode,
            caption: _modeCaption(t, selectedMode),
          ),
          const MyGap(12),
          _ModeSelector(selectedMode: selectedMode, onChanged: onModeChanged),
          const MyGap(16),
          _SectionTitle(title: t.baseColor, caption: t.baseColorDescription),
          const MyGap(12),
          _ColorChoiceGrid(
            itemCount: MyColorScheme.baseColors.length,
            minCrossAxisExtent: 52,
            itemBuilder: (context, index) {
              final base = MyColorScheme.baseColors[index];

              return _ColorChoice(
                key: ValueKey('my_theme_picker.base.${base.name}'),
                label: _enumLabel(base),
                color: MyColorScheme.fromParts(
                  base: base,
                  brightness: previewBrightness,
                ).primary,
                selected: selectedBaseColor == base,
                semanticLabel: t.baseColorLabel.replaceAll(
                  '{name}',
                  _enumLabel(base),
                ),
                onTap: () {
                  if (selectedBaseColor != base) onBaseColorChanged(base);
                },
              );
            },
          ),
          const MyGap(18),
          _SectionTitle(
            title: t.accentColor,
            caption: t.accentColorDescription,
          ),
          const MyGap(12),
          _ColorChoiceGrid(
            itemCount: explicitAccentColors.length + 1,
            minCrossAxisExtent: kMinInteractiveDimension,
            itemBuilder: (context, index) {
              if (index == 0) {
                return _ColorChoice(
                  key: const ValueKey('my_theme_picker.accent.same_as_base'),
                  label: t.base,
                  tooltip: t.sameAsBase,
                  color: MyColorScheme.fromParts(
                    base: selectedBaseColor,
                    brightness: previewBrightness,
                  ).primary,
                  selected: selectedAccentColor == null,
                  semanticLabel: t.sameAsBaseAccentLabel.replaceAll(
                    '{name}',
                    _enumLabel(selectedBaseColor),
                  ),
                  onTap: () => onAccentColorChanged(null),
                );
              }

              final accent = explicitAccentColors[index - 1];

              return _ColorChoice(
                key: ValueKey('my_theme_picker.accent.${accent.name}'),
                label: _enumLabel(accent),
                color: MyColorScheme.fromName(
                  accent.name,
                  brightness: previewBrightness,
                ).primary,
                selected: selectedAccentColor == accent,
                semanticLabel: t.accentColorLabel.replaceAll(
                  '{name}',
                  _enumLabel(accent),
                ),
                onTap: () {
                  if (selectedAccentColor != accent) {
                    onAccentColorChanged(accent);
                  }
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

/// The dialog content shown by [MyThemePicker.showDialog].
class MyThemePickerDialog extends StatefulWidget {
  /// Creates the dialog showing a picker initialised with [value].
  const MyThemePickerDialog({required this.value, super.key});

  /// The selection the dialog starts with.
  final MyThemePickerValue value;

  @override
  State<MyThemePickerDialog> createState() => _MyThemePickerDialogState();
}

class _MyThemePickerDialogState extends State<MyThemePickerDialog> {
  late MyThemePickerValue _value = widget.value;

  @override
  Widget build(BuildContext context) {
    return MyDialogScaffold(
      width: 560,
      body: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height - 96,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: SingleChildScrollView(
                child: MyThemePicker(
                  selectedMode: _value.mode,
                  selectedBaseColor: _value.baseColor,
                  selectedAccentColor: _value.accentColor,
                  onModeChanged: (mode) {
                    setState(() => _value = _value.copyWith(mode: mode));
                  },
                  onBaseColorChanged: (baseColor) {
                    setState(
                      () => _value = _value.copyWith(baseColor: baseColor),
                    );
                  },
                  onAccentColorChanged: (accentColor) {
                    setState(
                      () => _value = _value.copyWith(
                        accentColor: accentColor,
                        clearAccentColor: accentColor == null,
                      ),
                    );
                  },
                  onClose: () => Navigator.pop(context),
                ),
              ),
            ),
            const MyGap(8),
            MyDialogShrinkButtons(
              leadingBtn: MyDialogButtonOptions(
                title: MyTranslations.of(context).cancel,
                type: MyButtonType.outline,
                action: () => Navigator.pop(context),
              ),
              trailingBtn: MyDialogButtonOptions(
                title: MyTranslations.of(context).apply,
                titleColor: context.colorScheme.primaryForeground,
                action: () => Navigator.pop(context, _value),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeSelector extends StatelessWidget {
  const _ModeSelector({required this.selectedMode, required this.onChanged});

  final ThemeMode selectedMode;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.secondary,
        borderRadius: MyBorderRadius.large,
        border: Border.all(color: colors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            for (final mode in ThemeMode.values)
              Expanded(
                child: _ModeOption(
                  mode: mode,
                  selected: mode == selectedMode,
                  onTap: () {
                    if (selectedMode != mode) onChanged(mode);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ModeOption extends StatelessWidget {
  const _ModeOption({
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  final ThemeMode mode;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final foreground = selected
        ? colors.primaryForeground
        : colors.mutedForeground;
    final background = selected ? colors.primary : Colors.transparent;

    return Semantics(
      button: true,
      selected: selected,
      label: MyTranslations.of(context).themeModeLabel
          .replaceAll('{mode}', _modeLabel(MyTranslations.of(context), mode)),
      child: MyAnimatedOnTap(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        focusRingBorderRadius: MyBorderRadius.medium,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          constraints: const BoxConstraints(
            minHeight: kMinInteractiveDimension,
          ),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: background,
            borderRadius: MyBorderRadius.medium,
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: colors.primary.scaleAlpha(.22),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : null,
          ),
          // The label is announced by the Semantics above.
          child: ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_modeIcon(mode), size: 17, color: foreground),
                const MyGap(8),
                Flexible(
                  child: Text(
                    _modeLabel(MyTranslations.of(context), mode),
                    style: context.textTheme.titleSmall.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorChoiceGrid extends StatelessWidget {
  const _ColorChoiceGrid({
    required this.itemCount,
    required this.itemBuilder,
    required this.minCrossAxisExtent,
  });

  static const double _spacing = 6;

  final int itemCount;
  final Widget Function(BuildContext context, int index) itemBuilder;

  /// The smallest cell size; cells are square and at least this wide so each
  /// choice is a large enough tap target.
  final double minCrossAxisExtent;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final count = width.isFinite
            ? ((width + _spacing) / (minCrossAxisExtent + _spacing))
                  .floor()
                  .clamp(1, 1 << 20)
            : 1;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: itemCount,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: count,
            mainAxisSpacing: _spacing,
            crossAxisSpacing: _spacing,
          ),
          itemBuilder: itemBuilder,
        );
      },
    );
  }
}

class _ColorChoice extends StatelessWidget {
  const _ColorChoice({
    required this.label,
    required this.color,
    required this.selected,
    required this.semanticLabel,
    required this.onTap,
    super.key,
    this.tooltip,
  });

  final String label;
  final Color color;
  final bool selected;
  final String semanticLabel;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final borderColor = selected ? colors.primary : MyColors.transparent;

    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel,
      child: Tooltip(
        message: tooltip ?? label,
        child: MyAnimatedOnTap(
          onTap: onTap,
          focusRingBorderRadius: MyBorderRadius.medium,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeOut,
            padding: const EdgeInsets.all(1.5),
            decoration: BoxDecoration(
              color: selected ? colors.accent : colors.secondary,
              borderRadius: MyBorderRadius.medium,
              border: Border.all(color: borderColor, width: selected ? 1.5 : 1),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: MyBorderRadius.small,
              ),
              child: const SizedBox.square(dimension: 18),
            ),
          ),
        ),
      ),
    );
  }
}

class _ThemePreview extends StatelessWidget {
  const _ThemePreview({
    required this.scheme,
    required this.baseLabel,
    required this.accentLabel,
  });

  final MyColorScheme scheme;
  final String baseLabel;
  final String accentLabel;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.background,
        borderRadius: MyBorderRadius.large,
        border: Border.all(color: scheme.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    MyTranslations.of(context).foundationLabel
                        .replaceAll('{name}', baseLabel),
                    style: context.textTheme.titleMedium.copyWith(
                      color: scheme.foreground,
                      fontWeight: FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    child: Text(
                      accentLabel,
                      style: context.textTheme.labelMedium.copyWith(
                        color: scheme.primaryForeground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const MyGap(14),
            DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.card,
                borderRadius: MyBorderRadius.medium,
                border: Border.all(color: scheme.border),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 96,
                            height: 9,
                            decoration: BoxDecoration(
                              color: scheme.cardForeground,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          const MyGap(8),
                          Container(
                            width: 146,
                            height: 8,
                            decoration: BoxDecoration(
                              color: scheme.mutedForeground.scaleAlpha(.45),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final color in [
                          scheme.chart1,
                          scheme.chart2,
                          scheme.chart3,
                          scheme.chart4,
                          scheme.chart5,
                        ])
                          Padding(
                            padding: const EdgeInsetsDirectional.only(start: 5),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                              ),
                              child: const SizedBox.square(dimension: 12),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.caption});

  final String title;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: context.textTheme.titleMedium.copyWith(
              color: colors.popoverForeground,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const MyGap(4),
        Text(
          caption,
          style: context.textTheme.bodySmall.copyWith(
            color: colors.mutedForeground,
          ),
        ),
      ],
    );
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return Semantics(
      button: true,
      label: MyTranslations.of(context).closeThemePicker,
      child: MyAnimatedOnTap(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        focusRingBorderRadius: BorderRadius.circular(24),
        // A 48x48 hit area around the 34px circle.
        child: MyMinTapTarget(
          child: SizedBox.square(
            dimension: 34,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.secondary,
                shape: BoxShape.circle,
                border: Border.all(color: colors.border),
              ),
              child: ExcludeSemantics(
                child: Icon(
                  LucideIcons.x,
                  size: 17,
                  color: colors.secondaryForeground,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Brightness _previewBrightness(BuildContext context, ThemeMode mode) {
  return switch (mode) {
    ThemeMode.dark => Brightness.dark,
    ThemeMode.light => Brightness.light,
    ThemeMode.system => context.colorScheme.brightness,
  };
}

String _enumLabel(Enum value) => value.name.titleCase ?? value.name;

String _modeLabel(MyTranslations t, ThemeMode mode) {
  return switch (mode) {
    ThemeMode.system => t.themeModeSystem,
    ThemeMode.light => t.themeModeLight,
    ThemeMode.dark => t.themeModeDark,
  };
}

String _modeCaption(MyTranslations t, ThemeMode mode) {
  return switch (mode) {
    ThemeMode.system => t.themeModeSystemDescription,
    ThemeMode.light => t.themeModeLightDescription,
    ThemeMode.dark => t.themeModeDarkDescription,
  };
}

IconData _modeIcon(ThemeMode mode) {
  return switch (mode) {
    ThemeMode.system => LucideIcons.monitorSmartphone,
    ThemeMode.light => LucideIcons.sun,
    ThemeMode.dark => LucideIcons.moon,
  };
}
