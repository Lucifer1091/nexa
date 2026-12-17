import 'dart:math' as math;

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../button/my_button.dart';

/// A row of page buttons with previous and next controls.
///
/// Shows at most [maxPages] page numbers around the current [page], with
/// ellipsis buttons that move to the neighboring pages and optional buttons
/// that jump to the first and last page. Pages are numbered from 1.
///
/// Every control is one labelled button for screen readers: page buttons read
/// `Page 3` (see [pageSemanticsLabel]) and the current one is selected, the
/// previous and next buttons keep their label when [showLabel] is false and
/// are disabled on the first and last page, and the ellipsis buttons read
/// [previousPagesSemanticsLabel] and [nextPagesSemanticsLabel]. Each control
/// takes at least a 48 by 48 pixel area ([kMinInteractiveDimension]), so the
/// buttons are further apart than [gap] when [buttonSize] is smaller.
///
/// ```dart
/// MyPagination(
///   page: page,
///   totalPages: 20,
///   onPageChanged: (value) => setState(() => page = value),
/// )
/// ```
class MyPagination extends StatelessWidget {
  /// Creates a [MyPagination].
  const MyPagination({
    required this.page,
    required this.totalPages,
    required this.onPageChanged,
    super.key,
    this.maxPages = 3,
    this.showSkipToFirstPage = true,
    this.showSkipToLastPage = true,
    this.hidePreviousOnFirstPage = false,
    this.hideNextOnLastPage = false,
    this.showLabel = true,
    this.gap = 4,
    this.alignment = WrapAlignment.center,
    this.buttonSize = MyButtonSize.small,
    this.activeButtonType = MyButtonType.outline,
    this.inactiveButtonType = MyButtonType.ghost,
    this.navigationButtonType = MyButtonType.ghost,
    this.previousLabel,
    this.nextLabel,
    this.ellipsis,
    this.previousIcon,
    this.nextIcon,
    this.firstIcon,
    this.lastIcon,
    this.pageSemanticsLabel,
    this.previousPagesSemanticsLabel,
    this.nextPagesSemanticsLabel,
  });

  /// The current page, starting at 1.
  ///
  /// Values outside 1 to [totalPages] are clamped.
  final int page;

  /// The number of pages.
  ///
  /// Values below 1 are treated as 1.
  final int totalPages;

  /// Called with the requested page when the user selects another page.
  final ValueChanged<int> onPageChanged;

  /// The maximum number of page buttons shown. Defaults to 3.
  ///
  /// Values below 1 are treated as 1.
  final int maxPages;

  /// Whether a button that jumps to the first page is shown when the first page
  /// is not visible. Defaults to true.
  final bool showSkipToFirstPage;

  /// Whether a button that jumps to the last page is shown when the last page
  /// is not visible. Defaults to true.
  final bool showSkipToLastPage;

  /// Whether the previous button is hidden on the first page instead of
  /// disabled. Defaults to false.
  final bool hidePreviousOnFirstPage;

  /// Whether the next button is hidden on the last page instead of disabled.
  /// Defaults to false.
  final bool hideNextOnLastPage;

  /// Whether the previous and next buttons show [previousLabel] and [nextLabel]
  /// next to their icons. Defaults to true.
  final bool showLabel;

  /// The space between buttons, in logical pixels. Defaults to 4.
  final double gap;

  /// How the buttons are aligned within the available width. Defaults to
  /// [WrapAlignment.center].
  final WrapAlignment alignment;

  /// The size of all buttons. Defaults to [MyButtonSize.small].
  final MyButtonSize buttonSize;

  /// The button type of the current page. Defaults to [MyButtonType.outline].
  final MyButtonType activeButtonType;

  /// The button type of the other pages and the ellipsis and skip buttons.
  /// Defaults to [MyButtonType.ghost].
  final MyButtonType inactiveButtonType;

  /// The button type of the previous and next buttons. Defaults to
  /// [MyButtonType.ghost].
  final MyButtonType navigationButtonType;

  /// The label of the previous button. Defaults to [MyTranslations.previous].
  final String? previousLabel;

  /// The label of the next button. Defaults to [MyTranslations.next].
  final String? nextLabel;

  /// The widget shown in the ellipsis buttons, or null for an ellipsis icon.
  final Widget? ellipsis;

  /// The icon of the previous button.
  ///
  /// Defaults to a chevron pointing towards the reading start: left in
  /// left-to-right text, right in right-to-left text. A custom icon is shown
  /// as given.
  final IconData? previousIcon;

  /// The icon of the next button.
  ///
  /// Defaults to a chevron pointing towards the reading end: right in
  /// left-to-right text, left in right-to-left text. A custom icon is shown
  /// as given.
  final IconData? nextIcon;

  /// The icon of the button that jumps to the first page.
  ///
  /// Defaults to a double chevron pointing towards the reading start. A
  /// custom icon is shown as given.
  final IconData? firstIcon;

  /// The icon of the button that jumps to the last page.
  ///
  /// Defaults to a double chevron pointing towards the reading end. A custom
  /// icon is shown as given.
  final IconData? lastIcon;

  /// Builds what screen readers announce for the button of a page.
  ///
  /// Defaults to `Page 3` for page 3.
  final String Function(int page)? pageSemanticsLabel;

  /// What screen readers announce for the ellipsis button that moves to the
  /// pages before the shown ones. Defaults to `Previous pages`.
  final String? previousPagesSemanticsLabel;

  /// What screen readers announce for the ellipsis button that moves to the
  /// pages after the shown ones. Defaults to `Next pages`.
  final String? nextPagesSemanticsLabel;

  /// The total number of pages, at least 1.
  int get effectiveTotalPages => math.max(1, totalPages);

  /// The maximum number of page buttons, at least 1.
  int get effectiveMaxPages => math.max(1, maxPages);

  /// The current page, clamped to 1 through [effectiveTotalPages].
  int get effectivePage => page.clamp(1, effectiveTotalPages);

  /// Whether there is a page before the current one.
  bool get hasPrevious => effectivePage > 1;

  /// Whether there is a page after the current one.
  bool get hasNext => effectivePage < effectiveTotalPages;

  /// The page numbers shown as buttons, in ascending order.
  ///
  /// A window of up to [effectiveMaxPages] pages around the current page.
  List<int> get pages {
    final visibleCount = math.min(effectiveMaxPages, effectiveTotalPages);
    var start = effectivePage - visibleCount ~/ 2;
    var end = start + visibleCount - 1;

    if (start < 1) {
      start = 1;
      end = visibleCount;
    }

    if (end > effectiveTotalPages) {
      end = effectiveTotalPages;
      start = effectiveTotalPages - visibleCount + 1;
    }

    return List<int>.generate(end - start + 1, (index) => start + index);
  }

  /// The first page number that is shown as a button.
  int get firstShownPage => pages.first;

  /// The last page number that is shown as a button.
  int get lastShownPage => pages.last;

  /// Whether pages before the shown ones exist.
  bool get hasMorePreviousPages => firstShownPage > 1;

  /// Whether pages after the shown ones exist.
  bool get hasMoreNextPages => lastShownPage < effectiveTotalPages;

  @override
  Widget build(BuildContext context) {
    final t = MyTranslations.of(context);
    final rtl = Directionality.maybeOf(context) == TextDirection.rtl;
    final controls = <Widget>[
      if (!hidePreviousOnFirstPage || hasPrevious)
        _navigationButton(
          key: const ValueKey('my_pagination.previous'),
          icon:
              previousIcon ??
              (rtl ? LucideIcons.chevronRight : LucideIcons.chevronLeft),
          label: showLabel ? previousLabel ?? t.previous : null,
          semanticsLabel: previousLabel ?? t.previous,
          enabled: hasPrevious,
          onTap: () => _selectPage(effectivePage - 1),
        ),
      if (hasMorePreviousPages) ...[
        if (showSkipToFirstPage && firstShownPage > 2)
          _iconButton(
            key: const ValueKey('my_pagination.first'),
            icon:
                firstIcon ??
                (rtl ? LucideIcons.chevronsRight : LucideIcons.chevronsLeft),
            onTap: () => _selectPage(1),
            tooltip: t.firstPage,
          ),
        _ellipsisButton(
          key: const ValueKey('my_pagination.previous_more'),
          semanticsLabel: previousPagesSemanticsLabel ?? 'Previous pages',
          onTap: () => _selectPage(firstShownPage - 1),
        ),
      ],
      for (final currentPage in pages) _pageButton(context, currentPage),
      if (hasMoreNextPages) ...[
        _ellipsisButton(
          key: const ValueKey('my_pagination.next_more'),
          semanticsLabel: nextPagesSemanticsLabel ?? 'Next pages',
          onTap: () => _selectPage(lastShownPage + 1),
        ),
        if (showSkipToLastPage && lastShownPage < effectiveTotalPages - 1)
          _iconButton(
            key: const ValueKey('my_pagination.last'),
            icon:
                lastIcon ??
                (rtl ? LucideIcons.chevronsLeft : LucideIcons.chevronsRight),
            onTap: () => _selectPage(effectiveTotalPages),
            tooltip: t.lastPage,
          ),
      ],
      if (!hideNextOnLastPage || hasNext)
        _navigationButton(
          key: const ValueKey('my_pagination.next'),
          icon:
              nextIcon ??
              (rtl ? LucideIcons.chevronLeft : LucideIcons.chevronRight),
          label: showLabel ? nextLabel ?? t.next : null,
          semanticsLabel: nextLabel ?? t.next,
          iconPosition: MyButtonIconPosition.end,
          enabled: hasNext,
          onTap: () => _selectPage(effectivePage + 1),
        ),
    ];

    return Wrap(
      alignment: alignment,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: gap,
      runSpacing: gap,
      children: controls,
    );
  }

  Widget _pageButton(BuildContext context, int currentPage) {
    final selected = currentPage == effectivePage;
    return _accessible(
      label: pageSemanticsLabel?.call(currentPage) ?? 'Page $currentPage',
      selected: selected,
      onTap: selected ? null : () => _selectPage(currentPage),
      child: MyButton(
        key: ValueKey('my_pagination.page.$currentPage'),
        type: selected ? activeButtonType : inactiveButtonType,
        size: buttonSize,
        width: _buttonExtent,
        padding: EdgeInsets.zero,
        textStyle: context.textTheme.bodySmall,
        onTap: selected ? null : () => _selectPage(currentPage),
        text: '$currentPage',
      ),
    );
  }

  Widget _navigationButton({
    required Key key,
    required IconData icon,
    required bool enabled,
    required VoidCallback onTap,
    required String semanticsLabel,
    String? label,
    MyButtonIconPosition iconPosition = MyButtonIconPosition.start,
  }) {
    return _accessible(
      label: semanticsLabel,
      enabled: enabled,
      onTap: onTap,
      child: MyButton(
        key: key,
        type: navigationButtonType,
        size: buttonSize,
        enabled: enabled,
        icon: icon,
        iconPosition: iconPosition,
        text: label,
        padding: label == null ? EdgeInsets.zero : null,
        width: label == null ? _buttonExtent : null,
        onTap: onTap,
      ),
    );
  }

  Widget _iconButton({
    required Key key,
    required IconData icon,
    required VoidCallback onTap,
    required String tooltip,
  }) {
    // The tooltip sits inside the labelled node, which already reads it.
    return _accessible(
      label: tooltip,
      onTap: onTap,
      child: Tooltip(
        message: tooltip,
        child: MyButton(
          key: key,
          type: inactiveButtonType,
          size: buttonSize,
          width: _buttonExtent,
          padding: EdgeInsets.zero,
          icon: icon,
          onTap: onTap,
        ),
      ),
    );
  }

  Widget _ellipsisButton({
    required Key key,
    required String semanticsLabel,
    required VoidCallback onTap,
  }) {
    return _accessible(
      label: semanticsLabel,
      onTap: onTap,
      child: MyButton(
        key: key,
        type: inactiveButtonType,
        size: buttonSize,
        width: _buttonExtent,
        padding: EdgeInsets.zero,
        onTap: onTap,
        child: ellipsis ?? const Icon(LucideIcons.ellipsis, size: 16),
      ),
    );
  }

  /// Gives [child] one button node for screen readers, announcing [label],
  /// and a tap area of at least [kMinInteractiveDimension] square.
  ///
  /// The button's own semantics (an icon glyph, a bare number) are replaced.
  Widget _accessible({
    required String label,
    required Widget child,
    VoidCallback? onTap,
    bool enabled = true,
    bool selected = false,
  }) {
    final VoidCallback? action = enabled ? onTap : null;
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      selected: selected,
      label: label,
      onTap: action,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: action,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: kMinInteractiveDimension,
            minHeight: kMinInteractiveDimension,
          ),
          child: Align(widthFactor: 1, heightFactor: 1, child: child),
        ),
      ),
    );
  }

  void _selectPage(int requestedPage) {
    final selectedPage = requestedPage.clamp(1, effectiveTotalPages);
    if (selectedPage == effectivePage) return;
    onPageChanged(selectedPage);
  }

  double get _buttonExtent {
    return switch (buttonSize) {
      MyButtonSize.extraLarge => 48,
      MyButtonSize.large => 40,
      MyButtonSize.medium => 36,
      MyButtonSize.small => 32,
      MyButtonSize.extraSmall => 28,
    };
  }
}
