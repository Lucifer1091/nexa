import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import 'golden_helpers.dart';

/// Owns (and disposes) the controllers of the steps scene: the second step
/// is current, and in the second row the third step has failed.
class _StepsDemo extends StatefulWidget {
  const _StepsDemo();

  @override
  State<_StepsDemo> createState() => _StepsDemoState();
}

class _StepsDemoState extends State<_StepsDemo> {
  final _indexed = MyStepController(total: 4, current: 1);
  final _failed = MyStepController(
    total: 3,
    current: 2,
    states: {2: MyStepState.error},
  );

  @override
  void dispose() {
    _indexed.dispose();
    _failed.dispose();
    super.dispose();
  }

  List<MyStepItem> _items(int count) => [
    for (var i = 1; i <= count; i++)
      MyStepItem(title: 'Step $i', content: 'Detail $i'),
  ];

  @override
  Widget build(BuildContext context) => Column(
    spacing: 24,
    children: [
      MySteps(steps: _items(4), controller: _indexed),
      MySteps(steps: _items(3), controller: _failed, type: MyStepType.simple),
    ],
  );
}

void main() {
  goldenGroup('feedback and navigation', () {
    goldenScene(
      'alert_dialog',
      (context) => const MyAlertDialog(
        title: 'Delete project?',
        content:
            'This removes the project and its files for everyone. '
            'It cannot be undone.',
      ),
      size: const Size(400, 300),
    );

    goldenScene(
      'toast',
      (context) => const SizedBox.shrink(),
      act: (tester, context) async {
        MyToast.success(
          context: context,
          title: 'Saved',
          subtitle: 'Your changes are live.',
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
      },
      settle: false,
      drain: const Duration(seconds: 5),
      // Toasts are at most 40% of the screen height.
      size: const Size(400, 240),
    );

    goldenScene(
      'notice_bar',
      (context) => Column(
        spacing: 8,
        children: [
          for (final theme in MyNoticeBarTheme.values)
            MyNoticeBar(
              content:
                  'A ${theme.name} notice that wraps onto two lines '
                  'when it is long enough.',
              theme: theme,
              prefixIcon: LucideIcons.info,
              suffixIcon: LucideIcons.x,
              maxLines: 2,
            ),
        ],
      ),
      size: const Size(400, 320),
    );

    goldenScene(
      'tabs',
      (context) => DefaultTabController(
        length: 3,
        initialIndex: 1,
        child: MyTabBar(
          tabs: [
            const MyTab(text: 'Home', iconData: LucideIcons.house),
            MyTab(
              text: 'Inbox',
              textMargin: const EdgeInsetsDirectional.only(end: 16),
              badge: MyBadgeConfig(
                badge: const MyBadge(MyBadgeType.message, count: 8),
              ),
            ),
            const MyTab(text: 'Settings'),
          ],
        ),
      ),
      size: const Size(400, 120),
    );

    goldenScene(
      'steps',
      (context) => const _StepsDemo(),
      size: const Size(400, 240),
    );

    goldenScene(
      'pagination',
      (context) => Column(
        spacing: 16,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MyPagination(page: 4, totalPages: 10, onPageChanged: (_) {}),
          MyPagination(
            page: 1,
            totalPages: 3,
            showLabel: true,
            onPageChanged: (_) {},
          ),
        ],
      ),
      size: const Size(400, 220),
    );
  });
}
