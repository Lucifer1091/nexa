import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_core/nexa_core.dart' show MyScopeFunctions;
import 'package:nexa_theme/nexa_theme.dart';

import '../../builders/focusable_control_builder.dart';
import '../../common/my_decorator.dart';
import '../../common/portal.dart';
import '../../form/field.dart';
import '../../form/focusable.dart';
import '../../packages/gap/src/widgets/gap.dart';
import '../button/my_button.dart';
import '../dialog/my_dialog.dart';
import '../input/my_input.dart';
import '../popover/popover.dart';
import '../select/select.dart';

/// The color model whose inputs a [MyColorPicker] shows.
enum MyColorPickerMode {
  /// Red, green and blue channel inputs.
  rgb,

  /// Hue, saturation and lightness inputs.
  hsl,

  /// Hue, saturation and value inputs.
  hsv,

  /// A single hexadecimal color input.
  hex,
}

/// How a [MyColorPicker] presents its picker panel.
enum MyColorPickerPresentation {
  /// A color swatch that opens the panel in a popover.
  popover,

  /// A color swatch that opens the panel in a dialog.
  dialog,

  /// The panel is shown directly in the layout, without a trigger.
  inline,
}

enum _MyColorPickerPanelLayout { compact, stacked }

/// A [ValueNotifier] holding the color of a [MyColorPicker].
///
/// Pass it as [MyColorPicker.controller] to read or change the picked color
/// from code; while set, its value takes precedence over [MyColorPicker.value].
class MyColorPickerController extends ValueNotifier<Color> {
  /// Creates a controller with the given initial color.
  MyColorPickerController(super.value);

  /// Returns the color as a hex string with a leading `#`.
  ///
  /// The alpha channel comes first and is left out when [showAlpha] is false.
  String toHex({bool showAlpha = true}) => value
      .toHex(leadingHashSign: true)
      .let((hex) => showAlpha ? hex : '#${hex.substring(3)}');
}

/// Keeps the list of recently picked colors.
///
/// The most recent color comes first, a color appears at most once, and the
/// list never grows beyond [capacity]. Listeners are notified when it changes.
class MyColorHistoryController extends ChangeNotifier {
  /// Creates a history with the given [initialColors], truncated to [capacity].
  MyColorHistoryController({
    List<Color> initialColors = const [],
    this.capacity = 50,
  }) : _recentColors = List<Color>.of(initialColors.take(capacity));

  /// The maximum number of colors kept.
  final int capacity;
  final List<Color> _recentColors;

  /// The recent colors, most recent first, as an unmodifiable list.
  List<Color> get recentColors => List<Color>.unmodifiable(_recentColors);

  /// Records [color] as the most recent color.
  ///
  /// If it is already in the history it is moved to the front; the oldest
  /// colors
  /// beyond [capacity] are dropped.
  void add(Color color) {
    _recentColors.remove(color);
    _recentColors.insert(0, color);
    if (_recentColors.length > capacity) {
      _recentColors.removeRange(capacity, _recentColors.length);
    }
    notifyListeners();
  }

  /// Replaces the history with [colors], keeping at most [capacity] of them.
  void setColors(List<Color> colors) {
    _recentColors
      ..clear()
      ..addAll(colors.take(capacity));
    notifyListeners();
  }

  /// Removes all colors from the history.
  void clear() {
    _recentColors.clear();
    notifyListeners();
  }
}

/// Provides a [MyColorHistoryController] to the color pickers below it.
///
/// Pickers record committed colors in the nearest scope and show them as the
/// recent colors. Without a [controller] the scope creates and owns one
/// initialized with [initialColors].
class MyRecentColorsScope extends StatefulWidget {
  /// Creates a scope around [child].
  const MyRecentColorsScope({
    required this.child,
    super.key,
    this.controller,
    this.initialColors = const [],
    this.capacity = 50,
  });

  /// The widget below this scope.
  final Widget child;

  /// The history to provide.
  ///
  /// When null the scope creates its own.
  final MyColorHistoryController? controller;

  /// The colors of the history the scope creates when [controller] is null.
  final List<Color> initialColors;

  /// The capacity of the history the scope creates when [controller] is null.
  final int capacity;

  /// Returns the history of the closest scope above [context], or null if none.
  static MyColorHistoryController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_MyRecentColorsInherited>()
        ?.notifier;
  }

  /// Returns the history of the closest scope above [context].
  ///
  /// Throws a [FlutterError] if there is no [MyRecentColorsScope].
  static MyColorHistoryController of(BuildContext context) {
    final controller = maybeOf(context);
    if (controller == null) {
      throw FlutterError(
        'No MyRecentColorsScope found in context. Wrap the app or picker '
        'with MyRecentColorsScope.',
      );
    }
    return controller;
  }

  @override
  State<MyRecentColorsScope> createState() => _MyRecentColorsScopeState();
}

class _MyRecentColorsScopeState extends State<MyRecentColorsScope> {
  MyColorHistoryController? _controller;

  MyColorHistoryController get _effectiveController =>
      widget.controller ?? _controller!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _controller = MyColorHistoryController(
        initialColors: widget.initialColors,
        capacity: widget.capacity,
      );
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _MyRecentColorsInherited(
      notifier: _effectiveController,
      child: widget.child,
    );
  }
}

class _MyRecentColorsInherited
    extends InheritedNotifier<MyColorHistoryController> {
  const _MyRecentColorsInherited({
    required super.notifier,
    required super.child,
  });
}

/// Signature of a function that builds the label shown under the eye dropper
/// preview for the [color] under the pointer.
typedef MyEyeDropperPreviewLabelBuilder = Widget Function(
  BuildContext context,
  Color color,
);

/// A layer that lets the user pick a color from anywhere in its [child].
///
/// When a pick starts, the child is captured as an image and the pointer shows
/// a
/// magnifying preview of the pixels around it. Releasing the pointer picks the
/// color; Escape cancels. Place it above the content to sample, usually around
/// the whole app.
class MyEyeDropperLayer extends StatefulWidget {
  /// Creates an eye dropper layer around [child].
  const MyEyeDropperLayer({
    required this.child,
    super.key,
    this.showPreview = true,
    this.previewAlignment,
    this.previewSize = const Size(96, 96),
    this.previewScale = 8,
    this.previewLabelBuilder,
  });

  /// The content that is captured and sampled.
  final Widget child;

  /// Whether a magnified preview follows the pointer while picking.
  final bool showPreview;

  /// Where the preview is fixed within the layer.
  ///
  /// When null the preview follows the pointer.
  final AlignmentGeometry? previewAlignment;

  /// The size of the magnifier; its shorter side is used as the diameter.
  final Size previewSize;

  /// How many times the sampled pixels are magnified in the preview.
  final double previewScale;

  /// Builds the label shown under the preview.
  ///
  /// Defaults to the hex value of the color under the pointer.
  final MyEyeDropperPreviewLabelBuilder? previewLabelBuilder;

  /// Returns the state of the closest layer above [context], or null if none.
  static MyEyeDropperLayerState? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_MyEyeDropperInherited>()
        ?.state;
  }

  /// Returns the state of the closest layer above [context].
  ///
  /// Throws a [FlutterError] if there is no [MyEyeDropperLayer].
  static MyEyeDropperLayerState of(BuildContext context) {
    final state = maybeOf(context);
    if (state == null) {
      throw FlutterError(
        'No MyEyeDropperLayer found in context. Wrap the app with '
        'MyEyeDropperLayer before calling pickColorFromScreen.',
      );
    }
    return state;
  }

  @override
  State<MyEyeDropperLayer> createState() => MyEyeDropperLayerState();
}

/// The state of a [MyEyeDropperLayer], used to start a pick.
class MyEyeDropperLayerState extends State<MyEyeDropperLayer> {
  final GlobalKey _repaintKey = GlobalKey();
  final FocusNode _focusNode = FocusNode(debugLabel: 'MyEyeDropperLayer');
  Completer<Color?>? _activeSession;
  _ScreenshotResult? _screenshot;
  _EyeDropperPreview? _preview;
  Offset? _previewPosition;

  /// Starts picking a color from the screen and returns the picked color.
  ///
  /// Completes with null if the user cancels or the content cannot be captured.
  /// If a pick is already in progress its future is returned. The picked color
  /// is
  /// added to [history] when given.
  Future<Color?> pickColor([MyColorHistoryController? history]) async {
    if (!mounted) return null;
    if (_activeSession != null) return _activeSession!.future;

    final screenshot = await _capture();
    if (screenshot == null) return null;

    final completer = Completer<Color?>();
    setState(() {
      _activeSession = completer;
      _screenshot = screenshot;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });

    final result = await completer.future;
    if (result != null) history?.add(result);
    return result;
  }

  Future<_ScreenshotResult?> _capture() async {
    final renderObject = _repaintKey.currentContext?.findRenderObject();
    if (renderObject is! RenderRepaintBoundary) return null;
    final image = await renderObject.toImage(pixelRatio: 1);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final width = image.width;
    final height = image.height;
    image.dispose();
    if (byteData == null) return null;
    return _ScreenshotResult(
      bytes: byteData.buffer.asUint8List(),
      width: width,
      height: height,
    );
  }

  void _finish(Color? color) {
    if (_activeSession == null) return;
    final session = _activeSession!;
    setState(() {
      _activeSession = null;
      _screenshot = null;
      _preview = null;
      _previewPosition = null;
    });
    _focusNode.unfocus();
    session.complete(color);
  }

  @override
  void dispose() {
    _activeSession?.complete(null);
    _focusNode.dispose();
    super.dispose();
  }

  void _updatePreview(Offset position) {
    final screenshot = _screenshot;
    if (screenshot == null) return;
    final clamped = Offset(
      position.dx.clamp(0, (screenshot.width - 1).toDouble()),
      position.dy.clamp(0, (screenshot.height - 1).toDouble()),
    );
    setState(() {
      _previewPosition = position;
      _preview = _EyeDropperPreview(
        color: screenshot.colorAt(clamped),
        colors: screenshot.sample(
          clamped,
          Size.square(widget.previewSize.shortestSide / widget.previewScale),
        ),
      );
    });
  }

  Widget _buildPreview(BuildContext context) {
    final preview = _preview;
    final position = _previewPosition;
    if (!widget.showPreview || preview == null || position == null) {
      return const SizedBox.shrink();
    }
    final label =
        widget.previewLabelBuilder?.call(context, preview.color) ??
        Text(_formatColor(preview.color, showAlpha: false));
    final previewWidget = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: context.colorScheme.background,
            border: Border.all(color: context.colorScheme.border),
          ),
          child: Padding(
            padding: const EdgeInsets.all(1),
            child: ClipOval(
              child: SizedBox.square(
                dimension: widget.previewSize.shortestSide,
                child: CustomPaint(
                  painter: _EyeDropperPreviewPainter(
                    colors: preview.colors,
                    borderColor: context.colorScheme.border,
                    selectedColor: context.colorScheme.popoverForeground,
                  ),
                ),
              ),
            ),
          ),
        ),
        const MyGap(8),
        DecoratedBox(
          decoration: BoxDecoration(
            color: context.colorScheme.popover,
            borderRadius: MyBorderRadius.small,
            border: Border.all(color: context.colorScheme.border),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: label,
          ),
        ),
      ],
    );

    if (widget.previewAlignment != null) {
      return Positioned.fill(
        child: Align(
          alignment: widget.previewAlignment!.resolve(
            Directionality.of(context),
          ),
          child: previewWidget,
        ),
      );
    }

    return Positioned.fill(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final estimatedHeight = widget.previewSize.height + 44;
          final left = (position.dx + 12).clamp(
            0.0,
            (constraints.maxWidth - widget.previewSize.width - 4).clamp(
              0.0,
              double.infinity,
            ),
          );
          final top = (position.dy + 12).clamp(
            0.0,
            (constraints.maxHeight - estimatedHeight).clamp(
              0.0,
              double.infinity,
            ),
          );
          return Stack(
            children: [Positioned(left: left, top: top, child: previewWidget)],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final picking = _activeSession != null;
    return _MyEyeDropperInherited(
      state: this,
      child: Focus(
        focusNode: _focusNode,
        onKeyEvent: (_, event) {
          if (picking &&
              event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.escape) {
            _finish(null);
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: MouseRegion(
          cursor: picking ? SystemMouseCursors.precise : MouseCursor.defer,
          onHover: picking
              ? (event) => _updatePreview(event.localPosition)
              : null,
          child: Listener(
            key: picking ? const Key('my-eye-dropper-active-layer') : null,
            behavior: HitTestBehavior.translucent,
            onPointerDown: picking
                ? (event) => _updatePreview(event.localPosition)
                : null,
            onPointerMove: picking
                ? (event) => _updatePreview(event.localPosition)
                : null,
            onPointerUp: picking
                ? (event) {
                    final screenshot = _screenshot;
                    _finish(screenshot?.colorAt(event.localPosition));
                  }
                : null,
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                IgnorePointer(
                  ignoring: picking,
                  child: RepaintBoundary(key: _repaintKey, child: widget.child),
                ),
                _buildPreview(context),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MyEyeDropperInherited extends InheritedWidget {
  const _MyEyeDropperInherited({required this.state, required super.child});

  final MyEyeDropperLayerState state;

  @override
  bool updateShouldNotify(_MyEyeDropperInherited oldWidget) =>
      state != oldWidget.state;
}

/// What screen readers announce for the parts of a [MyColorPicker] panel
/// that have no visible text.
///
/// Every string defaults to English; pass translated ones through
/// [MyColorPicker.semanticLabels].
@immutable
class MyColorPickerSemanticLabels {
  /// Creates the labels, each defaulting to English.
  const MyColorPickerSemanticLabels({
    this.hue = 'Hue',
    this.opacity = 'Opacity',
    this.colorPlane = 'Color',
    this.saturation = 'Saturation',
    this.brightness = 'Brightness',
    this.lightness = 'Lightness',
    this.pickFromScreen = 'Pick a color from the screen',
    this.recentColors = 'Recent colors',
  });

  /// The label of the hue slider.
  final String hue;

  /// The label of the opacity slider.
  final String opacity;

  /// The label of the saturation and brightness (or lightness) plane.
  final String colorPlane;

  /// The name of the saturation in the value of the plane.
  final String saturation;

  /// The name of the brightness in the value of the plane, in the RGB, HSV
  /// and hex modes.
  final String brightness;

  /// The name of the lightness in the value of the plane, in the HSL mode.
  final String lightness;

  /// The label of the eye dropper button.
  final String pickFromScreen;

  /// The label of the button that shows the recent colors.
  final String recentColors;

  @override
  bool operator ==(Object other) =>
      other is MyColorPickerSemanticLabels &&
      other.hue == hue &&
      other.opacity == opacity &&
      other.colorPlane == colorPlane &&
      other.saturation == saturation &&
      other.brightness == brightness &&
      other.lightness == lightness &&
      other.pickFromScreen == pickFromScreen &&
      other.recentColors == recentColors;

  @override
  int get hashCode => Object.hash(
    hue,
    opacity,
    colorPlane,
    saturation,
    brightness,
    lightness,
    pickFromScreen,
    recentColors,
  );
}

/// A control for choosing a color, with RGB, HSL, HSV and hex inputs.
///
/// Depending on [presentation] it is shown as a color swatch that opens the
/// picker in a popover or a dialog, or as the picker panel itself. Changes are
/// reported through [onChanging] while dragging and [onChanged] once committed.
///
/// ```dart
/// MyColorPicker(
///   value: color,
///   showAlpha: true,
///   onChanged: (value) => setState(() => color = value),
/// )
/// ```
class MyColorPicker extends StatefulWidget {
  /// Creates a color picker showing [value].
  const MyColorPicker({
    required this.value,
    super.key,
    this.controller,
    this.onChanged,
    this.onChanging,
    this.enabled = true,
    this.showAlpha = false,
    this.showLabel = false,
    this.showHistory = true,
    this.enableEyeDropper = true,
    this.initialMode = MyColorPickerMode.rgb,
    this.presentation = MyColorPickerPresentation.popover,
    this.placeholder,
    this.dialogTitle,
    this.popoverAnchor,
    this.popoverPadding,
    this.popoverGroupId,
    this.width,
    this.semanticLabels = const MyColorPickerSemanticLabels(),
  });

  /// The current color.
  ///
  /// Ignored in favor of [controller]'s value when a controller is given.
  final Color value;

  /// Optionally holds the color; changes are written to it and its changes
  /// rebuild the picker.
  final MyColorPickerController? controller;

  /// Called with the color once a change is committed.
  final ValueChanged<Color>? onChanged;

  /// Called continuously with the color while the user is adjusting it.
  final ValueChanged<Color>? onChanging;

  /// Whether the swatch can be tapped to open the picker.
  final bool enabled;

  /// Whether the opacity can be edited and is included in the displayed value.
  final bool showAlpha;

  /// Whether the color value (or [placeholder]) is shown next to the swatch.
  final bool showLabel;

  /// Whether the recent colors of the enclosing [MyRecentColorsScope] are
  /// offered.
  final bool showHistory;

  /// Whether the picker offers picking a color from the screen.
  ///
  /// Requires a [MyEyeDropperLayer] above the picker.
  final bool enableEyeDropper;

  /// The color model shown first.
  final MyColorPickerMode initialMode;

  /// How the picker panel is presented.
  final MyColorPickerPresentation presentation;

  /// Shown in place of the color value next to the swatch when [showLabel] is
  /// true.
  final Widget? placeholder;

  /// The title of the dialog when [presentation] is
  /// [MyColorPickerPresentation.dialog]. Defaults to
  /// [MyTranslations.selectColor].
  final Widget? dialogTitle;

  /// Where the popover is placed relative to the swatch when [presentation] is
  /// [MyColorPickerPresentation.popover].
  final MyAnchorBase? popoverAnchor;

  /// The padding inside the popover; defaults to 12 on all sides.
  final EdgeInsetsGeometry? popoverPadding;

  /// The group id of the popover, shared with the overlays opened from the
  /// panel.
  ///
  /// An internal id is used when null.
  final Object? popoverGroupId;

  /// The width of the swatch button; not used by the inline presentation.
  final double? width;

  /// What screen readers announce for the sliders, the color plane and the
  /// icon buttons of the panel.
  ///
  /// The sliders and the plane are adjustable: screen readers change them in
  /// steps, and with the keyboard the arrow keys move them by one step and
  /// page up and page down by ten. Recent colors are read as their hex value
  /// and are selected when they match the color.
  final MyColorPickerSemanticLabels semanticLabels;

  /// Lets the user pick a color from the screen and returns it.
  ///
  /// Uses the closest [MyEyeDropperLayer] above [context], which must exist,
  /// and
  /// records the result in the closest [MyRecentColorsScope], if any. Completes
  /// with null if the pick is cancelled.
  static Future<Color?> pickColorFromScreen(BuildContext context) {
    return MyEyeDropperLayer.of(context)
        .pickColor(MyRecentColorsScope.maybeOf(context));
  }

  @override
  State<MyColorPicker> createState() => _MyColorPickerState();
}

class _MyColorPickerState extends State<MyColorPicker> {
  late final MyPopoverController _popoverController;
  late final Object _internalPopoverGroupId;
  Color? _previewValue;

  Color get _effectiveValue =>
      widget.controller?.value ?? _previewValue ?? widget.value;

  Object get _effectivePopoverGroupId =>
      widget.popoverGroupId ?? _internalPopoverGroupId;

  /// A color reported by typing in an input but not yet recorded in the
  /// recent colors: that waits for the input to be committed (submitted or
  /// unfocused) or the popover to close, so each keystroke isn't recorded.
  Color? _pendingHistory;

  @override
  void initState() {
    super.initState();
    _popoverController = MyPopoverController()..addListener(_onPopoverChanged);
    _internalPopoverGroupId = Object();
    widget.controller?.addListener(_onControllerChanged);
  }

  void _onPopoverChanged() {
    if (!_popoverController.isOpen) _commitHistory();
  }

  @override
  void didUpdateWidget(covariant MyColorPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      _previewValue = null;
    }
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller?.removeListener(_onControllerChanged);
      widget.controller?.addListener(_onControllerChanged);
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onControllerChanged);
    _popoverController
      ..removeListener(_onPopoverChanged)
      ..dispose();
    super.dispose();
  }

  void _onControllerChanged() => setState(() {});

  void _handleChanging(Color color) {
    setState(() => _previewValue = color);
    widget.onChanging?.call(color);
  }

  void _handleChanged(Color color) {
    setState(() => _previewValue = color);
    widget.controller?.value = color;
    widget.onChanged?.call(color);
    _pendingHistory = null;
    MyRecentColorsScope.maybeOf(context)?.add(color);
  }

  // A keystroke in an input: reported like a commit, but recorded in the
  // recent colors only by [_commitHistory].
  void _handleEdited(Color color) {
    setState(() => _previewValue = color);
    widget.controller?.value = color;
    widget.onChanged?.call(color);
    _pendingHistory = color;
  }

  void _commitHistory() {
    final color = _pendingHistory;
    if (color == null || !mounted) return;
    _pendingHistory = null;
    MyRecentColorsScope.maybeOf(context)?.add(color);
  }

  Future<Color?> _pickFromScreen() {
    final layer = MyEyeDropperLayer.maybeOf(context);
    if (layer == null) return Future<Color?>.value();
    return layer.pickColor(MyRecentColorsScope.maybeOf(context));
  }

  Future<void> _pickFromPopover() async {
    _popoverController.hide();
    await Future<void>.delayed(const Duration(milliseconds: 170));
    if (!mounted) return;
    final result = await _pickFromScreen();
    if (!mounted) return;
    if (result != null) {
      _handleChanged(
        _withPreviousAlpha(result, _effectiveValue, widget.showAlpha),
      );
    }
    _popoverController.show();
  }

  Future<void> _openDialog() async {
    if (!widget.enabled) return;
    final themeData = context.theme;
    final history = MyRecentColorsScope.maybeOf(context);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (!mounted) return;
    var draft = _effectiveValue;
    var showHistoryView = false;

    while (mounted) {
      final result = await MyDialog.show<_ColorPickerDialogResult>(
        context: context,
        builder: (context) {
          return MyTheme(
            data: themeData,
            child: StatefulBuilder(
              builder: (context, setDialogState) {
                final availableWidth = MediaQuery.sizeOf(context).width - 32;
                final dialogWidth = availableWidth.clamp(280.0, 390.0);
                return SafeArea(
                  child: Center(
                    child: Material(
                      color: context.colorScheme.popover,
                      borderRadius: MyBorderRadius.extraLarge,
                      child: SizedBox(
                        width: dialogWidth,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              DefaultTextStyle(
                                style: context.textTheme.titleMedium,
                                child:
                                    widget.dialogTitle ??
                                    Text(
                                      MyTranslations.of(context).selectColor,
                                    ),
                              ),
                              const MyGap(16),
                              _MyColorPickerPanel(
                                semanticLabels: widget.semanticLabels,
                                value: draft,
                                initialMode: widget.initialMode,
                                showAlpha: widget.showAlpha,
                                showHistory: widget.showHistory,
                                showHistoryView: showHistoryView,
                                showToolButtons: false,
                                enableEyeDropper: false,
                                layout: _MyColorPickerPanelLayout.stacked,
                                overlayGroupId: _effectivePopoverGroupId,
                                historyController: history,
                                onHistorySelected: (_) => setDialogState(
                                  () => showHistoryView = false,
                                ),
                                onChanging: (color) {
                                  setDialogState(() => draft = color);
                                  widget.onChanging?.call(color);
                                },
                                onChanged: (color) {
                                  setDialogState(() => draft = color);
                                },
                              ),
                              const MyGap(16),
                              Row(
                                children: [
                                  if (widget.enableEyeDropper)
                                    _LabelledIconButton(
                                      label:
                                          widget.semanticLabels.pickFromScreen,
                                      onTap: () => Navigator.of(context).pop(
                                        _ColorPickerDialogResult.pick(draft),
                                      ),
                                      child: MyButton(
                                        key: const Key(
                                          'my-color-picker-dialog-eye-dropper',
                                        ),
                                        type: MyButtonType.outline,
                                        shape: MyButtonShape.square,
                                        icon: LucideIcons.pipette,
                                        onTap: () => Navigator.of(context).pop(
                                          _ColorPickerDialogResult.pick(draft),
                                        ),
                                      ),
                                    ),
                                  if (widget.enableEyeDropper) const MyGap(8),
                                  if (widget.showHistory)
                                    _LabelledIconButton(
                                      label: widget.semanticLabels.recentColors,
                                      toggled: showHistoryView,
                                      onTap: () => setDialogState(
                                        () =>
                                            showHistoryView = !showHistoryView,
                                      ),
                                      child: MyButton(
                                        key: const Key(
                                          'my-color-picker-dialog-history',
                                        ),
                                        type: showHistoryView
                                            ? MyButtonType.primary
                                            : MyButtonType.outline,
                                        shape: MyButtonShape.square,
                                        icon: LucideIcons.history,
                                        onTap: () => setDialogState(
                                          () => showHistoryView =
                                              !showHistoryView,
                                        ),
                                      ),
                                    ),
                                  const Spacer(),
                                  MyButton(
                                    key: const Key(
                                      'my-color-picker-dialog-cancel',
                                    ),
                                    text: MyTranslations.of(context).cancel,
                                    type: MyButtonType.outline,
                                    onTap: () => Navigator.of(context).pop(),
                                  ),
                                  const MyGap(8),
                                  MyButton(
                                    key: const Key(
                                      'my-color-picker-dialog-save',
                                    ),
                                    text: MyTranslations.of(context).save,
                                    onTap: () => Navigator.of(
                                      context,
                                    ).pop(_ColorPickerDialogResult.save(draft)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      );

      if (!mounted || result == null) return;
      draft = result.color;
      if (result.pickFromScreen) {
        final picked = await _pickFromScreen();
        if (!mounted) return;
        if (picked != null) {
          draft = _withPreviousAlpha(picked, draft, widget.showAlpha);
        }
        continue;
      }
      _handleChanged(draft);
      return;
    }
  }

  Widget _buildPanel({
    _MyColorPickerPanelLayout layout = _MyColorPickerPanelLayout.stacked,
    Future<void> Function()? onEyeDropperRequested,
  }) {
    return _MyColorPickerPanel(
      semanticLabels: widget.semanticLabels,
      value: _effectiveValue,
      initialMode: widget.initialMode,
      showAlpha: widget.showAlpha,
      showHistory: widget.showHistory,
      enableEyeDropper: widget.enableEyeDropper,
      layout: layout,
      overlayGroupId: _effectivePopoverGroupId,
      onEyeDropperRequested: onEyeDropperRequested,
      onChanging: _handleChanging,
      onChanged: _handleChanged,
      onEdited: _handleEdited,
      onEditCommitted: _commitHistory,
    );
  }

  Widget _buildTrigger() {
    return _ColorPickerTrigger(
      color: _effectiveValue,
      enabled: widget.enabled,
      showLabel: widget.showLabel,
      showAlpha: widget.showAlpha,
      placeholder: widget.placeholder,
      width: widget.width,
      onTap: switch (widget.presentation) {
        MyColorPickerPresentation.dialog => _openDialog,
        MyColorPickerPresentation.popover => _popoverController.toggle,
        MyColorPickerPresentation.inline => null,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.presentation == MyColorPickerPresentation.inline) {
      return _buildPanel();
    }

    if (widget.presentation == MyColorPickerPresentation.dialog) {
      return _buildTrigger();
    }

    return MyPopover(
      controller: _popoverController,
      groupId: _effectivePopoverGroupId,
      anchor: widget.popoverAnchor,
      padding: widget.popoverPadding ?? const EdgeInsets.all(12),
      popover: (context) {
        final availableWidth = MediaQuery.sizeOf(context).width - 24;
        return SizedBox(
          width: availableWidth.clamp(280.0, 420.0),
          child: _buildPanel(
            layout: _MyColorPickerPanelLayout.compact,
            onEyeDropperRequested: _pickFromPopover,
          ),
        );
      },
      child: _buildTrigger(),
    );
  }
}

class _ColorPickerDialogResult {
  const _ColorPickerDialogResult._({
    required this.color,
    required this.pickFromScreen,
  });

  const _ColorPickerDialogResult.save(Color color)
    : this._(color: color, pickFromScreen: false);

  const _ColorPickerDialogResult.pick(Color color)
    : this._(color: color, pickFromScreen: true);

  final Color color;
  final bool pickFromScreen;
}

/// A form field that holds the color chosen with a [MyColorPicker].
///
/// The other parameters are passed on to the [MyColorPicker] it shows.
class MyColorPickerFormField extends MyFormBuilderField<Color> {
  /// Creates a form field showing a color picker with the given [initialValue].
  MyColorPickerFormField({
    required super.initialValue,
    super.key,
    super.id,
    super.onSaved,
    super.validator,
    super.enabled,
    super.autovalidateMode,
    super.restorationId,
    super.label,
    super.error,
    super.description,
    super.onChanged,
    super.valueTransformer,
    super.onReset,
    super.decorationBuilder,
    bool showAlpha = false,
    bool showLabel = false,
    bool showHistory = true,
    bool enableEyeDropper = true,
    MyColorPickerMode initialMode = MyColorPickerMode.rgb,
    MyColorPickerPresentation presentation = MyColorPickerPresentation.popover,
    Widget? placeholder,
    Widget? dialogTitle,
    MyAnchorBase? popoverAnchor,
    EdgeInsetsGeometry? popoverPadding,
    Object? popoverGroupId,
  }) : super(
         builder: (field) {
           return MyColorPicker(
             value: field.value ?? initialValue!,
             enabled: field.widget.enabled,
             showAlpha: showAlpha,
             showLabel: showLabel,
             showHistory: showHistory,
             enableEyeDropper: enableEyeDropper,
             initialMode: initialMode,
             presentation: presentation,
             placeholder: placeholder,
             dialogTitle: dialogTitle,
             popoverAnchor: popoverAnchor,
             popoverPadding: popoverPadding,
             popoverGroupId: popoverGroupId,
             onChanged: field.didChange,
           );
         },
       );
}

class _ColorPickerTrigger extends StatelessWidget {
  const _ColorPickerTrigger({
    required this.color,
    required this.enabled,
    required this.showLabel,
    required this.showAlpha,
    this.placeholder,
    this.width,
    this.onTap,
  });

  final Color color;
  final bool enabled;
  final bool showLabel;
  final bool showAlpha;
  final Widget? placeholder;
  final double? width;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final swatch = _ColorSwatch(color: color, size: 24);
    final child = showLabel
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child:
                    placeholder ??
                    Text(
                      _formatColor(color, showAlpha: showAlpha),
                      overflow: TextOverflow.ellipsis,
                    ),
              ),
              const MyGap(10),
              swatch,
            ],
          )
        : swatch;

    final button = MyButton(
      enabled: enabled,
      type: MyButtonType.outline,
      shape: MyButtonShape.rectangle,
      width: width,
      padding: showLabel
          ? const EdgeInsets.symmetric(horizontal: 10, vertical: 5)
          : const EdgeInsets.all(3),
      onTap: onTap,
      child: child,
    );
    return _LabelledIconButton(
      label:
          '${MyTranslations.of(context).selectColor}, '
          '${_formatColor(color, showAlpha: showAlpha)}',
      enabled: enabled,
      onTap: onTap,
      child: button,
    );
  }
}

class _MyColorPickerPanel extends StatefulWidget {
  const _MyColorPickerPanel({
    required this.value,
    required this.initialMode,
    required this.showAlpha,
    required this.showHistory,
    required this.enableEyeDropper,
    required this.layout,
    required this.overlayGroupId,
    this.showHistoryView,
    this.showToolButtons = true,
    this.historyController,
    this.onEyeDropperRequested,
    this.onHistorySelected,
    this.onChanged,
    this.onChanging,
    this.onEdited,
    this.onEditCommitted,
    this.semanticLabels = const MyColorPickerSemanticLabels(),
  });

  final MyColorPickerSemanticLabels semanticLabels;
  final Color value;
  final MyColorPickerMode initialMode;
  final bool showAlpha;
  final bool showHistory;
  final bool enableEyeDropper;
  final _MyColorPickerPanelLayout layout;
  final Object overlayGroupId;
  final bool? showHistoryView;
  final bool showToolButtons;
  final MyColorHistoryController? historyController;
  final Future<void> Function()? onEyeDropperRequested;
  final ValueChanged<Color>? onHistorySelected;
  final ValueChanged<Color>? onChanged;
  final ValueChanged<Color>? onChanging;

  /// Called for each edit in an input; [onChanged] is used when null.
  final ValueChanged<Color>? onEdited;

  /// Called when an edited input is submitted or loses focus.
  final VoidCallback? onEditCommitted;

  @override
  State<_MyColorPickerPanel> createState() => _MyColorPickerPanelState();
}

class _MyColorPickerPanelState extends State<_MyColorPickerPanel> {
  late MyColorPickerMode _mode;
  late Color _value;

  /// The edited color as hue, saturation and value: the source of truth for
  /// the plane, the hue slider and the HSL/HSV inputs. Greys, black and white
  /// have no hue of their own, so deriving it from [_value] would reset it to
  /// red (0) whenever the color passes through one.
  late HSVColor _hsv;
  bool _showHistory = false;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
    _value = widget.value;
    _hsv = HSVColor.fromColor(widget.value);
  }

  @override
  void didUpdateWidget(covariant _MyColorPickerPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A value equal to ours is the parent echoing our own change.
    if (oldWidget.value != widget.value && widget.value != _value) {
      _setColor(widget.value);
    }
  }

  void _setColor(Color color) {
    _hsv = _hsvFor(color, previous: _hsv, previousColor: _value);
    _value = color;
  }

  void _setHsv(HSVColor hsv) {
    _hsv = hsv;
    _value = hsv.toColor();
  }

  void _emitChanging(Color color) {
    setState(() => _setColor(color));
    widget.onChanging?.call(color);
  }

  void _emitChanged(Color color) {
    setState(() => _setColor(color));
    widget.onChanged?.call(color);
  }

  void _emitHsvChanging(HSVColor hsv) {
    setState(() => _setHsv(hsv));
    widget.onChanging?.call(_value);
  }

  void _emitHsvChanged(HSVColor hsv) {
    setState(() => _setHsv(hsv));
    widget.onChanged?.call(_value);
  }

  void _emitEdited(Color color) {
    setState(() => _setColor(color));
    (widget.onEdited ?? widget.onChanged)?.call(color);
  }

  void _emitHsvEdited(HSVColor hsv) {
    setState(() => _setHsv(hsv));
    (widget.onEdited ?? widget.onChanged)?.call(_value);
  }

  void _selectHistoryColor(Color color) {
    setState(() {
      _setColor(color);
      if (widget.layout == _MyColorPickerPanelLayout.stacked &&
          widget.showHistoryView == null) {
        _showHistory = false;
      }
    });
    widget.onChanged?.call(color);
    widget.onHistorySelected?.call(color);
  }

  Future<void> _pickFromScreen() async {
    if (widget.onEyeDropperRequested case final callback?) {
      await callback();
      return;
    }
    final scope = MyEyeDropperLayer.maybeOf(context);
    if (scope == null) return;
    final result = await scope.pickColor(MyRecentColorsScope.maybeOf(context));
    if (result != null && mounted) {
      _emitChanged(_withPreviousAlpha(result, _value, widget.showAlpha));
    }
  }

  bool get _historyVisible => widget.showHistoryView ?? _showHistory;

  Widget _buildPlane() {
    return RepaintBoundary(
      child: _ColorPlane(
        labels: widget.semanticLabels,
        color: _value,
        hsv: _hsv,
        mode: _mode,
        onChanging: _emitHsvChanging,
        onChanged: _emitHsvChanged,
      ),
    );
  }

  Widget _buildCompact(MyColorHistoryController? history) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 252,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Center(
                  child: AspectRatio(aspectRatio: 1, child: _buildPlane()),
                ),
              ),
              const MyGap(12),
              SizedBox(
                width: 24,
                child: RepaintBoundary(
                  child: _HueSlider(
                    label: widget.semanticLabels.hue,
                    color: _value,
                    hsv: _hsv,
                    axis: Axis.vertical,
                    onChanging: _emitHsvChanging,
                    onChanged: _emitHsvChanged,
                  ),
                ),
              ),
              if (widget.showAlpha) ...[
                const MyGap(8),
                SizedBox(
                  width: 24,
                  child: RepaintBoundary(
                    child: _AlphaSlider(
                      label: widget.semanticLabels.opacity,
                      color: _value,
                      axis: Axis.vertical,
                      onChanging: _emitChanging,
                      onChanged: _emitChanged,
                    ),
                  ),
                ),
              ],
              if (widget.showHistory && history != null) ...[
                const MyGap(12),
                SizedBox(
                  width: 68,
                  child: _ColorHistoryGrid(
                    controller: history,
                    selectedColor: _value,
                    crossAxisCount: 2,
                    slotCount: 14,
                    spacing: 4,
                    onSelected: _selectHistoryColor,
                  ),
                ),
              ],
            ],
          ),
        ),
        const MyGap(12),
        _buildControlRow(history, showHistoryButton: false),
      ],
    );
  }

  Widget _buildStacked(MyColorHistoryController? history) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_historyVisible && widget.showHistory && history != null)
          _ColorHistoryGrid(
            controller: history,
            selectedColor: _value,
            slotCount: 16,
            onSelected: _selectHistoryColor,
          )
        else ...[
          AspectRatio(aspectRatio: 1, child: _buildPlane()),
          const MyGap(12),
          SizedBox(
            height: 24,
            child: RepaintBoundary(
              child: _HueSlider(
                label: widget.semanticLabels.hue,
                color: _value,
                hsv: _hsv,
                axis: Axis.horizontal,
                onChanging: _emitHsvChanging,
                onChanged: _emitHsvChanged,
              ),
            ),
          ),
          if (widget.showAlpha) ...[
            const MyGap(8),
            SizedBox(
              height: 24,
              child: RepaintBoundary(
                child: _AlphaSlider(
                  label: widget.semanticLabels.opacity,
                  color: _value,
                  axis: Axis.horizontal,
                  onChanging: _emitChanging,
                  onChanged: _emitChanged,
                ),
              ),
            ),
          ],
        ],
        const MyGap(12),
        _buildControlRow(history, showHistoryButton: true),
      ],
    );
  }

  Widget _buildControlRow(
    MyColorHistoryController? history, {
    required bool showHistoryButton,
  }) {
    final showEyeDropper = widget.showToolButtons && widget.enableEyeDropper;
    final showHistoryToggle =
        widget.showToolButtons &&
        showHistoryButton &&
        widget.showHistory &&
        history != null;
    return Row(
      spacing: 8,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (showEyeDropper)
          _LabelledIconButton(
            label: widget.semanticLabels.pickFromScreen,
            onTap: _pickFromScreen,
            child: MyButton(
              key: const Key('my-color-picker-eye-dropper'),
              height: 40,
              width: 40,
              type: MyButtonType.outline,
              shape: MyButtonShape.square,
              icon: LucideIcons.pipette,
              onTap: _pickFromScreen,
            ),
          ),
        if (showHistoryToggle)
          _LabelledIconButton(
            label: widget.semanticLabels.recentColors,
            toggled: _historyVisible,
            onTap: () => setState(() => _showHistory = !_showHistory),
            child: MyButton(
              key: const Key('my-color-picker-history-toggle'),
              type: _historyVisible
                  ? MyButtonType.primary
                  : MyButtonType.outline,
              shape: MyButtonShape.square,
              icon: LucideIcons.history,
              onTap: () => setState(() => _showHistory = !_showHistory),
            ),
          ),
        Expanded(
          child: _ColorInputs(
            value: _value,
            hsv: _hsv,
            mode: _mode,
            showAlpha: widget.showAlpha,
            overlayGroupId: widget.overlayGroupId,
            onModeChanged: (mode) => setState(() => _mode = mode),
            onChanged: _emitEdited,
            onHsvChanged: _emitHsvEdited,
            onCommitted: widget.onEditCommitted,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final history =
        widget.historyController ?? MyRecentColorsScope.maybeOf(context);
    if (widget.layout == _MyColorPickerPanelLayout.stacked) {
      return _buildStacked(history);
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 390) return _buildStacked(history);
        return _buildCompact(history);
      },
    );
  }
}

class _ColorInputs extends StatelessWidget {
  const _ColorInputs({
    required this.value,
    required this.hsv,
    required this.mode,
    required this.showAlpha,
    required this.overlayGroupId,
    required this.onModeChanged,
    required this.onChanged,
    required this.onHsvChanged,
    this.onCommitted,
  });

  final Color value;
  final HSVColor hsv;
  final MyColorPickerMode mode;
  final bool showAlpha;
  final Object overlayGroupId;
  final ValueChanged<MyColorPickerMode> onModeChanged;
  final ValueChanged<Color> onChanged;
  final ValueChanged<HSVColor> onHsvChanged;
  final VoidCallback? onCommitted;

  @override
  Widget build(BuildContext context) {
    final inputs = switch (mode) {
      MyColorPickerMode.rgb => _buildRgbInputs(),
      MyColorPickerMode.hsl => _buildHslInputs(),
      MyColorPickerMode.hsv => _buildHsvInputs(),
      MyColorPickerMode.hex => _buildHexInputs(),
    };
    final selector = SizedBox(
      height: 40,
      width: 86,
      child: MySelect<MyColorPickerMode>(
        key: const Key('my-color-picker-mode-select'),
        initialValue: mode,
        groupId: overlayGroupId,
        selectedOptionBuilder: (context, value) => Text(_modeLabel(value)),
        options: [
          for (final item in MyColorPickerMode.values)
            MyOption(value: item, child: Text(_modeLabel(item))),
        ],
        onChanged: (value) {
          if (value != null) onModeChanged(value);
        },
      ),
    );
    final requiredWidth =
        92 +
        8 +
        switch (mode) {
          MyColorPickerMode.rgb ||
          MyColorPickerMode.hsl ||
          MyColorPickerMode.hsv => inputs.length * 58,
          MyColorPickerMode.hex => showAlpha ? 118 : 96,
        };
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= requiredWidth) {
          return Row(spacing: 6, children: [selector, ...inputs]);
        }
        return Wrap(
          spacing: 6,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [selector, ...inputs],
        );
      },
    );
  }

  List<Widget> _buildRgbInputs() {
    return [
      _NumberInput(
        key: const Key('my-color-picker-r-input'),
        value: _channel(value.r).toString(),
        placeholder: 'R',
        max: 255,
        onCommitted: onCommitted,
        onChanged: (number) =>
            onChanged(value.withValues(red: number.clamp(0, 255) / 255)),
      ),
      _NumberInput(
        key: const Key('my-color-picker-g-input'),
        value: _channel(value.g).toString(),
        placeholder: 'G',
        max: 255,
        onCommitted: onCommitted,
        onChanged: (number) =>
            onChanged(value.withValues(green: number.clamp(0, 255) / 255)),
      ),
      _NumberInput(
        key: const Key('my-color-picker-b-input'),
        value: _channel(value.b).toString(),
        placeholder: 'B',
        max: 255,
        onCommitted: onCommitted,
        onChanged: (number) =>
            onChanged(value.withValues(blue: number.clamp(0, 255) / 255)),
      ),
      if (showAlpha)
        _NumberInput(
          key: const Key('my-color-picker-a-input'),
          value: _channel(value.a).toString(),
          placeholder: 'A',
          max: 255,
          onCommitted: onCommitted,
          onChanged: (number) =>
              onChanged(value.withValues(alpha: number.clamp(0, 255) / 255)),
        ),
    ];
  }

  List<Widget> _buildHslInputs() {
    final hsl = _hsvToHsl(hsv);
    void emit(HSLColor next) => onHsvChanged(_hslToHsv(next));
    return [
      _NumberInput(
        key: const Key('my-color-picker-hsl-h-input'),
        value: hsl.hue.round().toString(),
        placeholder: 'H',
        max: 360,
        onCommitted: onCommitted,
        onChanged: (number) =>
            emit(hsl.withHue(number.clamp(0, 360).toDouble())),
      ),
      _NumberInput(
        key: const Key('my-color-picker-hsl-s-input'),
        value: (hsl.saturation * 100).round().toString(),
        placeholder: 'S',
        max: 100,
        onCommitted: onCommitted,
        onChanged: (number) =>
            emit(hsl.withSaturation(number.clamp(0, 100) / 100)),
      ),
      _NumberInput(
        key: const Key('my-color-picker-hsl-l-input'),
        value: (hsl.lightness * 100).round().toString(),
        placeholder: 'L',
        max: 100,
        onCommitted: onCommitted,
        onChanged: (number) =>
            emit(hsl.withLightness(number.clamp(0, 100) / 100)),
      ),
      if (showAlpha)
        _NumberInput(
          key: const Key('my-color-picker-hsl-a-input'),
          value: (value.a * 100).round().toString(),
          placeholder: 'A',
          max: 100,
          onCommitted: onCommitted,
          onChanged: (number) =>
              onHsvChanged(hsv.withAlpha(number.clamp(0, 100) / 100)),
        ),
    ];
  }

  List<Widget> _buildHsvInputs() {
    return [
      _NumberInput(
        key: const Key('my-color-picker-hsv-h-input'),
        value: hsv.hue.round().toString(),
        placeholder: 'H',
        max: 360,
        onCommitted: onCommitted,
        onChanged: (number) =>
            onHsvChanged(hsv.withHue(number.clamp(0, 360).toDouble())),
      ),
      _NumberInput(
        key: const Key('my-color-picker-hsv-s-input'),
        value: (hsv.saturation * 100).round().toString(),
        placeholder: 'S',
        max: 100,
        onCommitted: onCommitted,
        onChanged: (number) =>
            onHsvChanged(hsv.withSaturation(number.clamp(0, 100) / 100)),
      ),
      _NumberInput(
        key: const Key('my-color-picker-hsv-v-input'),
        value: (hsv.value * 100).round().toString(),
        placeholder: 'V',
        max: 100,
        onCommitted: onCommitted,
        onChanged: (number) =>
            onHsvChanged(hsv.withValue(number.clamp(0, 100) / 100)),
      ),
      if (showAlpha)
        _NumberInput(
          key: const Key('my-color-picker-hsv-a-input'),
          value: (value.a * 100).round().toString(),
          placeholder: 'A',
          max: 100,
          onCommitted: onCommitted,
          onChanged: (number) =>
              onHsvChanged(hsv.withAlpha(number.clamp(0, 100) / 100)),
        ),
    ];
  }

  List<Widget> _buildHexInputs() {
    return [
      SizedBox(
        width: showAlpha ? 118 : 96,
        child: _TextValueInput(
          key: const Key('my-color-picker-hex-input'),
          value: _formatColor(value, showAlpha: showAlpha),
          placeholder: showAlpha ? '#AARRGGBB' : '#RRGGBB',
          onCommitted: onCommitted,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[#a-fA-F0-9]')),
            LengthLimitingTextInputFormatter(showAlpha ? 9 : 7),
          ],
          onChanged: (text) {
            final normalized = text.trim().replaceFirst('#', '');
            if (normalized.length == 6 || normalized.length == 8) {
              try {
                final parsed = normalized.fromHex();
                onChanged(
                  showAlpha ? parsed : parsed.withValues(alpha: value.a),
                );
              } on FormatException {
                return;
              }
            }
          },
        ),
      ),
    ];
  }
}

class _NumberInput extends StatelessWidget {
  const _NumberInput({
    required this.value,
    required this.placeholder,
    required this.max,
    required this.onChanged,
    this.onCommitted,
    super.key,
  });

  final String value;
  final String placeholder;
  final int max;
  final ValueChanged<double> onChanged;
  final VoidCallback? onCommitted;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      width: 58,
      child: _TextValueInput(
        value: value,
        placeholder: placeholder,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(max == 360 ? 3 : 3),
        ],
        onCommitted: onCommitted,
        onChanged: (text) {
          final number = double.tryParse(text);
          if (number != null) onChanged(number);
        },
      ),
    );
  }
}

class _TextValueInput extends StatefulWidget {
  const _TextValueInput({
    required this.value,
    required this.placeholder,
    required this.onChanged,
    this.onCommitted,
    this.keyboardType,
    this.inputFormatters,
    super.key,
  });

  final String value;
  final String placeholder;
  final ValueChanged<String> onChanged;

  /// Called once edits are committed: on submit or when focus leaves.
  final VoidCallback? onCommitted;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  @override
  State<_TextValueInput> createState() => _TextValueInputState();
}

class _TextValueInputState extends State<_TextValueInput> {
  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
    _focusNode.addListener(_handleFocus);
  }

  @override
  void didUpdateWidget(covariant _TextValueInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_focusNode.hasFocus && widget.value != _controller.text) {
      _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocus);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  bool _edited = false;

  void _handleFocus() {
    if (!_focusNode.hasFocus) {
      _commit();
      if (widget.value != _controller.text) _controller.text = widget.value;
    }
  }

  void _handleChanged(String text) {
    _edited = true;
    widget.onChanged(text);
  }

  void _commit() {
    if (!_edited) return;
    _edited = false;
    widget.onCommitted?.call();
  }

  @override
  Widget build(BuildContext context) {
    return MyInput(
      controller: _controller,
      focusNode: _focusNode,
      placeholder: widget.placeholder,
      keyboardType: widget.keyboardType,
      inputFormatters: widget.inputFormatters,
      onChanged: _handleChanged,
      onSubmitted: (_) => _commit(),
    );
  }
}

class _ColorPlane extends StatefulWidget {
  const _ColorPlane({
    required this.labels,
    required this.color,
    required this.hsv,
    required this.mode,
    this.onChanging,
    this.onChanged,
  });

  final Color color;
  final HSVColor hsv;
  final MyColorPickerMode mode;
  final ValueChanged<HSVColor>? onChanging;
  final ValueChanged<HSVColor>? onChanged;
  final MyColorPickerSemanticLabels labels;

  @override
  State<_ColorPlane> createState() => _ColorPlaneState();
}

class _ColorPlaneState extends State<_ColorPlane> {
  HSVColor? _latestDragColor;

  // The hue comes from the picker's state, not from the color: a grey or
  // black has no hue of its own.
  HSVColor _colorAt(Offset local, Size size) {
    final dx = (local.dx / size.width).clamp(0.0, 1.0);
    final dy = (local.dy / size.height).clamp(0.0, 1.0);
    final hsv = widget.hsv;
    return switch (widget.mode) {
      MyColorPickerMode.hsl => _hslToHsv(
        HSLColor.fromAHSL(hsv.alpha, hsv.hue, dy, dx),
      ),
      _ => HSVColor.fromAHSV(hsv.alpha, hsv.hue, dy, dx),
    };
  }

  void _updateDrag(Offset local, Size size) {
    final next = _colorAt(local, size);
    _latestDragColor = next;
    widget.onChanging?.call(next);
  }

  void _commitDrag() {
    final next = _latestDragColor;
    _latestDragColor = null;
    if (next != null) widget.onChanged?.call(next);
  }

  /// The horizontal (brightness or lightness) and vertical (saturation)
  /// position of the color on the plane, each from 0 to 1.
  (double, double) get _position {
    final hsv = widget.hsv;
    if (widget.mode == MyColorPickerMode.hsl) {
      final hsl = _hsvToHsl(hsv);
      return (hsl.lightness, hsl.saturation);
    }
    return (hsv.value, hsv.saturation);
  }

  HSVColor _colorAtPosition(double x, double y) {
    final hsv = widget.hsv;
    final dx = x.clamp(0.0, 1.0);
    final dy = y.clamp(0.0, 1.0);
    return switch (widget.mode) {
      MyColorPickerMode.hsl => _hslToHsv(
        HSLColor.fromAHSL(hsv.alpha, hsv.hue, dy, dx),
      ),
      _ => HSVColor.fromAHSV(hsv.alpha, hsv.hue, dy, dx),
    };
  }

  String _describe(double x, double y) {
    final labels = widget.labels;
    final xName = widget.mode == MyColorPickerMode.hsl
        ? labels.lightness
        : labels.brightness;
    return '${labels.saturation} ${_percent(y)}, $xName ${_percent(x)}';
  }

  @override
  Widget build(BuildContext context) {
    final (x, y) = _position;
    void moveTo(double nx, double ny) =>
        widget.onChanged?.call(_colorAtPosition(nx, ny));
    return _Adjustable(
      label: widget.labels.colorPlane,
      value: _describe(x, y),
      increasedValue: _describe((x + 0.1).clamp(0, 1), y),
      decreasedValue: _describe((x - 0.1).clamp(0, 1), y),
      onIncrease: () => moveTo(x + 0.1, y),
      onDecrease: () => moveTo(x - 0.1, y),
      // Left and right move along the brightness (or lightness), up and down
      // along the saturation, as on the plane, whatever the text direction.
      keys: {
        LogicalKeyboardKey.arrowRight: (step) => moveTo(x + step, y),
        LogicalKeyboardKey.arrowLeft: (step) => moveTo(x - step, y),
        LogicalKeyboardKey.arrowDown: (step) => moveTo(x, y + step),
        LogicalKeyboardKey.arrowUp: (step) => moveTo(x, y - step),
      },
      radius: MyBorderRadius.medium,
      child: _buildPlane(context),
    );
  }

  Widget _buildPlane(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        return GestureDetector(
          key: const Key('my-color-picker-plane'),
          onTapDown: (details) =>
              widget.onChanged?.call(_colorAt(details.localPosition, size)),
          onPanStart: (details) => _updateDrag(details.localPosition, size),
          onPanUpdate: (details) => _updateDrag(details.localPosition, size),
          onPanEnd: (_) => _commitDrag(),
          onPanCancel: () => _latestDragColor = null,
          child: ClipRRect(
            borderRadius: MyBorderRadius.medium,
            child: CustomPaint(
              painter: _ColorPlanePainter(
                hue: widget.hsv.hue,
                mode: widget.mode,
              ),
              child: Stack(
                children: [
                  Align(
                    alignment: _planeAlignment(widget.hsv, widget.mode),
                    child: _ColorHandle(color: widget.color),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HueSlider extends StatefulWidget {
  const _HueSlider({
    required this.label,
    required this.color,
    required this.hsv,
    required this.axis,
    this.onChanging,
    this.onChanged,
  });

  final Color color;
  final HSVColor hsv;
  final Axis axis;
  final ValueChanged<HSVColor>? onChanging;
  final ValueChanged<HSVColor>? onChanged;
  final String label;

  @override
  State<_HueSlider> createState() => _HueSliderState();
}

class _HueSliderState extends State<_HueSlider> {
  HSVColor? _latestDragColor;

  HSVColor _colorAt(Offset local, Size size) {
    final ratio = _sliderRatio(local, size, widget.axis, context);
    return widget.hsv.withHue(ratio * 360);
  }

  void _updateDrag(Offset local, Size size) {
    final next = _colorAt(local, size);
    _latestDragColor = next;
    widget.onChanging?.call(next);
  }

  void _commitDrag() {
    final next = _latestDragColor;
    _latestDragColor = null;
    if (next != null) widget.onChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final hue = widget.hsv.hue / 360;
    String describe(double value) => '${value.round()}°';
    final degrees = widget.hsv.hue;
    void moveTo(double value) =>
        widget.onChanged?.call(widget.hsv.withHue(value.clamp(0.0, 360.0)));
    return _Adjustable(
      label: widget.label,
      value: describe(degrees),
      increasedValue: describe(math.min(360, degrees + 10)),
      decreasedValue: describe(math.max(0, degrees - 10)),
      onIncrease: () => moveTo(degrees + 10),
      onDecrease: () => moveTo(degrees - 10),
      keys: _sliderKeys(context, (delta) => moveTo(degrees + delta * 360)),
      radius: MyBorderRadius.small,
      child: _buildSlider(context, hue),
    );
  }

  Widget _buildSlider(BuildContext context, double hue) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        return GestureDetector(
          key: const Key('my-color-picker-hue-slider'),
          onTapDown: (details) =>
              widget.onChanged?.call(_colorAt(details.localPosition, size)),
          onPanStart: (details) => _updateDrag(details.localPosition, size),
          onPanUpdate: (details) => _updateDrag(details.localPosition, size),
          onPanEnd: (_) => _commitDrag(),
          onPanCancel: () => _latestDragColor = null,
          child: ClipRRect(
            borderRadius: MyBorderRadius.small,
            child: CustomPaint(
              painter: _HueSliderPainter(
                widget.axis,
                Directionality.of(context),
              ),
              child: Align(
                alignment: widget.axis == Axis.horizontal
                    ? AlignmentDirectional(hue * 2 - 1, 0)
                    : AlignmentDirectional(0, hue * 2 - 1),
                child: _SliderHandle(color: widget.color, axis: widget.axis),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AlphaSlider extends StatefulWidget {
  const _AlphaSlider({
    required this.label,
    required this.color,
    required this.axis,
    this.onChanging,
    this.onChanged,
  });

  final Color color;
  final Axis axis;
  final ValueChanged<Color>? onChanging;
  final ValueChanged<Color>? onChanged;
  final String label;

  @override
  State<_AlphaSlider> createState() => _AlphaSliderState();
}

class _AlphaSliderState extends State<_AlphaSlider> {
  Color? _latestDragColor;

  Color _colorAt(Offset local, Size size) {
    final ratio = _sliderRatio(local, size, widget.axis, context);
    return widget.color.withValues(alpha: ratio);
  }

  void _updateDrag(Offset local, Size size) {
    final next = _colorAt(local, size);
    _latestDragColor = next;
    widget.onChanging?.call(next);
  }

  void _commitDrag() {
    final next = _latestDragColor;
    _latestDragColor = null;
    if (next != null) widget.onChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final alpha = widget.color.a;
    void moveTo(double value) => widget.onChanged?.call(
      widget.color.withValues(alpha: value.clamp(0.0, 1.0)),
    );
    return _Adjustable(
      label: widget.label,
      value: _percent(alpha),
      increasedValue: _percent(math.min(1, alpha + 0.1)),
      decreasedValue: _percent(math.max(0, alpha - 0.1)),
      onIncrease: () => moveTo(alpha + 0.1),
      onDecrease: () => moveTo(alpha - 0.1),
      keys: _sliderKeys(context, (delta) => moveTo(alpha + delta)),
      radius: MyBorderRadius.small,
      child: _buildSlider(context),
    );
  }

  Widget _buildSlider(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        return GestureDetector(
          key: const Key('my-color-picker-alpha-slider'),
          onTapDown: (details) =>
              widget.onChanged?.call(_colorAt(details.localPosition, size)),
          onPanStart: (details) => _updateDrag(details.localPosition, size),
          onPanUpdate: (details) => _updateDrag(details.localPosition, size),
          onPanEnd: (_) => _commitDrag(),
          onPanCancel: () => _latestDragColor = null,
          child: ClipRRect(
            borderRadius: MyBorderRadius.small,
            child: CustomPaint(
              painter: _AlphaSliderPainter(
                widget.color,
                widget.axis,
                Directionality.of(context),
              ),
              child: Align(
                alignment: widget.axis == Axis.horizontal
                    ? AlignmentDirectional(widget.color.a * 2 - 1, 0)
                    : AlignmentDirectional(0, widget.color.a * 2 - 1),
                child: _SliderHandle(color: widget.color, axis: widget.axis),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ColorHistoryGrid extends StatelessWidget {
  const _ColorHistoryGrid({
    required this.controller,
    required this.selectedColor,
    required this.onSelected,
    this.crossAxisCount = 8,
    this.slotCount,
    this.spacing = 6,
  });

  final MyColorHistoryController controller;
  final Color selectedColor;
  final ValueChanged<Color> onSelected;
  final int crossAxisCount;
  final int? slotCount;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final colors = controller.recentColors;
        final itemCount =
            slotCount ?? (colors.isEmpty ? crossAxisCount : colors.length);
        return GridView.builder(
          key: const Key('my-color-picker-history-grid'),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
          ),
          itemCount: itemCount,
          itemBuilder: (context, index) {
            if (index >= colors.length) {
              return DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: context.colorScheme.border),
                  borderRadius: MyBorderRadius.small,
                ),
              );
            }
            final color = colors[index];
            final selected = color == selectedColor;
            return MyFocusableControlBuilder(
              key: Key('my-color-picker-history-color-$index'),
              onPressed: () => onSelected(color),
              builder: (context, control) => Semantics(
                container: true,
                button: true,
                selected: selected,
                label: _formatColor(color, showAlpha: color.a < 1),
                child: MyDecorator(
                  focused: control.showFocusHighlight,
                  offset: 1,
                  radius: MyBorderRadius.small,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: MyBorderRadius.small,
                      border: Border.all(
                        color: color == selectedColor
                            ? context.colorScheme.primary
                            : context.colorScheme.border,
                        width: color == selectedColor ? 2 : 1,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(3),
                      child: _ColorSwatch(color: color),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({required this.color, this.size});

  final Color color;
  final double? size;

  @override
  Widget build(BuildContext context) {
    Widget child = ClipRRect(
      borderRadius: MyBorderRadius.small,
      child: CustomPaint(
        painter: const _CheckerPainter(),
        child: ColoredBox(color: color),
      ),
    );
    if (size != null) {
      child = SizedBox.square(dimension: size, child: child);
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: context.colorScheme.border),
        borderRadius: MyBorderRadius.small,
      ),
      child: child,
    );
  }
}

class _ColorHandle extends StatelessWidget {
  const _ColorHandle({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
      ),
    );
  }
}

class _SliderHandle extends StatelessWidget {
  const _SliderHandle({required this.color, required this.axis});

  final Color color;
  final Axis axis;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: axis == Axis.horizontal ? 14 : double.infinity,
      height: axis == Axis.horizontal ? double.infinity : 14,
      decoration: BoxDecoration(
        color: color,
        borderRadius: MyBorderRadius.small,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
      ),
    );
  }
}

class _ColorPlanePainter extends CustomPainter {
  const _ColorPlanePainter({required this.hue, required this.mode});

  final double hue;
  final MyColorPickerMode mode;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final hueColor = HSVColor.fromAHSV(1, hue, 1, 1).toColor();
    final isHsl = mode == MyColorPickerMode.hsl;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          colors: isHsl
              ? const [Colors.black, Color(0xFF808080), Colors.white]
              : const [Colors.black, Colors.white],
          stops: isHsl ? const [0, 0.5, 1] : null,
        ).createShader(rect),
    );
    canvas.saveLayer(rect, Paint());
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          colors: isHsl
              ? [Colors.black, hueColor, Colors.white]
              : [Colors.black, hueColor],
          stops: isHsl ? const [0, 0.5, 1] : null,
        ).createShader(rect),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Colors.white],
        ).createShader(rect),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ColorPlanePainter oldDelegate) =>
      oldDelegate.hue != hue || oldDelegate.mode != mode;
}

class _HueSliderPainter extends CustomPainter {
  const _HueSliderPainter(this.axis, this.textDirection);

  final Axis axis;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: axis == Axis.horizontal
              ? AlignmentDirectional.centerStart
              : Alignment.topCenter,
          end: axis == Axis.horizontal
              ? AlignmentDirectional.centerEnd
              : Alignment.bottomCenter,
          colors: const [
            Color(0xFFFF0000),
            Color(0xFFFFFF00),
            Color(0xFF00FF00),
            Color(0xFF00FFFF),
            Color(0xFF0000FF),
            Color(0xFFFF00FF),
            Color(0xFFFF0000),
          ],
        ).createShader(rect, textDirection: textDirection),
    );
  }

  @override
  bool shouldRepaint(covariant _HueSliderPainter oldDelegate) =>
      oldDelegate.axis != axis || oldDelegate.textDirection != textDirection;
}

class _AlphaSliderPainter extends CustomPainter {
  const _AlphaSliderPainter(this.color, this.axis, this.textDirection);

  final Color color;
  final Axis axis;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    const _CheckerPainter().paint(canvas, size);
    final rect = Offset.zero & size;
    final opaque = color.withValues(alpha: 1);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: axis == Axis.horizontal
              ? AlignmentDirectional.centerStart
              : Alignment.topCenter,
          end: axis == Axis.horizontal
              ? AlignmentDirectional.centerEnd
              : Alignment.bottomCenter,
          colors: [opaque.withValues(alpha: 0), opaque],
        ).createShader(rect, textDirection: textDirection),
    );
  }

  @override
  bool shouldRepaint(covariant _AlphaSliderPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.axis != axis ||
      oldDelegate.textDirection != textDirection;
}

class _CheckerPainter extends CustomPainter {
  const _CheckerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const cell = 8.0;
    final paint = Paint()..color = const Color(0xFFE5E7EB);
    canvas.drawRect(Offset.zero & size, paint);
    paint.color = const Color(0xFFBFC5CE);
    for (var y = 0.0; y < size.height; y += cell) {
      for (var x = 0.0; x < size.width; x += cell) {
        final odd = ((x / cell).floor() + (y / cell).floor()).isOdd;
        if (odd) canvas.drawRect(Rect.fromLTWH(x, y, cell, cell), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CheckerPainter oldDelegate) => false;
}

class _EyeDropperPreviewPainter extends CustomPainter {
  const _EyeDropperPreviewPainter({
    required this.colors,
    required this.borderColor,
    required this.selectedColor,
  });

  final List<Color> colors;
  final Color borderColor;
  final Color selectedColor;

  @override
  void paint(Canvas canvas, Size size) {
    final count = colors.isEmpty ? 1 : colors.length;
    final side = count.sqrtFloor();
    final cell = size.width / side;
    final paint = Paint();
    for (var index = 0; index < colors.length; index++) {
      final x = index % side;
      final y = index ~/ side;
      paint.color = colors[index];
      paint.style = PaintingStyle.fill;
      canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, cell, cell), paint);
    }
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = borderColor;
    for (var i = 0; i <= side; i++) {
      final p = i * cell;
      canvas.drawLine(Offset(p, 0), Offset(p, size.height), paint);
      canvas.drawLine(Offset(0, p), Offset(size.width, p), paint);
    }
    paint
      ..strokeWidth = 2
      ..color = selectedColor;
    final center = side ~/ 2;
    canvas.drawRect(
      Rect.fromLTWH(center * cell, center * cell, cell, cell),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _EyeDropperPreviewPainter oldDelegate) =>
      !listEquals(colors, oldDelegate.colors) ||
      borderColor != oldDelegate.borderColor ||
      selectedColor != oldDelegate.selectedColor;
}

class _ScreenshotResult {
  const _ScreenshotResult({
    required this.bytes,
    required this.width,
    required this.height,
  });

  final Uint8List bytes;
  final int width;
  final int height;

  Color colorAt(Offset position) {
    final x = position.dx.floor().clamp(0, width - 1);
    final y = position.dy.floor().clamp(0, height - 1);
    final index = (y * width + x) * 4;
    return Color.fromARGB(
      bytes[index + 3],
      bytes[index],
      bytes[index + 1],
      bytes[index + 2],
    );
  }

  List<Color> sample(Offset center, Size size) {
    final side = size.shortestSide.floor().clamp(3, 15);
    final radius = side ~/ 2;
    final colors = <Color>[];
    for (var y = -radius; y <= radius; y++) {
      for (var x = -radius; x <= radius; x++) {
        colors.add(colorAt(center.translate(x.toDouble(), y.toDouble())));
      }
    }
    return colors;
  }
}

class _EyeDropperPreview {
  const _EyeDropperPreview({required this.color, required this.colors});

  final Color color;
  final List<Color> colors;
}

String _modeLabel(MyColorPickerMode mode) {
  return switch (mode) {
    MyColorPickerMode.rgb => 'RGB',
    MyColorPickerMode.hsl => 'HSL',
    MyColorPickerMode.hsv => 'HSV',
    MyColorPickerMode.hex => 'HEX',
  };
}

String _formatColor(Color color, {required bool showAlpha}) {
  final hex = color.toHex(leadingHashSign: true).toUpperCase();
  return showAlpha ? hex : '#${hex.substring(3)}';
}

int _channel(double value) => (value * 255).round().clamp(0, 255);

/// How far along a hue or alpha slider [local] is, from 0 at the reading
/// start (or the top) to 1 at the reading end (or the bottom).
double _sliderRatio(Offset local, Size size, Axis axis, BuildContext context) {
  if (axis == Axis.vertical) return (local.dy / size.height).clamp(0.0, 1.0);
  final ratio = (local.dx / size.width).clamp(0.0, 1.0);
  return Directionality.of(context) == TextDirection.rtl ? 1 - ratio : ratio;
}

Alignment _planeAlignment(HSVColor hsv, MyColorPickerMode mode) {
  if (mode == MyColorPickerMode.hsl) {
    final hsl = _hsvToHsl(hsv);
    return Alignment(hsl.lightness * 2 - 1, hsl.saturation * 2 - 1);
  }
  return Alignment(hsv.value * 2 - 1, hsv.saturation * 2 - 1);
}

/// [color] as HSV, keeping [previous]'s hue (and saturation) where [color]
/// doesn't determine them: a grey has no hue and black no saturation either.
/// A change of opacity alone keeps [previous] as it is.
HSVColor _hsvFor(
  Color color, {
  required HSVColor previous,
  required Color previousColor,
}) {
  if (color.withValues(alpha: 1) == previousColor.withValues(alpha: 1)) {
    return previous.withAlpha(color.a);
  }
  final next = HSVColor.fromColor(color);
  if (next.value == 0) {
    return next.withHue(previous.hue).withSaturation(previous.saturation);
  }
  if (next.saturation == 0) return next.withHue(previous.hue);
  return next;
}

/// Converts between HSV and HSL without going through a [Color], so the hue
/// survives for greys, black and white.
HSVColor _hslToHsv(HSLColor hsl) {
  final l = hsl.lightness;
  final v = l + hsl.saturation * math.min(l, 1 - l);
  final s = v == 0 ? 0.0 : 2 * (1 - l / v);
  return HSVColor.fromAHSV(
    hsl.alpha,
    hsl.hue,
    s.clamp(0.0, 1.0),
    v.clamp(0.0, 1.0),
  );
}

HSLColor _hsvToHsl(HSVColor hsv) {
  final v = hsv.value;
  final l = v * (1 - hsv.saturation / 2);
  final s = (l == 0 || l == 1) ? 0.0 : (v - l) / math.min(l, 1 - l);
  return HSLColor.fromAHSL(
    hsv.alpha,
    hsv.hue,
    s.clamp(0.0, 1.0),
    l.clamp(0.0, 1.0),
  );
}

Color _withPreviousAlpha(Color next, Color previous, bool showAlpha) {
  return showAlpha ? next : next.withValues(alpha: previous.a);
}

extension _SqrtFloor on int {
  int sqrtFloor() {
    var side = 1;
    while ((side + 1) * (side + 1) <= this) {
      side++;
    }
    return side;
  }
}

String _percent(double ratio) => '${(ratio * 100).round()}%';

/// The keys of a slider, calling [move] with the change of its value, from
/// 0 to 1 over the whole slider: the arrow keys move a hundredth, page up and
/// page down a tenth. Up and the arrow towards the reading end increase.
Map<LogicalKeyboardKey, void Function(double step)> _sliderKeys(
  BuildContext context,
  void Function(double delta) move,
) {
  final rtl = Directionality.maybeOf(context) == TextDirection.rtl;
  return {
    LogicalKeyboardKey.arrowUp: move,
    LogicalKeyboardKey.arrowDown: (step) => move(-step),
    if (rtl) ...{
      LogicalKeyboardKey.arrowLeft: move,
      LogicalKeyboardKey.arrowRight: (step) => move(-step),
    } else ...{
      LogicalKeyboardKey.arrowRight: move,
      LogicalKeyboardKey.arrowLeft: (step) => move(-step),
    },
  };
}

/// An adjustable control (a slider or the color plane) for screen readers
/// and the keyboard.
///
/// Screen readers read [label] and [value] and change it with [onIncrease]
/// and [onDecrease]. It can be focused with the keyboard, showing a focus
/// ring; each key of [keys] calls its callback with a step of 0.01, or 0.1
/// together with page up or page down standing in for up and down.
class _Adjustable extends StatelessWidget {
  const _Adjustable({
    required this.label,
    required this.value,
    required this.increasedValue,
    required this.decreasedValue,
    required this.onIncrease,
    required this.onDecrease,
    required this.keys,
    required this.radius,
    required this.child,
  });

  final String label;
  final String value;
  final String increasedValue;
  final String decreasedValue;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final Map<LogicalKeyboardKey, void Function(double step)> keys;
  final BorderRadius radius;
  final Widget child;

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.pageUp) {
      keys[LogicalKeyboardKey.arrowUp]?.call(0.1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.pageDown) {
      keys[LogicalKeyboardKey.arrowDown]?.call(0.1);
      return KeyEventResult.handled;
    }
    final callback = keys[key];
    if (callback == null) return KeyEventResult.ignored;
    callback(0.01);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    return MyFocusable(
      onKeyEvent: _handleKey,
      includeSemantics: false,
      builder: (context, focused, child) => Semantics(
        container: true,
        slider: true,
        focusable: true,
        focused: focused,
        label: label,
        value: value,
        increasedValue: increasedValue,
        decreasedValue: decreasedValue,
        onIncrease: onIncrease,
        onDecrease: onDecrease,
        excludeSemantics: true,
        child: MyDecorator(
          focused: focused,
          offset: 2,
          radius: radius,
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// An icon button with a [label] for screen readers, replacing the button's
/// own semantics, and a tap area of at least [kMinInteractiveDimension]
/// square.
class _LabelledIconButton extends StatelessWidget {
  const _LabelledIconButton({
    required this.label,
    required this.child,
    this.onTap,
    this.enabled = true,
    this.toggled,
  });

  final String label;
  final VoidCallback? onTap;
  final bool enabled;
  final bool? toggled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final VoidCallback? action = enabled ? onTap : null;
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      toggled: toggled,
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
}
