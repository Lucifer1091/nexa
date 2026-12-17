import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:nexa_core/nexa_core.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../../builders/focusable_control_builder.dart';
import '../../common/my_decorator.dart';
import '../../common/my_gesture_detector.dart';
import '../checkbox/my_check_box.dart';
import '../error/my_error.dart';
import '../loading/indicators/my_loader_options.dart';
import '../loading/my_loader.dart';
import '../text/my_text.dart';

/// How a [MyTableColumn] is pinned within a [MyTable].
enum MyTableColumnFixed {
  /// The column is pinned to the reading-start edge: the left in
  /// left-to-right text, the right in right-to-left text.
  start,

  /// The column is pinned to the reading-end edge: the right in
  /// left-to-right text, the left in right-to-left text.
  end,

  /// The column is not pinned and scrolls with the table.
  none,
}

/// The horizontal alignment of the content of a [MyTableColumn].
enum MyTableColumnAlign {
  /// Content is aligned to the reading start: the left in left-to-right
  /// text, the right in right-to-left text.
  start,

  /// Content is centered.
  center,

  /// Content is aligned to the reading end: the right in left-to-right
  /// text, the left in right-to-left text.
  end,
}

/// Signature of a callback that is called when the cell of [col] in row
/// [rowIndex] is tapped, with the data of that [row].
typedef MyOnCellTap = void Function(int rowIndex, Json? row, MyTableColumn col);

/// Signature of a callback that is called when the table body scrolls.
typedef MyOnScroll = void Function(ScrollController controller);

/// Signature of a callback that receives the currently selected rows.
typedef MyOnSelect = void Function(List<dynamic>? data);

/// Signature of a callback that is called when the row at [index] is checked
/// or unchecked.
typedef MyOnRowSelect = void Function(int index, bool checked);

/// Signature of a function that tells whether the row at [index] can be
/// selected.
typedef MySelectableFunc = bool Function(int index, Json? row);

/// Signature of a function that tells whether the row at [index] is selected.
typedef MyRowCheckFunc = bool Function(int index, Json row);

/// Describes one column of a [MyTable].
class MyTableColumn {
  /// Creates a [MyTableColumn].
  MyTableColumn({
    this.title,
    this.field,
    this.width,
    this.fixed = MyTableColumnFixed.none,
    this.ellipsis,
    this.ellipsisTitle,
    this.cellBuilder,
    this.align = MyTableColumnAlign.start,
    this.sortable = false,
    this.selection,
    this.selectable,
    this.checked,
  });

  /// Whether the cells of this column show a selection checkbox.
  ///
  /// Only one column of a table may have a selection. Ignored for cells that
  /// have a [cellBuilder].
  bool? selection;

  /// The text shown in the header cell.
  String? title;

  /// The key into the row data whose value is shown in the cells.
  String? field;

  /// The width of the column in logical pixels.
  ///
  /// When null the column shares the remaining width with the other columns.
  double? width;

  /// Whether the column is pinned to the start or end edge of the table.
  MyTableColumnFixed? fixed;

  /// Whether overflowing cell text is cut with an ellipsis instead of being
  /// left visible.
  bool? ellipsis;

  /// Whether an overflowing header text is cut with an ellipsis.
  bool? ellipsisTitle;

  /// Builds the content of the cells instead of showing the row value.
  ///
  /// The index passed to the builder is the row index.
  IndexedWidgetBuilder? cellBuilder;

  /// The horizontal alignment of the cell content.
  MyTableColumnAlign? align;

  /// Whether the header shows sort arrows that sort the table data by this
  /// column.
  ///
  /// Tapping the arrows cycles through ascending, descending and the original
  /// order. Only the displayed order changes: the [MyTable.data] list is not
  /// modified, and row indices passed to callbacks and builders stay indices
  /// into it.
  bool? sortable;

  /// Whether the row at an index can be selected.
  ///
  /// Only used when [selection] is true. Rows are selectable by default.
  MySelectableFunc? selectable;

  /// Whether the row at an index is initially selected.
  MyRowCheckFunc? checked;

  /// The width of the column in logical pixels, or null if it has none.
  double? get widthPx => width;
}

/// Describes the empty state of a table with an image and a text.
class MyTableEmpty {
  /// Creates a [MyTableEmpty].
  MyTableEmpty({this.assetUrl, this.text});

  /// The URL of the asset shown for the empty state.
  String? assetUrl;

  /// The text shown for the empty state.
  String? text;
}

/// A table with a header, optional sorting, selection, fixed columns and a
/// loading and empty state.
///
/// Rows are plain maps; each [MyTableColumn.field] selects the value shown in
/// a column.
///
/// Header cells are headers for screen readers. A sortable header is a
/// button that can be focused and activated with the keyboard; it announces
/// its sort state (see [sortSemanticsValue]). The selection checkboxes are
/// labelled (see [selectAllSemanticsLabel] and [selectRowSemanticsLabel]),
/// the select-all checkbox is mixed while some rows are selected, and checked
/// rows are selected. The loading and empty states are live regions. Rows are
/// dense: they are `rowHeight + 16` high (38 by default), so give a
/// [rowHeight] of 32 or more for 48 pixel touch targets.
///
/// ```dart
/// MyTable(
///   columns: [
///     MyTableColumn(title: 'Name', field: 'name'),
///     MyTableColumn(title: 'Age', field: 'age', sortable: true),
///   ],
///   data: [
///     {'name': 'Ann', 'age': 31},
///     {'name': 'Bob', 'age': 27},
///   ],
/// )
/// ```
class MyTable extends StatefulWidget {
  /// Creates a [MyTable] that shows [data] in [columns].
  const MyTable({
    required this.columns,
    super.key,
    this.bordered,
    this.data,
    this.empty,
    this.height,
    this.rowHeight,
    this.loading = false,
    this.loadingWidget,
    this.showHeader = true,
    this.stripe = false,
    this.backgroundColor,
    this.width,
    this.defaultSort,
    this.onCellTap,
    this.onScroll,
    this.onSelect,
    this.onRowSelect,
    this.sortSemanticsValue,
    this.selectAllSemanticsLabel,
    this.selectRowSemanticsLabel,
  });

  /// Builds what screen readers announce as the sort state of a sortable
  /// header: `ascending` is true or false while the column is sorted in that
  /// direction and null while it is not sorted.
  ///
  /// Defaults to `Sorted ascending`, `Sorted descending` and `Not sorted`.
  final String Function(bool? ascending)? sortSemanticsValue;

  /// What screen readers announce for the select-all checkbox in the header
  /// of the selection column. Defaults to `Select all rows`.
  final String? selectAllSemanticsLabel;

  /// Builds what screen readers announce for the checkbox of the row at
  /// [index] (an index into [data]). Defaults to `Select row 1` for the
  /// first row.
  final String Function(int index)? selectRowSemanticsLabel;

  /// Whether a vertical border is drawn between the columns.
  final bool? bordered;

  /// The columns of the table.
  ///
  /// At most one column may have a selection.
  final List<MyTableColumn> columns;

  /// The rows of the table.
  ///
  /// The table never modifies this list: sorting by a sortable column only
  /// changes the displayed order. Row indices passed to callbacks and builders
  /// are indices into this list.
  final List<Json>? data;

  /// The widget shown when [data] is null or empty.
  ///
  /// Defaults to the standard empty state widget.
  final Widget? empty;

  /// The height of the scrolling table body, below the header.
  ///
  /// When null the body is as tall as its rows, but no taller than the space
  /// the parent leaves below the header when it bounds the height. Only the
  /// rows in view are built, so give large tables a height or a parent with a
  /// bounded height; with neither every row is built.
  final double? height;

  /// The height of the content of each row in logical pixels, before padding.
  ///
  /// Defaults to 22.
  final double? rowHeight;

  /// Whether a loading indicator is shown instead of the rows.
  final bool? loading;

  /// The widget shown while [loading] is true.
  ///
  /// Defaults to a small loader.
  final Widget? loadingWidget;

  /// Whether the header row is shown.
  ///
  /// Defaults to true.
  final bool? showHeader;

  /// Whether every other row has a tinted background.
  final bool? stripe;

  /// The background color of the table.
  ///
  /// Defaults to the theme background color.
  final Color? backgroundColor;

  /// The width of the table.
  ///
  /// Defaults to the maximum width the parent allows, or the width of the
  /// screen when the parent does not bound the width.
  final double? width;

  /// The field of the column the rows are initially sorted by, ascending.
  ///
  /// The column's ascending sort arrow is highlighted and the rows are shown
  /// in ascending order of that field; [data] itself is not modified.
  final String? defaultSort;

  /// Called with the row index, row data and column when a data cell is tapped.
  final MyOnCellTap? onCellTap;

  /// Called with the controller of the table body when it scrolls
  /// vertically.
  ///
  /// With pinned columns this is the controller of the unpinned columns'
  /// rows; the pinned columns scroll in step with it.
  final MyOnScroll? onScroll;

  /// Called with the selected rows whenever the selection changes.
  final MyOnSelect? onSelect;

  /// Called with the row index and its new state when a row is checked or
  /// unchecked.
  final MyOnRowSelect? onRowSelect;

  @override
  State<MyTable> createState() => MyTableState();
}

/// The narrowest width given to a column without its own width when the
/// table scrolls horizontally.
const double _kMinUnsizedColumnWidth = 100;

/// The state of a [MyTable].
class MyTableState extends State<MyTable> {
  bool? _sortable;
  String? _sortKey;
  int _hasChecked = 0;
  int _totalSelectable = 0;
  bool _checkAll = false;
  late MyTableColumn _selectableColumn;
  late List<bool> _checkedList;

  /// The indices into [MyTable.data] in display order.
  List<int> _order = const <int>[];

  /// The display position of each index into [MyTable.data]; the inverse of
  /// [_order].
  List<int> _positionOf = const <int>[];

  List<MyTableColumn> _startColumns = const [];
  List<MyTableColumn> _noneColumns = const [];
  List<MyTableColumn> _endColumns = const [];

  /// Scrolls the rows of the unpinned columns; passed to [MyTable.onScroll].
  final _scrollController = ScrollController();

  /// Scroll the rows of the start- and end-pinned columns in step with
  /// [_scrollController].
  final _startController = ScrollController();
  final _endController = ScrollController();
  bool _syncing = false;

  @override
  void dispose() {
    _scrollController.dispose();
    _startController.dispose();
    _endController.dispose();
    super.dispose();
  }

  /// Moves the other row lists to the vertical offset of [source].
  void _syncScroll(ScrollController source) {
    if (_syncing || !source.hasClients) return;
    final offset = source.offset;
    _syncing = true;
    try {
      for (final controller in [
        _scrollController,
        _startController,
        _endController,
      ]) {
        if (!identical(controller, source) &&
            controller.hasClients &&
            controller.offset != offset) {
          controller.jumpTo(offset);
        }
      }
    } finally {
      _syncing = false;
    }
  }

  AlignmentGeometry _getVerticalAlign(MyTableColumnAlign x) {
    var xPos = 0.0;
    switch (x) {
      case MyTableColumnAlign.start:
        xPos = -1;
      case MyTableColumnAlign.center:
        xPos = 0;
      case MyTableColumnAlign.end:
        xPos = 1;
    }
    return AlignmentDirectional(xPos, 0);
  }

  List<MyTableColumn> _getColumns(MyTableColumnFixed fixed) {
    return widget.columns.where((col) => col.fixed == fixed).toList();
  }

  /// Wraps [cell] to the width of [column]: its own width when set, else
  /// [unsizedWidth] when the table scrolls horizontally (an [Expanded] has no
  /// bounded width to fill there), else an even share of the row.
  Widget _sizedCell(MyTableColumn column, Widget cell, double? unsizedWidth) {
    final width = column.width ?? unsizedWidth;
    if (width != null) return SizedBox(width: width, child: cell);
    return Expanded(child: cell);
  }

  /// The width of a column without its own width when the columns overflow
  /// [tableWidth] and the table scrolls horizontally.
  double _unsizedColumnWidth(double tableWidth) {
    final unsized = widget.columns.where((col) => col.width == null).length;
    if (unsized == 0) return 0;
    final remaining = tableWidth - _getColumnsWidth();
    return math.max(remaining / unsized, _kMinUnsizedColumnWidth);
  }

  /// The height of a header or data row: the row content plus its padding.
  double get _rowExtent => (widget.rowHeight ?? 22) + 16;

  /// Whether data rows are shown rather than the loading or empty state.
  bool get _hasRows => !(widget.loading ?? false) && _notEmptyData();

  /// Whether [column] draws the thick border next to the scrolling columns:
  /// after the last start-pinned column and before the first end-pinned one.
  bool _isFixedBorder(MyTableColumn column) {
    return switch (column.fixed) {
      MyTableColumnFixed.start => identical(column, _startColumns.lastOrNull),
      MyTableColumnFixed.end => identical(column, _endColumns.firstOrNull),
      _ => false,
    };
  }

  /// The header row of [columns].
  Widget _buildHeaderRow(List<MyTableColumn> columns, double? unsizedWidth) {
    return Row(
      children: [
        for (final column in columns)
          _sizedCell(
            column,
            _getCell(column, true, null, 0, _isFixedBorder(column)),
            unsizedWidth,
          ),
      ],
    );
  }

  /// The data row shown at [position] with the cells of [columns].
  Widget _buildDataRow(
    BuildContext context,
    int position,
    List<MyTableColumn> columns,
    double? unsizedWidth,
  ) {
    final index = _order[position];
    final data = widget.data![index];
    final selectable = widget.columns.any((col) => col.selection ?? false);
    final Widget row = ColoredBox(
      // Keyed by data index so the row's state follows it when sorting.
      key: selectable ? null : ValueKey<int>(index),
      color: (widget.stripe ?? false) && position.isEven
          ? context.colorScheme.secondary.scaleAlpha(0.5)
          : context.colorScheme.background,
      child: Row(
        children: [
          for (final column in columns)
            _sizedCell(
              column,
              _getCell(column, false, data, index, _isFixedBorder(column)),
              unsizedWidth,
            ),
        ],
      ),
    );
    if (!selectable) return row;
    return Semantics(
      key: ValueKey<int>(index),
      container: true,
      selected: _checkedList[index],
      child: row,
    );
  }

  /// A lazily built, [height] high list of the data rows with the cells of
  /// [columns], scrolled by [controller].
  Widget _buildRowList(
    List<MyTableColumn> columns,
    ScrollController controller,
    double height,
    double? unsizedWidth,
  ) {
    return SizedBox(
      height: height,
      child: ListView.builder(
        controller: controller,
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.zero,
        itemExtent: _rowExtent,
        itemCount: _order.length,
        findChildIndexCallback: (key) {
          if (key is! ValueKey<int>) return null;
          final index = key.value;
          return index < _positionOf.length ? _positionOf[index] : null;
        },
        itemBuilder: (context, position) =>
            _buildDataRow(context, position, columns, unsizedWidth),
      ),
    );
  }

  /// The loading or empty state, in a [MyTable.height] high box when set.
  Widget _buildPlaceholder() {
    // Announced by screen readers when it appears.
    final placeholder = Semantics(
      container: true,
      liveRegion: true,
      child: (widget.loading ?? false) ? _getLoader() : _getEmpty(),
    );
    final height = widget.height;
    if (height == null) return placeholder;
    return SizedBox(
      height: height,
      child: SingleChildScrollView(child: placeholder),
    );
  }

  /// The height of the scrolling body: [MyTable.height] when set, else the
  /// height of all rows, limited to the space the parent leaves below the
  /// header when it bounds the height.
  double _bodyHeight(BoxConstraints constraints, double headerHeight) {
    final height = widget.height;
    if (height != null) return height;
    final content = _order.length * _rowExtent;
    if (!constraints.hasBoundedHeight) return content;
    return math.max(0, math.min(content, constraints.maxHeight - headerHeight));
  }

  Widget _getCell(
    MyTableColumn column,
    bool isHeader,
    Object? data,
    int index,
    bool fixedBorder,
  ) {
    final String title = isHeader
        ? (column.title ?? '')
        : ((data as Map?)?[column.field]?.toString() ?? '');
    final ellipsis =
        (isHeader ? column.ellipsisTitle : column.ellipsis) ?? false;
    final sortable = column.sortable ?? false;

    final halfBorder = BorderSide(
      width: 0.5,
      color: context.colorScheme.border,
    );
    final doubleBorder = BorderSide(
      width: 2,
      color: context.colorScheme.border,
    );

    var topBorder = BorderSide.none,
        endBorder = BorderSide.none,
        startBorder = BorderSide.none;

    final bottomBorder = halfBorder;

    if (widget.bordered ?? false) endBorder = halfBorder;

    if (fixedBorder && column.fixed == MyTableColumnFixed.start) {
      endBorder = doubleBorder;
    }

    if (fixedBorder && column.fixed == MyTableColumnFixed.end) {
      startBorder = doubleBorder;
    }

    final text = _getCellText(
      column,
      title,
      ellipsis,
      isHeader,
      sortable,
      index,
    );

    var content = text;

    if ((column.selection ?? false) && column.cellBuilder == null) {
      Widget? checkBox;

      if (_notEmptyData()) {
        final enable =
            column.selectable?.call(index, widget.data?[index]) ?? true;

        final MyCheckbox box = MyCheckbox(
          id: 'index:$index',
          checked: _checkedList[index],
          enabled: enable,
          customIconBuilder: (context, checked) {
            if (checked ?? false) {
              return Icon(
                Icons.check_box_rounded,
                size: 16,
                color: context.colorScheme.primary,
              );
            }
            return Icon(
              Icons.check_box_outline_blank_rounded,
              size: 16,
              color: enable
                  ? context.colorScheme.foreground.scaleAlpha(0.5)
                  : context.colorScheme.muted,
            );
          },
          onChanged: (checked) => _toggleRow(index, checked ?? false),
        );
        checkBox = Semantics(
          container: true,
          label:
              widget.selectRowSemanticsLabel?.call(index) ??
              'Select row ${index + 1}',
          checked: _checkedList[index],
          enabled: enable,
          onTap: enable ? () => _toggleRow(index, !_checkedList[index]) : null,
          excludeSemantics: true,
          child: box,
        );
      }

      if (isHeader) {
        final partial = _hasChecked > 0 && _hasChecked < _totalSelectable;
        final MyCheckbox box = MyCheckbox(
          id: 'header',
          checked: _checkAll,
          customIconBuilder: (context, checked) {
            if (_hasChecked == 0 || _totalSelectable == 0) {
              return Icon(
                Icons.check_box_outline_blank_rounded,
                size: 16,
                color: context.colorScheme.foreground.scaleAlpha(0.5),
              );
            }
            final allCheck = _hasChecked >= _totalSelectable;
            final halfSelected =
                _hasChecked > 0 && _hasChecked < _totalSelectable;
            return getAllIcon(allCheck, halfSelected);
          },
          onChanged: (checked) => _toggleAll(checked ?? false),
        );
        checkBox = Semantics(
          container: true,
          label: widget.selectAllSemanticsLabel ?? 'Select all rows',
          checked: _checkAll && !partial,
          mixed: partial,
          enabled: true,
          onTap: () => _toggleAll(!_checkAll),
          excludeSemantics: true,
          child: box,
        );
      }

      content = Row(children: [?checkBox, text]);
    }

    final Widget cell = DecoratedBox(
      decoration: BoxDecoration(
        border: BorderDirectional(
          top: topBorder,
          end: endBorder,
          bottom: bottomBorder,
          start: startBorder,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: SizedBox(
          height: widget.rowHeight ?? 22,
          child: Align(
            alignment: _getVerticalAlign(column.align!),
            child: content,
          ),
        ),
      ),
    );

    if (isHeader) {
      if (!sortable) {
        return Semantics(container: true, header: true, child: cell);
      }
      final bool? ascending = _sortKey == column.field ? _sortable : null;
      // The semantics wrap the control's gesture detector, whose tap becomes
      // the action of this labelled node (a second onTap here would split it
      // off as an unlabelled node).
      return Semantics(
        container: true,
        header: true,
        button: true,
        label: title,
        value:
            widget.sortSemanticsValue?.call(ascending) ??
            switch (ascending) {
              true => 'Sorted ascending',
              false => 'Sorted descending',
              null => 'Not sorted',
            },
        // The title and the sort arrows are read through the label and
        // value; a selection checkbox in the header stays its own node.
        child: MyFocusableControlBuilder(
          onPressed: () => _toggleSort(column),
          builder: (context, control) => MyDecorator(
            focused: control.showFocusHighlight,
            // Drawn inside the cell, which sits flush against its neighbors.
            offset: -3,
            radius: BorderRadius.zero,
            child: cell,
          ),
        ),
      );
    }

    final onCellTap = widget.onCellTap;
    if (onCellTap == null) return cell;
    return GestureDetector(
      onTap: () => onCellTap(index, data as Json?, column),
      child: cell,
    );
  }

  Widget _getCellText(
    MyTableColumn column,
    String title,
    bool ellipsis,
    bool isHeader,
    bool sortable,
    int index,
  ) {
    final overflow = ellipsis ? TextOverflow.ellipsis : TextOverflow.visible;
    final titleWidget = MyText(
      title,
      maxLines: 1,
      overflow: overflow,
      style: isHeader
          ? context.textTheme.bodyMedium.copyWith(fontWeight: FontWeight.w600)
          : context.textTheme.bodyMedium,
    );

    if (isHeader) {
      final selectColor = context.colorScheme.primary;
      final unSelectColor = context.colorScheme.foreground.withValues(
        alpha: 0.5,
      );
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Flexible so a narrow column shrinks (or ellipsizes) the title
          // instead of overflowing next to the sort arrows.
          Flexible(
            child: sortable
                ? ExcludeSemantics(child: titleWidget)
                : titleWidget,
          ),
          Visibility(
            visible: isHeader && sortable,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 4),
              // The whole header cell is the sort button; this keeps the
              // arrows tappable on their own as before.
              child: MyGestureDetector(
                excludeFromSemantics: true,
                onTap: () => _toggleSort(column),
                child: CustomPaint(
                  size: const Size(16, 16),
                  painter: _ChevronPainter(
                    upColor: (_sortable ?? false) && (_sortKey == column.field)
                        ? selectColor
                        : unSelectColor,
                    downColor:
                        (_sortable == false) && (_sortKey == column.field)
                        ? selectColor
                        : unSelectColor,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (column.cellBuilder != null) {
      return Builder(builder: (_) => column.cellBuilder!(context, index));
    }

    return titleWidget;
  }

  /// Cycles the sort of [column]: ascending, descending, unsorted.
  void _toggleSort(MyTableColumn column) {
    setState(() {
      if (_sortKey != column.field) {
        _sortable = true;
      } else {
        if (_sortable == false) {
          _sortable = null;
        } else {
          _sortable = !(_sortable ?? false);
        }
      }
      _sortKey = column.field;
      _sortRows(column.field);
    });
  }

  /// Checks or unchecks the row at [index] and reports the selection.
  void _toggleRow(int index, bool checked) {
    if (_checkedList[index] == checked) return;
    setState(() {
      _checkedList[index] = checked;
      if (checked) {
        _hasChecked += 1;
      } else {
        _hasChecked -= 1;
      }
      _checkAll = _hasChecked == _totalSelectable;
      final selectList = <Json>[];
      for (var i = 0; i < _checkedList.length; i++) {
        if (_checkedList[i]) {
          selectList.add(widget.data![i]);
        }
      }
      widget.onSelect?.call(selectList);
      widget.onRowSelect?.call(index, checked);
    });
  }

  /// Checks or unchecks every selectable row and reports the selection.
  void _toggleAll(bool checked) {
    setState(() {
      if (!_notEmptyData() && checked) {
        _hasChecked = _totalSelectable = 1;
      }
      _checkAll = checked;
      _hasChecked = checked ? _totalSelectable : 0;
      final data = widget.data ?? const <Json>[];
      final selectList = <Json>[];
      for (var i = 0; i < data.length; i++) {
        if (_isSelectable(i, data[i])) {
          _checkedList[i] = checked;
        }
        // Rows that can't be selected keep their state.
        if (_checkedList[i]) selectList.add(data[i]);
      }
      widget.onSelect?.call(selectList);
    });
  }

  double _getColumnsWidth() {
    var width = 0.0;
    for (final column in widget.columns) {
      width += column.width ?? 0;
    }
    return width;
  }

  /// Rebuilds [_order] for the current sort state of [field]: ascending
  /// when [_sortable] is true, descending when false, and the original order
  /// when null. Rows whose values do not compare keep their relative order.
  void _sortRows(String? field) {
    final data = widget.data ?? const <Json>[];
    final order = List<int>.generate(data.length, (i) => i);
    final ascending = _sortable;
    if (ascending != null && field != null) {
      order.sort((a, b) {
        final Object? aValue = data[a][field];
        final Object? bValue = data[b][field];
        // Nulls go last whatever the direction.
        if (aValue == null || bValue == null) {
          if (aValue == null && bValue == null) return a.compareTo(b);
          return aValue == null ? 1 : -1;
        }
        final result = _compareValues(aValue, bValue);
        if (result != 0) return ascending ? result : -result;
        return a.compareTo(b);
      });
    }
    _order = order;
    final positionOf = List<int>.filled(order.length, 0);
    for (var position = 0; position < order.length; position++) {
      positionOf[order[position]] = position;
    }
    _positionOf = positionOf;
  }

  /// A total order over non-null cell values: numbers first, compared
  /// numerically; then other values grouped by type, compared by their own
  /// order when [Comparable] and by their string form otherwise.
  static int _compareValues(Object aValue, Object bValue) {
    if (aValue is num && bValue is num) return aValue.compareTo(bValue);
    if (aValue is num) return -1;
    if (bValue is num) return 1;
    final aType = _typeKey(aValue);
    final bType = _typeKey(bValue);
    if (aType != bType) return aType.compareTo(bType);
    if (aValue is Comparable) {
      try {
        return aValue.compareTo(bValue);
      } on Object {
        // Not comparable after all: use the string form.
      }
    }
    return aValue.toString().compareTo(bValue.toString());
  }

  static String _typeKey(Object value) =>
      value is String ? 'String' : value.runtimeType.toString();

  bool _notEmptyData() {
    return widget.data != null && widget.data!.isNotEmpty;
  }

  @override
  void initState() {
    super.initState();
    _sortKey = widget.defaultSort;
    _sortable = widget.defaultSort != null;
    _scrollController.addListener(() {
      _syncScroll(_scrollController);
      widget.onScroll?.call(_scrollController);
    });
    _startController.addListener(() => _syncScroll(_startController));
    _endController.addListener(() => _syncScroll(_endController));
    _initColumns();
  }

  @override
  void didUpdateWidget(covariant MyTable oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Keep the selection across rebuilds; reset it only for new data.
    if (!identical(oldWidget.data, widget.data) ||
        oldWidget.data?.length != _checkedList.length ||
        oldWidget.columns.length != widget.columns.length) {
      _initColumns();
    } else {
      // The same list may have been changed in place: sort it again.
      _sortRows(_sortKey);
    }
  }

  bool _isSelectable(int index, Json row) =>
      _selectableColumn.selectable?.call(index, row) ?? true;

  void _initColumns() {
    _totalSelectable = 0;
    _hasChecked = 0;
    _checkedList = List.generate(widget.data?.length ?? 0, (index) => false);
    // Keep the active sort (or defaultSort) applied to the new data.
    _sortRows(_sortKey);
    final columns = widget.columns.where((col) => col.selection ?? false);

    if (columns.length > 1) {
      throw FlutterError('Selectable column must be only one');
    }

    if (widget.data != null && columns.isNotEmpty) {
      _selectableColumn = columns.first;
      final data = widget.data!;
      for (var i = 0; i < data.length; i++) {
        final check = _selectableColumn.checked?.call(i, data[i]) ?? false;
        final selectable = _isSelectable(i, data[i]);
        _checkedList[i] = check;
        // Only rows the user can toggle count towards the select-all state.
        if (selectable) {
          _totalSelectable++;
          if (check) _hasChecked++;
        }
      }
    }
  }

  Widget _getEmpty() {
    return Visibility(
      visible: widget.data == null || widget.data!.isEmpty,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 38),
          child: widget.empty ?? const MyError.empty(),
        ),
      ),
    );
  }

  Widget _getLoader() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 64),
        child: widget.loadingWidget ?? const MyLoader(size: MyLoaderSize.small),
      ),
    );
  }

  /// Returns the icon of the select-all checkbox.
  ///
  /// The icon is checked when [checked] is true and indeterminate when
  /// [halfSelected] is true.
  Widget getAllIcon(bool checked, bool halfSelected) {
    return Icon(
      checked
          ? Icons.check_box_rounded
          : halfSelected
          ? Icons.indeterminate_check_box_rounded
          : Icons.check_box_outline_blank_rounded,
      size: 16,
      color: (checked || halfSelected)
          ? context.colorScheme.primary
          : context.colorScheme.foreground,
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: _buildLayout);

  Widget _buildLayout(BuildContext context, BoxConstraints constraints) {
    _startColumns = _getColumns(MyTableColumnFixed.start);
    _noneColumns = _getColumns(MyTableColumnFixed.none);
    _endColumns = _getColumns(MyTableColumnFixed.end);

    final width =
        widget.width ??
        (constraints.hasBoundedWidth
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width);
    final showHeader = widget.showHeader ?? true;
    final bodyHeight = _bodyHeight(constraints, showHeader ? _rowExtent : 0);
    final background = widget.backgroundColor ?? context.colorScheme.background;

    if (_startColumns.isNotEmpty || _endColumns.isNotEmpty) {
      return _buildPinnedTable(width, showHeader, bodyHeight, background);
    }

    final columns = widget.columns;
    // Columns wider than the table scroll horizontally; an unsized column
    // then has no width to share and gets its own.
    final scrolls = width < _getColumnsWidth();
    final unsizedWidth = scrolls ? _unsizedColumnWidth(width) : null;
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showHeader) _buildHeaderRow(columns, unsizedWidth),
        if (_hasRows)
          _buildRowList(columns, _scrollController, bodyHeight, unsizedWidth)
        else
          _buildPlaceholder(),
      ],
    );

    if (!scrolls) {
      return Container(width: width, color: background, child: content);
    }

    var contentWidth = 0.0;
    for (final column in columns) {
      contentWidth += column.width ?? unsizedWidth!;
    }
    return Container(
      width: width,
      color: background,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const ClampingScrollPhysics(),
        child: SizedBox(width: contentWidth, child: content),
      ),
    );
  }

  /// A table with columns pinned to the start or end.
  ///
  /// The pinned columns and the horizontally scrolling columns between them
  /// each have their own lazy row list; the lists' vertical scroll offsets are
  /// kept in sync.
  Widget _buildPinnedTable(
    double width,
    bool showHeader,
    double bodyHeight,
    Color background,
  ) {
    final cellWidth = width / widget.columns.length;
    double groupWidth(List<MyTableColumn> columns) {
      var sum = 0.0;
      for (final column in columns) {
        sum += column.width ?? cellWidth;
      }
      return sum;
    }

    final hasRows = _hasRows;
    Widget group(List<MyTableColumn> columns, ScrollController controller) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showHeader) _buildHeaderRow(columns, cellWidth),
          if (hasRows)
            _buildRowList(columns, controller, bodyHeight, cellWidth),
        ],
      );
    }

    final startWidth = groupWidth(_startColumns);
    final endWidth = groupWidth(_endColumns);
    final noneWidth = groupWidth(_noneColumns);
    final viewportWidth = math.max(0.0, width - startWidth - endWidth);

    return Container(
      width: width,
      color: background,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_startColumns.isNotEmpty)
                SizedBox(
                  width: startWidth,
                  child: group(_startColumns, _startController),
                ),
              if (_noneColumns.isNotEmpty)
                SizedBox(
                  width: math.min(noneWidth, viewportWidth),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const ClampingScrollPhysics(),
                    child: SizedBox(
                      width: noneWidth,
                      child: group(_noneColumns, _scrollController),
                    ),
                  ),
                ),
              if (_endColumns.isNotEmpty)
                SizedBox(
                  width: endWidth,
                  child: group(_endColumns, _endController),
                ),
            ],
          ),
          if (!hasRows) _buildPlaceholder(),
        ],
      ),
    );
  }
}

class _ChevronPainter extends CustomPainter {
  _ChevronPainter({required this.upColor, required this.downColor});

  final Color upColor;
  final Color downColor;

  @override
  void paint(Canvas canvas, Size size) {
    final upPaint = Paint()
      ..color = upColor
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final clientX = size.width;
    final clientY = size.height;
    final centerX = clientX / 2;
    final centerY = clientY / 2;

    final upPath = Path()
      ..moveTo(3.6, centerY - 1.8)
      ..lineTo(centerX, 2)
      ..lineTo(clientX - 3.6, centerY - 1.8);

    final downPaint = Paint()
      ..color = downColor
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final downPath = Path()
      ..moveTo(3.6, centerY + 1.8)
      ..lineTo(centerX, clientY - 2)
      ..lineTo(clientX - 3.6, centerY + 1.8);

    canvas
      ..drawPath(upPath, upPaint)
      ..drawPath(downPath, downPaint);
  }

  @override
  bool shouldRepaint(covariant _ChevronPainter oldDelegate) {
    return oldDelegate.upColor != upColor || oldDelegate.downColor != downColor;
  }
}
