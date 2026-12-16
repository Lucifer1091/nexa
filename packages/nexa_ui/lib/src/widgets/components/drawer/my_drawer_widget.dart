import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../cell/my_cell.dart';
import '../cell/my_cell_group.dart';
import '../cell/my_cell_style.dart';

/// Signature of the callback invoked when a [MyDrawerItem] is tapped.
///
/// Receives the zero-based index of the tapped item and the item itself.
typedef MyOnTapMyDrawerItem = void Function(int index, MyDrawerItem item);

/// Drawer content component
/// Can be used for drawer properties in Scaffold
class MyDrawerWidget extends StatelessWidget {
  /// Creates a [MyDrawerWidget].
  const MyDrawerWidget({
    super.key,
    this.footer,
    this.items,
    this.content,
    this.title,
    this.titleWidget,
    this.onItemTap,
    this.width = 280,
    this.style,
    this.hover = true,
    this.backgroundColor,
    this.bordered = true,
    this.showLastBorder = true,
  });

  /// A widget shown below the item list, with 16 pixels of padding.
  final Widget? footer;

  /// The entries shown in the drawer.
  final List<MyDrawerItem>? items;

  /// Custom content, with higher priority than [items]/[footer]/[title]
  final Widget? content;

  /// The title shown above the items.
  final String? title;

  /// A widget shown as the title, in addition to [title].
  final Widget? titleWidget;

  /// Called with the index and the item when an item is tapped.
  final MyOnTapMyDrawerItem? onItemTap;

  /// The width of the drawer, defaults to 280.
  final double? width;

  /// The style of the item list, defaults to the theme cell style.
  final MyCellStyle? style;

  /// Whether items react to pointer hover, defaults to `true`.
  final bool hover;

  /// The background color, defaults to the theme background color.
  final Color? backgroundColor;

  /// Whether items are separated by borders.
  final bool? bordered;

  /// Whether to display the last line separator
  final bool? showLastBorder;

  @override
  Widget build(BuildContext context) {
    var content = this.content;

    if (content == null) {
      var cellStyle = style;
      cellStyle ??= MyCellStyle.style(context)
        ..leadingIconColor = context.colorScheme.foreground;

      final cells = items
          ?.asMap()
          .map(
            (index, item) => MapEntry(
              index,
              MyCell(
                title: item.title,
                titleWidget: item.content,
                leadingIconWidget: item.icon,
                hover: hover,
                bordered: bordered,
                onTap: (cell) {
                  onItemTap?.call(index, items![index]);
                },
              ),
            ),
          )
          .values
          .toList();

      content = Column(
        children: [
          Expanded(
            child: MyCellGroup(
              title: title,
              titleWidget: titleWidget,
              style: cellStyle,
              scrollable: true,
              showLastBorder: showLastBorder,
              cells: cells ?? [],
            ),
          ),
          if (footer != null)
            Padding(padding: const EdgeInsets.all(16), child: footer),
        ],
      );
    }

    return Container(
      width: width ?? 280,
      height: double.infinity,
      color: backgroundColor ?? context.colorScheme.background,
      child: content,
    );
  }
}

/// An entry of a [MyDrawerWidget] or [MyDrawer].
class MyDrawerItem {
  /// Creates a [MyDrawerItem].
  MyDrawerItem({this.title, this.icon, this.content});

  /// The text of the item.
  final String? title;

  /// A widget shown at the start of the item, such as an icon.
  final Widget? icon;

  /// A widget shown as the item's title instead of [title].
  final Widget? content;
}
