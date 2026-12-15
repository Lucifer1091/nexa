import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../../../builders/value_layout_builder.dart';
import 'sticky_header_render.dart';

/// Signature used by [MySliverStickyHeader.builder] to build the header
/// when the sticky header state has changed.
typedef MySliverStickyHeaderWidgetBuilder = Widget Function(
  BuildContext context,
  MySliverStickyHeaderState state,
);

// ignore: prefer_mixin
/// Notifies listeners about the scroll offset of the current sticky header.
class MyStickyHeaderController with ChangeNotifier {
  /// The offset to use in order to jump to the first item
  /// of current the sticky header.
  ///
  /// If there is no sticky headers, this is 0.
  double get stickyHeaderScrollOffset => _stickyHeaderScrollOffset;
  double _stickyHeaderScrollOffset = 0;

  /// This setter should only be used by flutter_sticky_header package.
  set stickyHeaderScrollOffset(double value) {
    if (_stickyHeaderScrollOffset != value) {
      _stickyHeaderScrollOffset = value;
      notifyListeners();
    }
  }
}

/// The [MyStickyHeaderController] for descendant widgets that don't specify one
/// explicitly.
///
/// [DefaultStickyHeaderController] is an inherited widget that is used to share a
/// [MyStickyHeaderController] with [MySliverStickyHeader]s. It's used when sharing an
/// explicitly created [MyStickyHeaderController] isn't convenient because the sticky
/// headers are created by a stateless parent widget or by different parent
/// widgets.
class DefaultStickyHeaderController extends StatefulWidget {
  /// Creates a [DefaultStickyHeaderController] that provides a controller to
  /// [child].
  const DefaultStickyHeaderController({required this.child, super.key});

  /// The widget below this widget in the tree.
  ///
  /// Typically a [Scaffold] whose [AppBar] includes a [TabBar].
  final Widget child;

  /// The closest instance of this class that encloses the given context.
  ///
  /// Typical usage:
  ///
  /// ```dart
  /// MyStickyHeaderController controller = DefaultStickyHeaderController.of(context);
  /// ```
  static MyStickyHeaderController? of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_StickyHeaderControllerScope>();
    return scope?.controller;
  }

  @override
  State<DefaultStickyHeaderController> createState() =>
      _DefaultStickyHeaderControllerState();
}

class _DefaultStickyHeaderControllerState
    extends State<DefaultStickyHeaderController> {
  MyStickyHeaderController? _controller;

  @override
  void initState() {
    super.initState();
    _controller = MyStickyHeaderController();
  }

  @override
  void dispose() {
    _controller!.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _StickyHeaderControllerScope(
      controller: _controller,
      child: widget.child,
    );
  }
}

class _StickyHeaderControllerScope extends InheritedWidget {
  const _StickyHeaderControllerScope({required super.child, this.controller});

  final MyStickyHeaderController? controller;

  @override
  bool updateShouldNotify(_StickyHeaderControllerScope old) {
    return controller != old.controller;
  }
}

/// State describing how a sticky header is rendered.
/// How far a sticky header has been scrolled and whether it is pinned.
@immutable
class MySliverStickyHeaderState {
  /// Creates a [MySliverStickyHeaderState].
  const MySliverStickyHeaderState(this.scrollPercentage, this.isPinned);

  /// How far the header has scrolled out of view, from 0 (fully visible) to 1
  /// (fully scrolled away).
  final double scrollPercentage;

  /// Whether the header is currently pinned to the edge of the viewport.
  final bool isPinned;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    if (other is! MySliverStickyHeaderState) return false;

    final typedOther = other;

    return scrollPercentage == typedOther.scrollPercentage &&
        isPinned == typedOther.isPinned;
  }

  @override
  int get hashCode {
    return Object.hash(scrollPercentage, isPinned);
  }
}

/// A sliver that displays a header before its sliver.
/// The header scrolls off the viewport only when the sliver does.
///
/// Place this widget inside a [CustomScrollView] or similar.
class MySliverStickyHeader extends RenderObjectWidget {
  /// Creates a sliver that displays the [header] before its [sliver], unless
  /// [overlapsContent] it's true.
  /// The [header] stays pinned when it hits the start of the viewport until
  /// the [sliver] scrolls off the viewport.
  ///
  /// The [overlapsContent] and [sticky] arguments must not be null.
  ///
  /// If a [MyStickyHeaderController] is not provided, then the value of
  /// [DefaultStickyHeaderController.of] will be used.
  const MySliverStickyHeader({
    super.key,
    this.header,
    this.sliver,
    this.overlapsContent = false,
    this.sticky = true,
    this.pinnedOffset = 0.0,
    this.controller,
  });

  /// Creates a widget that builds the header of a [MySliverStickyHeader]
  /// each time its scroll percentage changes.
  ///
  /// The [builder], [overlapsContent] and [sticky] arguments must not be null.
  ///
  /// If a [MyStickyHeaderController] is not provided, then the value of
  /// [DefaultStickyHeaderController.of] will be used.
  MySliverStickyHeader.builder({
    required MySliverStickyHeaderWidgetBuilder builder,
    Key? key,
    Widget? sliver,
    bool overlapsContent = false,
    bool sticky = true,
    double pinnedOffset = 0.0,
    MyStickyHeaderController? controller,
  }) : this(
         key: key,
         header: MyValueLayoutBuilder<MySliverStickyHeaderState>(
           builder: (context, constraints) =>
               builder(context, constraints.value),
         ),
         sliver: sliver,
         overlapsContent: overlapsContent,
         sticky: sticky,
         pinnedOffset: pinnedOffset,
         controller: controller,
       );

  /// The header to display before the sliver.
  final Widget? header;

  /// The sliver to display after the header.
  final Widget? sliver;

  /// Whether the header should be drawn on top of the sliver
  /// instead of before.
  final bool overlapsContent;

  /// Whether to stick the header.
  /// Defaults to true.
  final bool sticky;

  /// The offset at which to pin the header.
  /// Defaults to 0.0.
  final double pinnedOffset;

  /// The controller used to interact with this sliver.
  ///
  /// If a [MyStickyHeaderController] is not provided, then the value of [DefaultStickyHeaderController.of]
  /// will be used.
  final MyStickyHeaderController? controller;

  @override
  RenderSliverStickyHeader createRenderObject(BuildContext context) {
    return RenderSliverStickyHeader(
      overlapsContent: overlapsContent,
      sticky: sticky,
      pinnedOffset: sticky ? pinnedOffset : 0.0,
      controller: controller ?? DefaultStickyHeaderController.of(context),
    );
  }

  @override
  RenderObjectElement createElement() =>
      _SliverStickyHeaderRenderObjectElement(this);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderSliverStickyHeader renderObject,
  ) {
    renderObject
      ..overlapsContent = overlapsContent
      ..sticky = sticky
      ..pinnedOffset = sticky ? pinnedOffset : 0.0
      ..controller = controller ?? DefaultStickyHeaderController.of(context);
  }
}

class _SliverStickyHeaderRenderObjectElement extends RenderObjectElement {
  /// Creates an element that uses the given widget as its configuration.
  _SliverStickyHeaderRenderObjectElement(MySliverStickyHeader super.widget);

  @override
  MySliverStickyHeader get widget => super.widget as MySliverStickyHeader;

  Element? _header;

  Element? _sliver;

  @override
  void visitChildren(ElementVisitor visitor) {
    if (_header != null) {
      visitor(_header!);
    }
    if (_sliver != null) {
      visitor(_sliver!);
    }
  }

  @override
  void forgetChild(Element child) {
    super.forgetChild(child);
    if (child == _header) {
      _header = null;
    }
    if (child == _sliver) {
      _sliver = null;
    }
  }

  @override
  void mount(Element? parent, Object? newSlot) {
    super.mount(parent, newSlot);
    _header = updateChild(_header, widget.header, 0);
    _sliver = updateChild(_sliver, widget.sliver, 1);
  }

  @override
  void update(MySliverStickyHeader newWidget) {
    super.update(newWidget);
    assert(widget == newWidget);
    _header = updateChild(_header, widget.header, 0);
    _sliver = updateChild(_sliver, widget.sliver, 1);
  }

  @override
  void insertRenderObjectChild(RenderObject child, int? slot) {
    final renderObject = this.renderObject as RenderSliverStickyHeader;
    if (slot == 0) {
      renderObject.header = child as RenderBox?;
    }
    if (slot == 1) {
      renderObject.child = child as RenderSliver?;
    }
    assert(renderObject == this.renderObject);
  }

  @override
  void moveRenderObjectChild(
    RenderObject child,
    Object? slot,
    Object? newSlot,
  ) {
    assert(false);
  }

  @override
  void removeRenderObjectChild(RenderObject child, Object? slot) {
    final renderObject = this.renderObject as RenderSliverStickyHeader;
    if (renderObject.header == child) {
      renderObject.header = null;
    }
    if (renderObject.child == child) {
      renderObject.child = null;
    }
    assert(renderObject == this.renderObject);
  }
}
