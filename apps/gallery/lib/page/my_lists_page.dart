import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:nexa_gallery/nexa_catalog.dart';

import '../base/example_widget.dart';

class MyListsPage extends StatelessWidget {
  const MyListsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ExamplePage(
      title: myTitle(context),
      exampleCodeGroup: 'lists',
      desc: 'Examples for the list, paging, expansion, and reorder widgets exported from lib/widgets/lists.',
      children: [
        ExampleModule(
          title: 'Tiles & Expansion',
          children: [
            ExampleItem(
              desc: 'Bullet List',
              padding: EdgeInsets.symmetric(horizontal: 16),
              builder: _buildBulletList,
            ),
            ExampleItem(
              desc: 'Marquee Widget (stays still when motion is reduced)',
              padding: EdgeInsets.symmetric(horizontal: 16),
              builder: _buildMarqueeWidget,
            ),
          ],
        ),
        ExampleModule(
          title: 'Scroll & Content',
          children: [
            ExampleItem(
              desc: 'MyOverflowableStack',
              builder: (context) => const _OverflowableStackDemo(),
            ),
            ExampleItem(
              desc: 'List View - Header , Footer & Pagination',
              padding: EdgeInsets.symmetric(horizontal: 16),
              builder: _buildMyListView,
            ),
            ExampleItem(
              desc: 'Grid View - Header , Footer & Pagination',
              padding: EdgeInsets.symmetric(horizontal: 16),
              builder: _buildMyGridView,
            ),
            ExampleItem(
              desc: 'Reorderable Grid View',
              padding: EdgeInsets.symmetric(horizontal: 16),
              builder: _buildReorderableGridView,
            ),
          ],
        ),
        ExampleModule(
          title: 'Paging & State',
          children: [
            ExampleItem(
              desc:
                  'Page Indicators - Dot, Bar & Shrink. Tappable indicators are '
                  'one 48 px tall control: arrow keys or a screen reader swipe '
                  'change the page.',
              builder: _buildPageIndicators,
            ),
            ExampleItem(
              desc: 'My Timer Page Indicator',
              builder: _buildTimerPageIndicator,
            ),
            ExampleItem(
              desc:
                  'My Story Board. Arrow keys move between stories, Space '
                  'pauses; auto-play holds while a screen reader runs or '
                  'motion is reduced.',
              // 'Storyboard creates Instagram-style slides that auto-advance, support previous and next taps, and pause while pressed.',
              builder: _buildStoryboard,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBulletList(BuildContext context) {
    return MyBulletList(
      rowPadding: const EdgeInsets.only(bottom: 4),
      children: [
        MyText('Audit item spacing and padding in the final layout.'),
        MyText('Choose the right indicator style for paging or steps.'),
        MyText('Add expansion behavior only where extra detail is useful.'),
      ],
    );
  }

  Widget _buildMarqueeWidget(BuildContext context) {
    final labels = [
      'Long-running sync completed',
      '3 list demos added',
      'Reorder enabled',
      'Page cache warmed',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 60,
          decoration: BoxDecoration(
            color: context.colorScheme.background,
            borderRadius: MyBorderRadius.large,
            border: Border.all(color: context.colorScheme.border),
          ),
          child: MyMarqueeWidget(
            child: Row(
              children: [
                const SizedBox(width: 12),
                for (final label in labels) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: context.colorScheme.primary.withValues(
                        alpha: 0.12,
                      ),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      label,
                      style: context.textTheme.bodyMedium.copyWith(
                        color: context.colorScheme.foreground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMyListView(BuildContext context) {
    final items = ['Inbox', 'Scheduled', 'In review', 'Approved'];

    Widget header = Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        'Pipeline',
        style: context.textTheme.titleMedium.copyWith(
          fontWeight: FontWeight.w800,
          color: context.colorScheme.foreground,
        ),
      ),
    );

    Widget footer = Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Text(
        'Footer slot: helpful for totals, captions, or next actions.',
        style: context.textTheme.bodySmall.copyWith(
          color: context.colorScheme.secondaryForeground,
        ),
      ),
    );

    Widget pagination = Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: _StatusChip(
          label: 'Loading next page',
          active: true,
          color: context.colorScheme.primary,
        ),
      ),
    );

    return SizedBox(
      height: 320,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.colorScheme.background,
          borderRadius: MyBorderRadius.large,
          border: Border.all(color: context.colorScheme.border),
        ),
        child: MyListView<String>(
          items: items,
          header: header,
          footer: footer,
          paginationWidget: pagination,
          separatorBuilder: (_, _) => const MyDivider(),
          itemBuilder: (index, item) {
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: _palette[index].withValues(alpha: 0.14),
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    color: _palette[index],
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              title: Text(
                item,
                style: context.textTheme.titleSmall.copyWith(
                  fontWeight: FontWeight.w700,
                  color: context.colorScheme.foreground,
                ),
              ),
              subtitle: Text(
                'Typed item builder receives index and value together.',
                style: context.textTheme.bodySmall.copyWith(
                  color: context.colorScheme.secondaryForeground,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildMyGridView(BuildContext context) {
    final items = ['Backlog', 'Planning', 'In progress', 'Ready to ship'];

    Widget header = Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        'Board snapshot',
        style: context.textTheme.titleMedium.copyWith(
          fontWeight: FontWeight.w800,
          color: context.colorScheme.foreground,
        ),
      ),
    );

    Widget pagination = Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: _StatusChip(
          label: 'Fetching next cards',
          active: true,
          color: context.colorScheme.primary,
        ),
      ),
    );

    Widget footer = Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        'Header, loading state, and footer stay full-width while items remain in a true sliver grid.',
        style: context.textTheme.bodySmall.copyWith(
          color: context.colorScheme.secondaryForeground,
        ),
      ),
    );

    return SizedBox(
      height: 420,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.colorScheme.background,
          borderRadius: MyBorderRadius.large,
          border: Border.all(color: context.colorScheme.border),
        ),
        child: MyGridView<String>(
          items: items,
          padding: const EdgeInsets.all(16),
          header: header,
          paginationWidget: pagination,
          footer: footer,
          // Fixed padding and badge, plus text that grows with the text
          // scale, so large text fits in the cells.
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 80 + MediaQuery.textScalerOf(context).scale(64),
          ),
          itemBuilder: (index, item) {
            final color = _palette[index % _palette.length];
            return DecoratedBox(
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: color.withValues(alpha: 0.24)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 36,
                      width: 36,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${index + 1}',
                        style: context.textTheme.titleSmall.copyWith(
                          fontWeight: FontWeight.w800,
                          color: color,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      item,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.titleSmall.copyWith(
                        fontWeight: FontWeight.w800,
                        color: context.colorScheme.foreground,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Grid builder receives the typed value and index together.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodySmall.copyWith(
                        color: context.colorScheme.secondaryForeground,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildReorderableGridView(BuildContext context) {
    return const _ReorderableGridViewDemo();
  }

  Widget _buildPageIndicators(BuildContext context) {
    return _PageIndicatorDemo();
  }

  Widget _buildTimerPageIndicator(BuildContext context) {
    return _TimerSmoothPageIndicatorDemo();
  }

  Widget _buildStoryboard(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: _StoryboardDemo(),
    );
  }
}

class _ReorderableGridViewDemo extends StatefulWidget {
  const _ReorderableGridViewDemo();

  @override
  State<_ReorderableGridViewDemo> createState() =>
      _ReorderableGridViewDemoState();
}

class _ReorderableGridViewDemoState extends State<_ReorderableGridViewDemo> {
  late final List<String> _items;

  @override
  void initState() {
    super.initState();
    _items = List.generate(6, (index) => 'Card ${index + 1}');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16).except(bottom: 0),
      decoration: BoxDecoration(
        color: context.colorScheme.background,
        borderRadius: MyBorderRadius.large,
        border: Border.all(color: context.colorScheme.border),
      ),
      child: SizedBox(
        height: 350,
        child: MyReorderableGridView.builder(
          shrinkWrap: true,
          itemCount: _items.length,
          // Grows with the text scale, so large text fits in the cells.
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 70 + MediaQuery.textScalerOf(context).scale(52),
          ),
          onReorder: (oldIndex, newIndex) {
            setState(() {
              if (newIndex > oldIndex) {
                newIndex -= 1;
              }
              final item = _items.removeAt(oldIndex);
              _items.insert(newIndex, item);
            });
          },
          itemBuilder: (context, index) {
            final color = _palette[index % _palette.length];
            return Container(
              key: ValueKey(_items[index]),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: color.withValues(alpha: 0.24)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.drag_indicator_rounded, color: color),
                  const Spacer(),
                  Text(
                    _items[index],
                    style: context.textTheme.titleSmall.copyWith(
                      fontWeight: FontWeight.w800,
                      color: context.colorScheme.foreground,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Hold and move',
                    style: context.textTheme.bodySmall.copyWith(
                      color: context.colorScheme.secondaryForeground,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PageIndicatorDemo extends StatefulWidget {
  const _PageIndicatorDemo();

  @override
  State<_PageIndicatorDemo> createState() => _PageIndicatorDemoState();
}

class _PageIndicatorDemoState extends State<_PageIndicatorDemo> {
  late final PageController _controller;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _animateTo(int page) async {
    if (!_controller.hasClients) return;
    await _controller.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = List.generate(4, (index) => index);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          // Fixed padding plus text that grows with the text scale.
          height: _PagerCard.heightFor(context),
          child: PageView.builder(
            controller: _controller,
            onPageChanged: (value) {
              setState(() {
                _index = value;
              });
            },
            itemCount: pages.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8, left: 16, right: 16),
                child: _PagerCard(
                  title: 'Page ${index + 1}',
                  message: 'Tap a dot below to jump directly to this panel.',
                  color: _palette[index],
                ),
              );
            },
          ),
        ),
        MyGap(4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            MyPageIndicator(
              length: pages.length,
              currentIndex: _index,
              height: 6,
              width: 6,
              selectedHeight: 12,
              selectedWidth: 12,
              spacing: 6,
              onTap: (page) {
                setState(() {
                  _index = page;
                });
                unawaited(_animateTo(page));
              },
            ),
            MyPageIndicator(
              length: pages.length,
              currentIndex: _index,
              onTap: (page) {
                setState(() {
                  _index = page;
                });
                unawaited(_animateTo(page));
              },
            ),
            MyPageIndicator(
              length: pages.length,
              currentIndex: _index,
              height: 4,
              width: 36,
              shrinkIndicator: true,
              onTap: (page) {
                setState(() {
                  _index = page;
                });
                unawaited(_animateTo(page));
              },
            ),
          ],
        ).padding(horizontal: 16),
      ],
    );
  }
}

class _TimerSmoothPageIndicatorDemo extends StatefulWidget {
  const _TimerSmoothPageIndicatorDemo();

  @override
  State<_TimerSmoothPageIndicatorDemo> createState() =>
      _TimerSmoothPageIndicatorDemoState();
}

class _TimerSmoothPageIndicatorDemoState
    extends State<_TimerSmoothPageIndicatorDemo> {
  late final PageController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _animateTo(int page) async {
    if (!_controller.hasClients) return;
    await _controller.animateToPage(
      page,
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          // Fixed padding plus text that grows with the text scale.
          height: _PagerCard.heightFor(context),
          child: PageView.builder(
            controller: _controller,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 4,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8, left: 16, right: 16),
                child: _PagerCard(
                  title: 'Step ${index + 1}',
                  message: 'This panel advances when TimerSmoothPageIndicator changes to the next step.',
                  color: _palette[index],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        MyTimerPageIndicator(
          totalLength: 4,
          durationInSeconds: 2,
          indicatorWidth: 28,
          activeIndicatorWidth: 56,
          indicatorHeight: 8,
          onStepChanged: (step) => unawaited(_animateTo(step)),
        ).padding(horizontal: 16),
      ],
    );
  }
}

class _StoryboardDemo extends StatefulWidget {
  const _StoryboardDemo();

  @override
  State<_StoryboardDemo> createState() => _StoryboardDemoState();
}

class _StoryboardDemoState extends State<_StoryboardDemo> {
  int _seed = 0;
  bool _ended = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _StatusChip(
              label: _ended ? 'Sequence finished' : 'Playing',
              active: true,
              color: _ended ? MyColors.green : context.colorScheme.primary,
            ),
            const _StatusChip(label: 'Tap left or right'),
            const _StatusChip(label: 'Hold to pause'),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 420,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: MyStoryboard(
              key: ValueKey(_seed),
              storyDuration: const Duration(seconds: 2),
              onEnd: () {
                if (!mounted) return;
                setState(() {
                  _ended = true;
                });
              },
              stories: [
                _storySlide(
                  title: 'Morning brief',
                  message: 'Review the overnight queue and priorities.',
                  color: const Color(0xFF2563EB),
                  icon: Icons.wb_sunny_outlined,
                ),
                _storySlide(
                  title: 'Refine the layout',
                  message: 'Adjust spacing, density, and expansion defaults.',
                  color: const Color(0xFF0F766E),
                  icon: Icons.tune_rounded,
                ),
                _storySlide(
                  title: 'Ship the update',
                  message: 'Run analysis, sanity check the flows, and publish.',
                  color: const Color(0xFF7C3AED),
                  icon: Icons.rocket_launch_outlined,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        MyButton(
          text: 'Replay stories',
          type: MyButtonType.outline,
          onTap: () {
            setState(() {
              _seed++;
              _ended = false;
            });
          },
        ),
      ],
    );
  }
}

MyStoryBuilder _storySlide({
  required String title,
  required String message,
  required Color color,
  required IconData icon,
}) {
  return (context, controller, headerHeight) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final t = Curves.easeOut.transform(controller.value);
        final offset = 24 * (1 - t);

        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [color, color.withValues(alpha: 0.75)],
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(24, headerHeight + 24, 24, 24),
              child: Transform.translate(
                offset: Offset(0, offset),
                child: Opacity(opacity: 0.35 + (0.65 * t), child: child),
              ),
            ),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 30),
          ),
          const Spacer(),
          Text(
            title,
            style: context.textTheme.headlineMedium.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            message,
            style: context.textTheme.bodyLarge.copyWith(
              color: Colors.white.withValues(alpha: 0.92),
            ),
          ),
        ],
      ),
    );
  };
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, this.active = false, this.color});

  final String label;
  final bool active;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final accent = color ?? context.colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: active
            ? accent.withValues(alpha: 0.12)
            : context.colorScheme.background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: active
              ? accent.withValues(alpha: 0.3)
              : context.colorScheme.border,
        ),
      ),
      child: Text(
        label,
        style: context.textTheme.bodySmall.copyWith(
          fontWeight: FontWeight.w600,
          color: color ?? context.colorScheme.foreground,
        ),
      ),
    );
  }
}

class _PagerCard extends StatelessWidget {
  const _PagerCard({
    required this.title,
    required this.message,
    required this.color,
  });

  final String title;
  final String message;
  final Color color;

  /// The height that fits the card's content at the ambient text scale.
  static double heightFor(BuildContext context) =>
      56 + MediaQuery.textScalerOf(context).scale(130);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withValues(alpha: 0.72)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StatusChip(label: title, active: true, color: Colors.white),
          const Spacer(),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.headlineSmall.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.bodyMedium.copyWith(
              color: Colors.white.withValues(alpha: 0.92),
            ),
          ),
        ],
      ),
    );
  }
}

const List<Color> _palette = [
  Color(0xFF2563EB),
  Color(0xFF0F766E),
  Color(0xFF7C3AED),
  Color(0xFFEA580C),
];

class _OverflowableStackDemo extends StatelessWidget {
  const _OverflowableStackDemo();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: MyValueBuilder<int>(
        initialValue: 0,
        builder: (context, setValue, value) {
          final count = value ?? 0;

          return _DemoSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 118,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      width: 230,
                      height: 86,
                      child: MyOverflowableStack(
                        children: [
                          Container(
                            width: 170,
                            height: 86,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: context.colorScheme.background,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: context.colorScheme.border,
                              ),
                            ),
                            child: Text(
                              'Stack bounds',
                              style: context.textTheme.bodyMedium.copyWith(
                                color: context.colorScheme.secondaryForeground,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Positioned(
                            right: 0,
                            top: 22,
                            child: MyButton(
                              text: 'Tap outside',
                              size: MyButtonSize.small,
                              type: MyButtonType.primary,
                              onTap: () => setValue(count + 1),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Text(
                  'Outside taps: $count',
                  style: context.textTheme.bodyMedium.copyWith(
                    color: context.colorScheme.secondaryForeground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DemoSurface extends StatelessWidget {
  const _DemoSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colorScheme.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}
