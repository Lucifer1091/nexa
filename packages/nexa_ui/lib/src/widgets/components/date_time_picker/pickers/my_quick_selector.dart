import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../../../packages/gap/src/widgets/gap.dart';
import '../../button/my_button.dart';
import '../../text/my_text.dart';

/// A model that represents a quick selection date range in the quick selection
/// widget.
///
/// The [range] is required but can be null. If null, the quick selection
/// will reset the selected date range.
class MyQuickDateRange {
  /// Creates a [MyQuickDateRange] with the given [range] and [label].
  const MyQuickDateRange({required this.range, required this.label});

  /// The date range applied when this entry is chosen, or `null` to clear.
  final DateTimeRange? range;

  /// The text shown for this entry.
  final String label;
}

/// A widget that displays a list of quick dateRanges that can be selected.
class MyQuickSelectorWidget extends StatelessWidget {
  /// Creates a [MyQuickSelectorWidget] for the given [ranges].
  const MyQuickSelectorWidget({
    required this.selected,
    required this.ranges,
    required this.onChanged,
    super.key,
    this.selectedColor,
    this.style,
    this.showChips = false,
  });

  /// The dateRange that is currently selected. A line will be displayed on the left
  /// using the [selectedColor] color.
  final DateTimeRange? selected;

  /// The list of quick dateRanges to display.
  final List<MyQuickDateRange> ranges;

  /// Called when a quick dateRange is selected.
  final ValueChanged<DateTimeRange?> onChanged;

  /// The color used to highlight the selected entry.
  ///
  /// Defaults to the theme primary color.
  final Color? selectedColor;

  /// The text style of the chip labels when [showChips] is `true`.
  final TextStyle? style;

  /// Whether entries are laid out as a wrapping set of chips instead of a
  /// vertical list of buttons.
  final bool showChips;

  @override
  Widget build(BuildContext context) {
    return Visibility(
      visible: !showChips,
      replacement: buildWrap(context),
      child: buildListView(context),
    );
  }

  /// Builds the chip layout used when [showChips] is `true`.
  ///
  /// The first entry of [ranges] is skipped.
  Widget buildWrap(BuildContext context) {
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        for (final range in ranges.sublist(1))
          InputChip(
            label: MyText(
              range.label,
              style:
                  style ??
                  context.textTheme.bodySmall.copyWith(
                    fontWeight: FontWeight.w400,
                  ),
            ),
            pressElevation: 0,
            selected: selected == range.range,
            checkmarkColor: context.colorScheme.primary,
            color: WidgetStatePropertyAll(
              range.range == null
                  ? context.colorScheme.destructive
                  : selected == range.range
                  ? selectedColor ?? context.colorScheme.primary
                  : Colors.transparent,
            ),
            onPressed: () => onChanged(range.range),
          ),
      ],
    );
  }

  /// Builds the button list layout used when [showChips] is `false`.
  ///
  /// The first entry of [ranges] is pinned below the scrolling list of the
  /// remaining entries.
  SizedBox buildListView(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 16),
              children: [
                for (final range in ranges.sublist(1))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: _buildButton(context, range),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: _buildButton(context, ranges.first),
          ),
          const MyGap(16),
        ],
      ),
    );
  }

  Widget _buildButton(BuildContext context, MyQuickDateRange range) {
    final bool isSelected = selected == range.range;
    final bool isClear = range.range == null;

    final MyButtonType type = isClear
        ? MyButtonType.destructive
        : isSelected
        ? MyButtonType.primary
        : MyButtonType.ghost;

    return MyButton(
      type: type,
      text: range.label,
      width: double.maxFinite,
      onTap: () => onChanged(range.range),
    );
  }
}
