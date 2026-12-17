import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import 'golden_helpers.dart';

const _rows = [
  {'name': 'Alice', 'role': 'Engineer', 'city': 'Berlin', 'age': '34'},
  {'name': 'Bob', 'role': 'Designer', 'city': 'Lisbon', 'age': '29'},
  {'name': 'Carol', 'role': 'Manager', 'city': 'Oslo', 'age': '41'},
  {'name': 'Dan', 'role': 'Analyst', 'city': 'Rome', 'age': '25'},
];

List<MyTreeNode<String>> _tree() => [
  MyTreeItemNode(
    data: 'Documents',
    expanded: true,
    children: [
      MyTreeItemNode(data: 'Report.pdf', selected: true),
      MyTreeItemNode(data: 'Budget.xlsx'),
      MyTreeItemNode(
        data: 'Archive',
        expanded: true,
        children: [
          MyTreeItemNode(data: '2025.zip', selected: true),
          MyTreeItemNode(data: '2024.zip', selected: true),
        ],
      ),
    ],
  ),
  MyTreeItemNode(
    data: 'Pictures',
    children: [MyTreeItemNode(data: 'Cat.png')],
  ),
];

void main() {
  goldenGroup('display', () {
    goldenScene(
      'tags_badges_avatars',
      (context) => Column(
        spacing: 16,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final theme in MyTagTheme.values)
                MyTag(theme.name, theme: theme),
              const MyTag(
                'outline',
                theme: MyTagTheme.primary,
                isOutline: true,
              ),
              const MyTag('round', shape: MyTagShape.round),
              MyTag('closable', needCloseIcon: true, onCloseTap: () {}),
              const MyTag('icon', icon: LucideIcons.star),
            ],
          ),
          const Wrap(
            spacing: 16,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              MyBadge(MyBadgeType.redPoint),
              MyBadge(MyBadgeType.message, count: 8),
              MyBadge(MyBadgeType.message, count: 120),
              MyBadge(MyBadgeType.bubble, message: 'new'),
              MyBadge(MyBadgeType.square, count: 3),
              MyBadgeWrapper(
                badge: MyBadge(MyBadgeType.message, count: 5),
                child: Icon(LucideIcons.bell, size: 28),
              ),
            ],
          ),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final size in MyAvatarSize.values)
                MyAvatar(
                  type: MyAvatarType.initials,
                  initials: 'AB',
                  size: size,
                ),
              const MyAvatar(type: MyAvatarType.icon),
              const MyAvatar(
                type: MyAvatarType.icon,
                shape: MyAvatarShape.square,
              ),
              const MyAvatar(
                type: MyAvatarType.display,
                avatars: [Icons.person, Icons.person, Icons.person],
                infoText: '+5',
              ),
            ],
          ),
        ],
      ),
      size: const Size(400, 280),
    );

    goldenScene(
      'progress',
      (context) => Column(
        spacing: 16,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final status in MyProgressStatus.values)
            MyProgress(
              type: MyProgressType.linear,
              value: 0.6,
              progressStatus: status,
            ),
          MyProgress(
            type: MyProgressType.linear,
            value: 0.35,
            progressLabelPosition: MyProgressLabelPosition.inside,
            strokeWidth: 16,
          ),
          Row(
            spacing: 16,
            children: [
              for (final status in MyProgressStatus.values)
                MyProgress(
                  type: MyProgressType.circular,
                  value: 0.75,
                  progressStatus: status,
                  circleRadius: 28,
                ),
            ],
          ),
        ],
      ),
      size: const Size(400, 300),
    );

    goldenScene(
      'table',
      (context) => SizedBox(
        width: 368,
        child: MyTable(
          bordered: true,
          stripe: true,
          defaultSort: 'name',
          columns: [
            MyTableColumn(
              title: 'Name',
              field: 'name',
              width: 100,
              sortable: true,
              fixed: MyTableColumnFixed.start,
            ),
            MyTableColumn(title: 'Role', field: 'role', width: 100),
            MyTableColumn(title: 'City', field: 'city', width: 90),
            MyTableColumn(
              title: 'Age',
              field: 'age',
              width: 80,
              sortable: true,
              align: MyTableColumnAlign.end,
            ),
          ],
          data: _rows,
        ),
      ),
      size: const Size(400, 260),
    );

    goldenScene(
      'tree',
      (context) => SizedBox(
        width: 368,
        height: 268,
        child: MyTree<String>(
          nodes: _tree(),
          allowMultiSelect: true,
          builder: (context, node) => MyTreeItem(
            leading: Icon(
              node.leaf ? LucideIcons.file : LucideIcons.folder,
              size: 16,
            ),
            child: Text(node.data),
          ),
        ),
      ),
      size: const Size(400, 300),
    );

    goldenScene(
      'calendar',
      (context) => MyCalendarPickerDialog(
        selectionMode: MyCalendarSelectionMode.single,
        initial: MyCalendarValue.single(DateTime(2026, 3, 18)),
      ),
      size: const Size(400, 600),
    );

    goldenScene(
      'cell_group',
      (context) => MyCellGroup(
        title: 'Account',
        bordered: true,
        cells: [
          MyCell(
            title: 'Profile',
            leadingIcon: LucideIcons.user,
            arrow: true,
            onTap: (_) {},
          ),
          const MyCell(
            title: 'Email',
            note: 'ada@example.com',
            leadingIcon: LucideIcons.mail,
          ),
          const MyCell(
            title: 'Notifications',
            description: 'Push and email',
            leadingIcon: LucideIcons.bell,
            required: true,
          ),
          const MyCell(title: 'Disabled', enabled: false, arrow: true),
        ],
      ),
      size: const Size(400, 360),
    );

    goldenScene(
      'result_empty',
      (context) => const Column(
        spacing: 24,
        children: [
          MyResult(
            theme: MyResultTheme.success,
            title: 'Payment received',
            subtitle: 'A receipt is on its way.',
            iconSize: 48,
          ),
          MyError.empty(
            title: 'No messages',
            subtitle: 'You are all caught up.',
          ),
        ],
      ),
      size: const Size(400, 360),
    );

    goldenScene(
      'skeleton',
      (context) => Column(
        spacing: 16,
        children: [
          MySkeleton.card(mediaHeight: 80),
          MySkeleton.lines(count: 3),
          Row(
            spacing: 12,
            children: [
              MySkeleton(theme: MySkeletonTheme.avatar),
              MySkeleton(theme: MySkeletonTheme.paragraph),
            ],
          ),
        ],
      ),
      // Skeletons with flex items are Flexible, so in a Column they split
      // the free height: leave enough for the card's full height.
      size: const Size(400, 480),
      reduceMotion: true,
    );
  });
}
