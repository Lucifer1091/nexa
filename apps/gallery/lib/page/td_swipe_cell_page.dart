import 'package:material_ui/material_ui.dart';
import 'package:nexa_gallery/nexa_catalog.dart';

import '../base/example_widget.dart';

class TDSwipeCellPage extends StatelessWidget {
  const TDSwipeCellPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ExamplePage(
      title: myTitle(context),
      exampleCodeGroup: 'swipecell',
      desc: '用于承载列表中的更多操作，通过左右滑动来展示，按钮的宽度固定高度根据列表高度而变化。',
      children: [
        ExampleModule(
          title: 'Component Types',
          children: [
            ExampleItem(desc: '左滑单操作', builder: _buildSwiperCell),
            ExampleItem(desc: '左滑双操作', builder: _buildSwiperMuliCell),
            ExampleItem(desc: '左滑三操作', builder: _buildSwiper3Cell),
            ExampleItem(desc: '右滑单操作', builder: _buildSwiperRightCell),
            ExampleItem(desc: '左右滑操作', builder: _buildSwiperRightLeftCell),
            ExampleItem(desc: '带图标的滑动操作', builder: _buildSwiperIconCell),
            ExampleItem(desc: '带二次确认的操作', builder: _buildSwiperConfirmCell),
          ],
        ),
      ],
      test: const [],
    );
  }

  Widget _buildSwiperCell(BuildContext context) {
    // 屏幕宽度
    var screenWidth = MediaQuery.of(context).size.width;
    var list = [
      {'id': '1', 'title': '左滑操作', 'note': '辅助信息', 'description': ''},
      {
        'id': '2',
        'title': '左滑操作',
        'note': '辅助信息',
        'description': '一段很长很长的内容文字',
      },
    ];
    final cellLength = ValueNotifier<int>(list.length);
    return ValueListenableBuilder(
      valueListenable: cellLength,
      builder: (BuildContext context, value, Widget? child) {
        return MyCellGroup(
          cells: list
              .map(
                (e) => MyCell(
                  title: e['title'],
                  note: e['note'],
                  description: e['description'],
                ),
              )
              .toList(),
          builder: (context, cell, index) {
            return MySwipeCell(
              slidableKey: ValueKey(list[index]['id']),
              groupTag: 'test',
              onChange: (direction, open) {
                debugPrint('打开方向：$direction');
                debugPrint('打开转态$open');
              },
              end: MySwipeCellPanel(
                extentRatio: 60 / screenWidth,
                // dragDismissible: true,
                onDismissed: (context) {
                  list.removeAt(index);
                  cellLength.value = list.length;
                },
                children: [
                  MySwipeCellAction(
                    backgroundColor: MyColors.error.shade500,
                    label: '删除',
                    onPressed: (context) {
                      debugPrint('点击action');
                      debugPrint('${MySwipeCell.of(context)}');
                      list.removeAt(index);
                      cellLength.value = list.length;
                    },
                  ),
                ],
              ),
              cell: cell,
            );
          },
        );
      },
    );
  }

  Widget _buildSwiperMuliCell(BuildContext context) {
    // 屏幕宽度
    var screenWidth = MediaQuery.of(context).size.width;
    return MySwipeCell(
      groupTag: 'test',
      end: MySwipeCellPanel(
        extentRatio: 120 / screenWidth,
        children: [
          MySwipeCellAction(
            flex: 60,
            backgroundColor: MyColors.warning.shade300,
            label: '编辑',
          ),
          MySwipeCellAction(
            flex: 60,
            backgroundColor: MyColors.error.shade500,
            label: '删除',
          ),
        ],
      ),
      cell: const MyCell(title: '左滑操作', note: '辅助信息'),
    );
  }

  Widget _buildSwiper3Cell(BuildContext context) {
    // 屏幕宽度
    var screenWidth = MediaQuery.of(context).size.width;
    return MySwipeCell(
      groupTag: 'test',
      end: MySwipeCellPanel(
        extentRatio: 180 / screenWidth,
        children: [
          MySwipeCellAction(
            flex: 60,
            backgroundColor: MyColors.blue.shade600,
            label: '保存',
          ),
          MySwipeCellAction(
            flex: 60,
            backgroundColor: MyColors.warning.shade300,
            label: '编辑',
          ),
          MySwipeCellAction(
            flex: 60,
            backgroundColor: MyColors.error.shade500,
            label: '删除',
          ),
        ],
      ),
      cell: const MyCell(title: '左滑操作', note: '辅助信息'),
    );
  }

  Widget _buildSwiperRightCell(BuildContext context) {
    // 屏幕宽度
    var screenWidth = MediaQuery.of(context).size.width;
    return MySwipeCell(
      groupTag: 'test',
      start: MySwipeCellPanel(
        extentRatio: 60 / screenWidth,
        children: [
          MySwipeCellAction(
            backgroundColor: MyColors.blue.shade600,
            label: '选择',
          ),
        ],
      ),
      cell: const MyCell(title: '右滑操作', note: '辅助信息'),
    );
  }

  Widget _buildSwiperRightLeftCell(BuildContext context) {
    // 屏幕宽度
    var screenWidth = MediaQuery.of(context).size.width;
    return MySwipeCell(
      groupTag: 'test',
      start: MySwipeCellPanel(
        extentRatio: 60 / screenWidth,
        children: [
          MySwipeCellAction(
            backgroundColor: MyColors.blue.shade600,
            label: '选择',
          ),
        ],
      ),
      end: MySwipeCellPanel(
        extentRatio: 120 / screenWidth,
        children: [
          MySwipeCellAction(
            flex: 60,
            backgroundColor: MyColors.warning.shade300,
            label: '编辑',
          ),
          MySwipeCellAction(
            flex: 60,
            backgroundColor: MyColors.error.shade500,
            label: '删除',
          ),
        ],
      ),
      cell: const MyCell(title: '左右滑操作', note: '辅助信息'),
    );
  }

  Widget _buildSwiperIconCell(BuildContext context) {
    // 屏幕宽度
    var screenWidth = MediaQuery.of(context).size.width;
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 3,
      itemBuilder: (context, index) {
        if (index == 0) {
          return MySwipeCell(
            groupTag: 'test',
            end: MySwipeCellPanel(
              extentRatio: (80 + 80) / screenWidth,
              children: [
                MySwipeCellAction(
                  flex: 80,
                  backgroundColor: MyColors.warning.shade300,
                  icon: Icons.edit,
                  label: '编辑',
                ),
                MySwipeCellAction(
                  flex: 80,
                  backgroundColor: MyColors.error.shade500,
                  icon: Icons.delete,
                  label: '删除',
                ),
              ],
            ),
            cell: const MyCell(title: '左滑操作', note: '辅助信息'),
          );
        } else if (index == 1) {
          return MySwipeCell(
            groupTag: 'test',
            end: MySwipeCellPanel(
              extentRatio: 120 / screenWidth,
              children: [
                MySwipeCellAction(
                  flex: 60,
                  backgroundColor: MyColors.warning.shade300,
                  icon: Icons.edit,
                  // Icon-only actions need a name for screen readers; it
                  // is also offered as an action of the cell.
                  semanticLabel: '编辑',
                ),
                MySwipeCellAction(
                  flex: 60,
                  backgroundColor: MyColors.error.shade500,
                  icon: Icons.delete,
                  semanticLabel: '删除',
                ),
              ],
            ),
            cell: const MyCell(title: '左滑操作', note: '辅助信息'),
          );
        } else {
          return MySwipeCell(
            groupTag: 'test',
            end: MySwipeCellPanel(
              extentRatio: 120 / screenWidth,
              children: [
                MySwipeCellAction(
                  flex: 60,
                  backgroundColor: MyColors.warning.shade300,
                  direction: Axis.vertical,
                  icon: Icons.edit,
                  label: '编辑',
                ),
                MySwipeCellAction(
                  flex: 60,
                  backgroundColor: MyColors.error.shade500,
                  direction: Axis.vertical,
                  icon: Icons.delete,
                  label: '删除',
                ),
              ],
            ),
            cell: const MyCell(
              title: '左滑操作',
              note: '辅助信息',
              description: '一段很长很长的内容文字',
            ),
          );
        }
      },
      separatorBuilder: (context, index) {
        return const SizedBox(height: 24);
      },
    );
  }

  Widget _buildSwiperConfirmCell(BuildContext context) {
    // 屏幕宽度
    var screenWidth = MediaQuery.of(context).size.width;
    return MySwipeCell(
      groupTag: 'test',
      end: MySwipeCellPanel(
        extentRatio: (60 + 60) / screenWidth,
        children: [
          MySwipeCellAction(
            flex: 60,
            backgroundColor: MyColors.warning.shade300,
            label: '编辑',
          ),
          MySwipeCellAction(
            flex: 60,
            backgroundColor: MyColors.error.shade500,
            label: '删除',
          ),
        ],
        confirms: [
          MySwipeCellAction(
            backgroundColor: MyColors.error.shade500,
            label: '确认删除',
            confirmIndex: const [1],
          ),
        ],
      ),
      cell: const MyCell(title: '左滑操作', note: '辅助信息'),
    );
  }
}
