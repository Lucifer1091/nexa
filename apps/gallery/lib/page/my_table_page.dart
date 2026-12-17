import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_gallery/nexa_catalog.dart';

import '../base/example_widget.dart';

class MyTablePage extends StatelessWidget {
  const MyTablePage({super.key});

  List<Json> _getData(int index) {
    var data = <Json>[];
    for (var i = 0; i < 10; i++) {
      if (i == index) {
        data.add({
          'title1': 'Content Content Content Content',
          'title2': 'Content',
          'title3': 'Content',
          'title4': 'Content',
        });
      } else {
        data.add({
          'title1': 'Content',
          'title2': 'Content',
          'title3': 'Content',
          'title4': 'Content',
        });
      }
    }
    return data;
  }

  List<Json> _getData2() {
    var data = <Json>[];
    for (var i = 0; i < 10; i++) {
      if (i == 0) {
        data.add({
          'title1': 'Horizontal tiled content not omitted',
          'title2': 'Horizontal tiled content not omitted',
          'title3': 'Horizontal tiled content not omitted',
        });
      } else {
        data.add({
          'title1': 'Content',
          'title2': 'Content',
          'title3': 'Content',
        });
      }
    }
    return data;
  }

  @override
  Widget build(BuildContext context) {
    return ExamplePage(
      title: myTitle(context),
      desc: 'Tables are commonly used to display multiple data sets with similar structures, facilitating organization, comparison, and analysis. They also allow for data searching, filtering, and sorting. Generally, they consist of three parts: a header, data rows, and a footer.',
      exampleCodeGroup: 'table',
      children: [
        ExampleModule(
          title: 'Component Types',
          children: [
            ExampleItem(desc: 'Basic Table', builder: _basicTable),
            ExampleItem(desc: 'Sortable Table', builder: _sortableTable),
            ExampleItem(
              desc: 'Table with Text Buttons',
              builder: _operationBtnTable,
            ),
            ExampleItem(
              desc: 'Table with Icon Buttons',
              builder: _operationIconTable,
              padding: const EdgeInsets.only(top: 16),
            ),
            ExampleItem(
              desc: 'Fixed First Column Table',
              builder: _fixedFirstColTable,
            ),
            ExampleItem(
              desc: 'Fixed End Column Table',
              builder: _fixedEndColTable,
            ),
            ExampleItem(
              desc: 'Horizontal Tiled Scrollable Table',
              builder: _horizontalScrollTable,
            ),
          ],
        ),
        ExampleModule(
          title: 'Component Style',
          children: [
            ExampleItem(
              desc: 'Table Style with Zebra Stripe',
              builder: _stripeTable,
            ),
            ExampleItem(desc: 'Table Style with Border', builder: _borderTable),
          ],
        ),
        ExampleModule(
          title: 'Accessibility',
          children: [
            ExampleItem(
              desc: 'Headers are announced as headers; a sortable header is a keyboard-focusable button that reads its sort state; selection checkboxes are labelled and the select-all box is mixed while some rows are checked. A rowHeight of 32 gives 48 px rows.',
              center: false,
              ignoreCode: true,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              builder: (_) => const _AccessibleTableExample(),
            ),
          ],
        ),
      ],
      test: [
        ExampleItem(desc: 'Fixed Header', builder: _fixedHeaderTable),
        ExampleItem(
          desc: 'Fixed End Column + Scrolling Table',
          builder: _fixedScrollTable,
        ),
        ExampleItem(desc: 'Centered Table', builder: _centerTable),
        ExampleItem(desc: 'Empty Data Table', builder: _emptyTable),
        ExampleItem(desc: 'Loading Animation Table', builder: _loadingTable),
        ExampleItem(desc: 'Multi Selection Table', builder: _selectTable),
      ],
    );
  }

  Widget _basicTable(BuildContext context) {
    return MyTable(
      columns: [
        MyTableColumn(title: 'Title', field: 'title1', ellipsis: true),
        MyTableColumn(title: 'Title', field: 'title2'),
        MyTableColumn(title: 'Title', field: 'title3'),
        MyTableColumn(title: 'Title', field: 'title4'),
      ],
      data: _getData(9),
    );
  }

  Widget _sortableTable(BuildContext context) {
    return MyTable(
      columns: [
        MyTableColumn(
          title: 'Title',
          field: 'title1',
          ellipsis: true,
          sortable: true,
        ),
        MyTableColumn(title: 'Title', field: 'title2', sortable: true),
        MyTableColumn(title: 'Title', field: 'title3', sortable: true),
        MyTableColumn(title: 'Title', field: 'title4', sortable: true),
      ],
      data: _getData(9),
    );
  }

  Widget _operationBtnTable(BuildContext context) {
    return MyTable(
      columns: [
        MyTableColumn(title: 'Title', field: 'title1', ellipsis: true),
        MyTableColumn(title: 'Title', field: 'title2'),
        MyTableColumn(title: 'Title', field: 'title3'),
        MyTableColumn(
          title: 'Actions',
          field: 'title4',
          cellBuilder: (BuildContext context, int index) {
            // Wraps, so large text doesn't overflow the column.
            return Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              children: [
                MyButton(
                  text: 'Revise',
                  textStyle: context.textTheme.bodyMedium.copyWith(
                    color: context.colorScheme.primary,
                  ),
                  type: MyButtonType.text,
                  size: MyButtonSize.small,
                  padding: EdgeInsets.zero,
                  // Dense table row: keep the painted size.
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                MyButton(
                  text: 'Pass',
                  textStyle: context.textTheme.bodyMedium.copyWith(
                    color: context.colorScheme.primary,
                  ),
                  type: MyButtonType.text,
                  size: MyButtonSize.small,
                  padding: EdgeInsets.zero,
                  // Dense table row: keep the painted size.
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ],
            );
          },
        ),
      ],
      data: _getData(9),
    );
  }

  Widget _operationIconTable(BuildContext context) {
    return MyTable(
      columns: [
        MyTableColumn(title: 'Title', field: 'title1', ellipsis: true),
        MyTableColumn(title: 'Title', field: 'title2'),
        MyTableColumn(title: 'Title', field: 'title3'),
        MyTableColumn(
          title: 'Actions',
          field: 'title4',
          cellBuilder: (BuildContext context, int index) {
            // Wraps, so large text doesn't overflow the column.
            return Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              children: [
                MyButton(
                  iconWidget: Icon(
                    LucideIcons.upload,
                    color: context.colorScheme.primary,
                    size: 16,
                  ),
                  type: MyButtonType.ghost,
                  shape: MyButtonShape.square,
                  size: MyButtonSize.extraSmall,
                  padding: EdgeInsets.zero,
                  semanticLabel: 'Upload',
                  // Dense table row: keep the painted size.
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                MyButton(
                  iconWidget: Icon(
                    LucideIcons.pencilLine,
                    color: Colors.orange,
                    size: 16,
                  ),
                  type: MyButtonType.ghost,
                  shape: MyButtonShape.square,
                  size: MyButtonSize.extraSmall,
                  padding: EdgeInsets.zero,
                  semanticLabel: 'Edit',
                  // Dense table row: keep the painted size.
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                MyButton(
                  iconWidget: Icon(
                    LucideIcons.trash2,
                    color: context.colorScheme.destructive,
                    size: 16,
                  ),
                  type: MyButtonType.ghost,
                  shape: MyButtonShape.square,
                  size: MyButtonSize.extraSmall,
                  padding: EdgeInsets.zero,
                  semanticLabel: 'Delete',
                  // Dense table row: keep the painted size.
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ],
            );
          },
        ),
      ],
      data: _getData(9),
    );
  }

  Widget _fixedFirstColTable(BuildContext context) {
    return MyTable(
      columns: [
        MyTableColumn(title: 'Title', field: 'title1'),
        MyTableColumn(title: 'Title', field: 'title2'),
        MyTableColumn(title: 'Title', field: 'title3'),
        MyTableColumn(
          title: 'Title',
          field: 'title4',
          fixed: MyTableColumnFixed.start,
        ),
      ],
      data: _getData(10),
    );
  }

  Widget _fixedEndColTable(BuildContext context) {
    return MyTable(
      columns: [
        MyTableColumn(title: 'Title', field: 'title1'),
        MyTableColumn(title: 'Title', field: 'title2'),
        MyTableColumn(title: 'Title', field: 'title3'),
        MyTableColumn(
          title: 'Actions',
          field: 'title4',
          fixed: MyTableColumnFixed.end,
          cellBuilder: (BuildContext context, int index) {
            // Wraps, so large text doesn't overflow the column.
            return Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              children: [
                MyButton(
                  text: 'Revise',
                  textStyle: context.textTheme.bodyMedium.copyWith(
                    color: context.colorScheme.primary,
                  ),
                  type: MyButtonType.text,
                  size: MyButtonSize.small,
                  padding: EdgeInsets.zero,
                  // Dense table row: keep the painted size.
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                MyButton(
                  text: 'Pass',
                  textStyle: context.textTheme.bodyMedium.copyWith(
                    color: context.colorScheme.primary,
                  ),
                  type: MyButtonType.text,
                  size: MyButtonSize.small,
                  padding: EdgeInsets.zero,
                  // Dense table row: keep the painted size.
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ],
            );
          },
        ),
      ],
      data: _getData(10),
    );
  }

  Widget _horizontalScrollTable(BuildContext context) {
    return MyTable(
      columns: [
        MyTableColumn(title: 'Title', field: 'title1', width: 200),
        MyTableColumn(title: 'Title', field: 'title2', width: 200),
        MyTableColumn(title: 'Title', field: 'title3', width: 200),
        MyTableColumn(title: 'Title', field: 'title4', width: 200),
      ],
      data: _getData2(),
    );
  }

  Widget _stripeTable(BuildContext context) {
    return MyTable(
      stripe: true,
      columns: [
        MyTableColumn(title: 'Title', field: 'title1', ellipsis: true),
        MyTableColumn(title: 'Title', field: 'title2'),
        MyTableColumn(title: 'Title', field: 'title3'),
        MyTableColumn(title: 'Title', field: 'title4'),
      ],
      data: _getData(9),
    );
  }

  Widget _borderTable(BuildContext context) {
    return MyTable(
      bordered: true,
      columns: [
        MyTableColumn(title: 'Title', field: 'title1', ellipsis: true),
        MyTableColumn(title: 'Title', field: 'title2'),
        MyTableColumn(title: 'Title', field: 'title3'),
        MyTableColumn(title: 'Title', field: 'title4'),
      ],
      data: _getData(9),
    );
  }

  Widget _fixedHeaderTable(BuildContext context) {
    return MyTable(
      bordered: true,
      height: 240,
      columns: [
        MyTableColumn(title: 'Title', field: 'title1', ellipsis: true),
        MyTableColumn(title: 'Title', field: 'title2'),
        MyTableColumn(title: 'Title', field: 'title3'),
        MyTableColumn(title: 'Title', field: 'title4'),
      ],
      data: _getData(9),
    );
  }

  Widget _fixedScrollTable(BuildContext context) {
    return MyTable(
      columns: [
        MyTableColumn(title: 'Title', field: 'title1', width: 200),
        MyTableColumn(title: 'Title', field: 'title2', width: 160),
        MyTableColumn(title: 'Title', field: 'title3', width: 160),
        MyTableColumn(
          title: 'Title',
          field: 'title4',
          fixed: MyTableColumnFixed.end,
          cellBuilder: (BuildContext context, int index) {
            // Wraps, so large text doesn't overflow the column.
            return Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              children: [
                MyText(
                  'Revise',
                  style: TextStyle(
                    color: context.colorScheme.primary,
                    fontSize: 14,
                  ),
                ),
                MyText(
                  'Pass',
                  style: TextStyle(
                    color: context.colorScheme.primary,
                    fontSize: 14,
                  ),
                ),
              ],
            );
          },
        ),
      ],
      data: _getData2(),
    );
  }

  Widget _centerTable(BuildContext context) {
    return MyTable(
      bordered: true,
      columns: [
        MyTableColumn(
          title: 'Title',
          field: 'title1',
          align: MyTableColumnAlign.center,
        ),
        MyTableColumn(
          title: 'Title',
          field: 'title2',
          align: MyTableColumnAlign.center,
        ),
        MyTableColumn(
          title: 'Title',
          field: 'title3',
          align: MyTableColumnAlign.center,
        ),
        MyTableColumn(
          title: 'Title',
          field: 'title4',
          align: MyTableColumnAlign.center,
        ),
      ],
      data: _getData(10),
    );
  }

  Widget _emptyTable(BuildContext context) {
    return MyTable(
      bordered: true,
      columns: [
        MyTableColumn(title: 'Title', field: 'title1'),
        MyTableColumn(title: 'Title', field: 'title2'),
        MyTableColumn(title: 'Title', field: 'title3'),
        MyTableColumn(title: 'Title', field: 'title4'),
      ],
    );
  }

  Widget _loadingTable(BuildContext context) {
    return MyTable(
      bordered: true,
      loading: true,
      columns: [
        MyTableColumn(title: 'Title', field: 'title1'),
        MyTableColumn(title: 'Title', field: 'title2'),
        MyTableColumn(title: 'Title', field: 'title3'),
        MyTableColumn(title: 'Title', field: 'title4'),
      ],
    );
  }

  Widget _selectTable(BuildContext context) {
    return MyTable(
      data: _getData(10),
      columns: [
        MyTableColumn(
          width: 50,
          selection: true,
          checked: (index, row) {
            return index == 0;
          },
          selectable: (index, row) {
            return index % 2 == 0;
          },
        ),
        MyTableColumn(title: 'Title', field: 'title1'),
        MyTableColumn(title: 'Title', field: 'title2'),
        MyTableColumn(title: 'Title', field: 'title3'),
        MyTableColumn(title: 'Title', field: 'title4'),
      ],
    );
  }
}

class _AccessibleTableExample extends StatelessWidget {
  const _AccessibleTableExample();

  @override
  Widget build(BuildContext context) {
    return MyTable(
      rowHeight: 32,
      sortSemanticsValue: (ascending) => switch (ascending) {
        true => 'A to Z',
        false => 'Z to A',
        null => 'Unsorted',
      },
      selectRowSemanticsLabel: (index) => 'Select person ${index + 1}',
      columns: [
        MyTableColumn(field: 'select', selection: true, width: 64),
        MyTableColumn(title: 'Name', field: 'name', sortable: true),
        MyTableColumn(title: 'Role', field: 'role'),
      ],
      data: const [
        {'name': 'Ann', 'role': 'Design'},
        {'name': 'Bob', 'role': 'Engineering'},
        {'name': 'Cleo', 'role': 'Support'},
      ],
    );
  }
}
