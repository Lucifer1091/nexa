import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../../common/my_decoration.dart';
import '../../common/my_provider.dart';
import '../../form/focusable.dart';
import '../button/my_button.dart';
import 'my_auto_complete.dart';
import 'my_input.dart';

/// Builds the widget shown inside a chip for [chip].
typedef MyChipWidgetBuilder<T> = Widget Function(BuildContext context, T chip);

/// Wraps the content of a chip, for example to draw its background.
///
/// [child] is the built chip content and [onDeleted] removes the chip from the
/// input.
typedef MyChipInputWrapperBuilder<T> = Widget Function(
  BuildContext context,
  T chip,
  Widget child,
  VoidCallback onDeleted,
);

/// Converts the text [chipText] typed by the user into a chip.
///
/// Returning null rejects the text and no chip is created.
typedef MyChipSubmissionCallback<T> = T? Function(String chipText);

/// An inline span that renders a chip of type [T] inside a text field.
class MyChipSpan<T> extends WidgetSpan {
  /// Creates a span for the chip [value] that is displayed as [child].
  const MyChipSpan({
    required this.value,
    required super.child,
    super.alignment = PlaceholderAlignment.middle,
    super.baseline,
    super.style,
  });

  /// The value that the chip represents.
  final T value;
}

/// Converts chips to and from text for the clipboard.
///
/// Used by [MyChipInput] when copying and pasting text that contains chips.
abstract class MyChipClipboardHandler<T> {
  /// Creates a [MyChipClipboardHandler].
  const MyChipClipboardHandler();

  /// Parses clipboard [content] into spans, which may contain [MyChipSpan]s.
  List<InlineSpan> deserializeClipboard(String content);

  /// Converts [content], which may contain [MyChipSpan]s, to clipboard text.
  String serializeClipboard(List<InlineSpan> content);
}

/// A [MyChipClipboardHandler] that copies chips as plain text and pastes
/// everything as plain text.
///
/// Chips are written with [chipSerializer], falling back to `toString`.
class MyDefaultChipClipboardHandler<T> extends MyChipClipboardHandler<T> {
  /// Creates a handler that separates consecutive chips with [chipSeparator].
  const MyDefaultChipClipboardHandler({
    this.chipSerializer,
    this.chipSeparator = '',
  });

  /// Converts a chip value to its clipboard text.
  ///
  /// If null, the value's `toString` is used.
  final String Function(T value)? chipSerializer;

  /// The text written between two consecutive chips. Defaults to an empty
  /// string.
  final String chipSeparator;

  @override
  List<InlineSpan> deserializeClipboard(String content) {
    return [TextSpan(text: content)];
  }

  @override
  String serializeClipboard(List<InlineSpan> content) {
    final buffer = StringBuffer();
    var previousWasChip = false;

    void writeSpan(InlineSpan span) {
      if (span is MyChipSpan<T>) {
        if (previousWasChip && chipSeparator.isNotEmpty) {
          buffer.write(chipSeparator);
        }
        buffer.write(chipSerializer?.call(span.value) ?? span.value.toString());
        previousWasChip = true;
        return;
      }
      if (span is TextSpan) {
        buffer.write(span.text ?? '');
        previousWasChip = false;
        for (final child in span.children ?? const <InlineSpan>[]) {
          writeSpan(child);
        }
      }
    }

    for (final span in content) {
      writeSpan(span);
    }
    return buffer.toString();
  }
}

/// A [MyChipClipboardHandler] that wraps each chip in a [prefix] and [suffix]
/// so chips survive a copy and paste round trip.
///
/// On paste, text enclosed by [prefix] and [suffix] is turned back into chips
/// with [chipDeserializer]. Without a [chipDeserializer] or a [prefix], pasted
/// text is not converted.
class MyDecoratedChipClipboardHandler<T> extends MyChipClipboardHandler<T> {
  /// Creates a handler that decorates chips with [prefix] and [suffix] and
  /// separates them with [delimiter].
  const MyDecoratedChipClipboardHandler({
    this.prefix,
    this.suffix,
    this.chipSerializer,
    this.chipDeserializer,
    this.escapeDecoration = true,
    this.escapeCharacter = r'\',
    this.delimiter,
    this.escapeNonChip = false,
  });

  /// The text written before each chip's text.
  final String? prefix;

  /// The text written after each chip's text.
  final String? suffix;

  /// Converts a chip value to the text placed between [prefix] and [suffix].
  ///
  /// If null, the value's `toString` is used.
  final String Function(T value)? chipSerializer;

  /// Converts the text found between [prefix] and [suffix] back to a chip
  /// value.
  ///
  /// Pasted text is only converted to chips when this is set.
  final T Function(String inner)? chipDeserializer;

  /// Whether occurrences of [prefix], [suffix] and [delimiter] inside a chip's
  /// text are escaped with [escapeCharacter]. Defaults to true.
  final bool escapeDecoration;

  /// The character used to escape decoration text. Defaults to a backslash.
  final String escapeCharacter;

  /// The text written between two consecutive chips, or null for none.
  final String? delimiter;

  /// Whether the non-chip text is escaped as well when copying.
  ///
  /// Defaults to false.
  final bool escapeNonChip;

  bool get _usesEscaping =>
      escapeDecoration &&
      escapeCharacter.isNotEmpty &&
      ((prefix?.isNotEmpty ?? false) ||
          (suffix?.isNotEmpty ?? false) ||
          (delimiter?.isNotEmpty ?? false));

  String _escape(String value) {
    if (!_usesEscaping) return value;
    final tokens = <String>[
      escapeCharacter,
      if (prefix?.isNotEmpty ?? false) prefix!,
      if (suffix?.isNotEmpty ?? false) suffix!,
      if (delimiter?.isNotEmpty ?? false) delimiter!,
    ]..sort((a, b) => b.length.compareTo(a.length));
    final buffer = StringBuffer();
    var index = 0;
    while (index < value.length) {
      String? matched;
      for (final token in tokens) {
        if (value.startsWith(token, index)) {
          matched = token;
          break;
        }
      }
      if (matched == null) {
        buffer.write(value[index]);
        index++;
      } else {
        buffer
          ..write(escapeCharacter)
          ..write(matched);
        index += matched.length;
      }
    }
    return buffer.toString();
  }

  (String, int) _readEscaped(String content, int index) {
    final escapedStart = index + escapeCharacter.length;
    if (escapedStart >= content.length) return ('', escapedStart);
    final tokens = <String>[
      if (prefix?.isNotEmpty ?? false) prefix!,
      if (suffix?.isNotEmpty ?? false) suffix!,
      if (delimiter?.isNotEmpty ?? false) delimiter!,
      escapeCharacter,
    ]..sort((a, b) => b.length.compareTo(a.length));
    for (final token in tokens) {
      if (content.startsWith(token, escapedStart)) {
        return (token, escapedStart + token.length);
      }
    }
    return (content[escapedStart], escapedStart + 1);
  }

  @override
  String serializeClipboard(List<InlineSpan> content) {
    final buffer = StringBuffer();
    final opening = prefix ?? '';
    final closing = suffix ?? '';
    final separator = delimiter ?? '';
    var previousWasChip = false;

    void writeSpan(InlineSpan span) {
      if (span is MyChipSpan<T>) {
        if (previousWasChip && separator.isNotEmpty) buffer.write(separator);
        final inner = chipSerializer?.call(span.value) ?? span.value.toString();
        buffer
          ..write(opening)
          ..write(_escape(inner))
          ..write(closing);
        previousWasChip = true;
        return;
      }
      if (span is TextSpan) {
        final text = span.text ?? '';
        buffer.write(escapeNonChip ? _escape(text) : text);
        previousWasChip = false;
        for (final child in span.children ?? const <InlineSpan>[]) {
          writeSpan(child);
        }
      }
    }

    for (final span in content) {
      writeSpan(span);
    }
    return buffer.toString();
  }

  @override
  List<InlineSpan> deserializeClipboard(String content) {
    final parser = chipDeserializer;
    final opening = prefix ?? '';
    final closing = suffix ?? '';
    final separator = delimiter ?? '';
    if (parser == null || opening.isEmpty) return [TextSpan(text: content)];

    final spans = <InlineSpan>[];
    final text = StringBuffer();

    void flushText() {
      if (text.isEmpty) return;
      spans.add(TextSpan(text: text.toString()));
      text.clear();
    }

    var index = 0;
    while (index < content.length) {
      if (_usesEscaping &&
          escapeNonChip &&
          content.startsWith(escapeCharacter, index)) {
        final (literal, next) = _readEscaped(content, index);
        text.write(literal);
        index = next;
        continue;
      }
      if (!content.startsWith(opening, index)) {
        text.write(content[index]);
        index++;
        continue;
      }

      final inner = StringBuffer();
      final innerStart = index + opening.length;
      var cursor = innerStart;
      var closed = closing.isEmpty;
      while (cursor < content.length) {
        if (_usesEscaping && content.startsWith(escapeCharacter, cursor)) {
          final (literal, next) = _readEscaped(content, cursor);
          inner.write(literal);
          cursor = next;
          continue;
        }
        if (closing.isNotEmpty && content.startsWith(closing, cursor)) {
          cursor += closing.length;
          closed = true;
          break;
        }
        if (closing.isEmpty &&
            ((separator.isNotEmpty && content.startsWith(separator, cursor)) ||
                content.startsWith(opening, cursor))) {
          break;
        }
        inner.write(content[cursor]);
        cursor++;
      }

      if (!closed || inner.isEmpty) {
        text.write(opening);
        index = innerStart;
        continue;
      }
      flushText();
      spans.add(
        MyChipSpan<T>(value: parser(inner.toString()), child: const SizedBox()),
      );
      index = cursor;
      if (separator.isNotEmpty && content.startsWith(separator, index)) {
        index += separator.length;
      }
    }
    flushText();
    return spans;
  }
}

class _MyChipRenderData<T> {
  const _MyChipRenderData({required this.spacing, required this.builder});

  final double spacing;
  final Widget Function(BuildContext context, int id, T chip) builder;
}

/// A [TextEditingController] that holds chips of type [T] and plain text in a
/// single editable value.
///
/// Each chip is stored in the text as one private-use Unicode character, so
/// chips can be moved, selected and deleted like characters. At most 6400 chips
/// can exist at the same time; adding more throws a [StateError].
class MyChipEditingController<T> extends TextEditingController {
  /// Creates a controller with [initialChips] followed by the plain [text].
  MyChipEditingController({String? text, List<T> initialChips = const []}) {
    _replaceAllChips(initialChips, plainText: text ?? '');
  }

  static const int _chipStart = 0xE000;
  static const int _chipEnd = 0xF8FF;
  static const int _maxChips = _chipEnd - _chipStart + 1;

  final Map<int, T> _chipMap = {};
  var _nextChipId = 0;

  /// Returns whether [codeUnit] is one of the private-use code units that stand
  /// for chips.
  static bool isChipUnicode(int codeUnit) {
    return codeUnit >= _chipStart && codeUnit <= _chipEnd;
  }

  int _allocateChip(T chip) {
    if (_chipMap.length >= _maxChips) {
      throw StateError('Maximum number of chips reached.');
    }
    while (_chipMap.containsKey(_nextChipId)) {
      _nextChipId = (_nextChipId + 1) % _maxChips;
    }
    final id = _nextChipId;
    _chipMap[id] = chip;
    _nextChipId = (_nextChipId + 1) % _maxChips;
    return id;
  }

  String _characterFor(int id) => String.fromCharCode(_chipStart + id);

  int? _idForCodeUnit(int codeUnit) {
    if (!isChipUnicode(codeUnit)) return null;
    final id = codeUnit - _chipStart;
    return _chipMap.containsKey(id) ? id : null;
  }

  void _reconcileChipMap(String text) {
    final presentIds = <int>{};
    for (final codeUnit in text.codeUnits) {
      if (isChipUnicode(codeUnit)) presentIds.add(codeUnit - _chipStart);
    }
    _chipMap.removeWhere((id, _) => !presentIds.contains(id));
  }

  @override
  set value(TextEditingValue newValue) {
    _reconcileChipMap(newValue.text);
    super.value = newValue;
  }

  /// The chips currently in the text, in order.
  ///
  /// The returned list is unmodifiable.
  List<T> get chips {
    final result = <T>[];
    for (final codeUnit in value.text.codeUnits) {
      final id = _idForCodeUnit(codeUnit);
      if (id != null) result.add(_chipMap[id] as T);
    }
    return List.unmodifiable(result);
  }

  /// Replaces all chips with [newChips], keeping the plain text.
  ///
  /// The chips are placed before the plain text.
  set chips(List<T> newChips) {
    _replaceAllChips(newChips, plainText: plainText);
  }

  /// The text without the characters that stand for chips.
  String get plainText {
    final buffer = StringBuffer();
    for (final codeUnit in value.text.codeUnits) {
      if (!isChipUnicode(codeUnit)) buffer.writeCharCode(codeUnit);
    }
    return buffer.toString();
  }

  TextRange _activeTextRange() {
    final text = value.text;
    final selection = value.selection;
    if (selection.isValid && !selection.isCollapsed) {
      return TextRange(start: selection.start, end: selection.end);
    }
    final caret = selection.isValid
        ? selection.extentOffset.clamp(0, text.length)
        : text.length;
    var start = caret;
    var end = caret;
    while (start > 0 && !isChipUnicode(text.codeUnitAt(start - 1))) {
      start--;
    }
    while (end < text.length && !isChipUnicode(text.codeUnitAt(end))) {
      end++;
    }
    return TextRange(start: start, end: end);
  }

  String _plainTextInRange(TextRange range) {
    final buffer = StringBuffer();
    for (final codeUnit
        in value.text.substring(range.start, range.end).codeUnits) {
      if (!isChipUnicode(codeUnit)) buffer.writeCharCode(codeUnit);
    }
    return buffer.toString();
  }

  /// The plain text of the selection, or of the run of non-chip text around the
  /// caret when nothing is selected.
  String get textAtCursor => _plainTextInRange(_activeTextRange());

  /// Replaces the text at the cursor with a chip made by [chipConverter].
  ///
  /// The text is the selection, or the run of plain text around the caret.
  /// Returns true if a chip was inserted, and false if there was no text or
  /// [chipConverter] returned null.
  bool insertChipAtCursor(MyChipSubmissionCallback<T> chipConverter) {
    final range = _activeTextRange();
    final chipText = _plainTextInRange(range);
    if (chipText.isEmpty) return false;
    final chip = chipConverter(chipText);
    if (chip == null) return false;
    _replaceRangeWithChip(range, chip);
    return true;
  }

  /// Removes the text at the cursor, as described for [textAtCursor].
  void clearTextAtCursor() {
    final range = _activeTextRange();
    _replaceRange(range, '');
  }

  /// Adds [chip] at the end of the text.
  void appendChip(T chip) {
    _insertChipAt(value.text.length, chip);
  }

  /// Adds [chip] after the selection, or at the end if there is no valid
  /// selection.
  void appendChipAtCursor(T chip) {
    final selection = value.selection;
    final offset = selection.isValid
        ? selection.end.clamp(0, value.text.length)
        : value.text.length;
    _insertChipAt(offset, chip);
  }

  /// Adds [chip] at the start of the text.
  void insertChip(T chip) {
    _insertChipAt(0, chip);
  }

  /// Removes the first chip equal to [chip].
  ///
  /// Returns whether a chip was removed.
  bool removeChip(T chip) {
    var chipIndex = 0;
    for (var textIndex = 0; textIndex < value.text.length; textIndex++) {
      final id = _idForCodeUnit(value.text.codeUnitAt(textIndex));
      if (id == null) continue;
      if (_chipMap[id] == chip) return removeChipAt(chipIndex);
      chipIndex++;
    }
    return false;
  }

  /// Removes the chip at the zero-based position [chipIndex] among the chips.
  ///
  /// Returns whether a chip was removed.
  bool removeChipAt(int chipIndex) {
    var current = 0;
    for (var textIndex = 0; textIndex < value.text.length; textIndex++) {
      final id = _idForCodeUnit(value.text.codeUnitAt(textIndex));
      if (id == null) continue;
      if (current == chipIndex) {
        _removeChipId(id);
        return true;
      }
      current++;
    }
    return false;
  }

  /// Removes all chips and keeps the plain text.
  void removeAllChips() {
    _chipMap.clear();
    final text = plainText;
    super.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _removeChipId(int id) {
    final character = _characterFor(id);
    final index = value.text.indexOf(character);
    if (index < 0) return;
    _chipMap.remove(id);
    final oldSelection = value.selection;
    final newText = value.text.replaceRange(index, index + 1, '');
    final oldOffset = oldSelection.isValid ? oldSelection.extentOffset : index;
    final newOffset = oldOffset > index ? oldOffset - 1 : oldOffset;
    super.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(
        offset: newOffset.clamp(0, newText.length),
      ),
    );
  }

  void _insertChipAt(int offset, T chip) {
    final id = _allocateChip(chip);
    final text = value.text.replaceRange(offset, offset, _characterFor(id));
    super.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset + 1),
    );
  }

  void _replaceRangeWithChip(TextRange range, T chip) {
    final id = _allocateChip(chip);
    final text = value.text.replaceRange(
      range.start,
      range.end,
      _characterFor(id),
    );
    _reconcileChipMap(text);
    super.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: range.start + 1),
    );
  }

  void _replaceRange(TextRange range, String replacement) {
    final text = value.text.replaceRange(range.start, range.end, replacement);
    _reconcileChipMap(text);
    super.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(
        offset: range.start + replacement.length,
      ),
    );
  }

  void _replaceAllChips(List<T> newChips, {required String plainText}) {
    if (newChips.length > _maxChips) {
      throw StateError('Maximum number of chips reached.');
    }
    _chipMap.clear();
    _nextChipId = 0;
    final buffer = StringBuffer();
    for (final chip in newChips) {
      buffer.write(_characterFor(_allocateChip(chip)));
    }
    buffer.write(plainText);
    final text = buffer.toString();
    super.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  /// Returns the contents of [selection] as spans, with chips as [MyChipSpan]s.
  List<InlineSpan> getSelectionSpans(TextSelection selection) {
    if (!selection.isValid) return const [];
    final start = selection.start.clamp(0, value.text.length);
    final end = selection.end.clamp(0, value.text.length);
    final spans = <InlineSpan>[];
    final buffer = StringBuffer();

    void flushText() {
      if (buffer.isEmpty) return;
      spans.add(TextSpan(text: buffer.toString()));
      buffer.clear();
    }

    for (var index = start; index < end; index++) {
      final id = _idForCodeUnit(value.text.codeUnitAt(index));
      if (id == null) {
        buffer.write(value.text[index]);
      } else {
        flushText();
        spans.add(
          MyChipSpan<T>(value: _chipMap[id] as T, child: const SizedBox()),
        );
      }
    }
    flushText();
    return spans;
  }

  /// Replaces the selection with [spans].
  ///
  /// If there is no valid selection the spans are appended. Chips in [spans]
  /// are added to the controller.
  void replaceSelectionWithSpans(List<InlineSpan> spans) {
    final selection = value.selection;
    final start = selection.isValid ? selection.start : value.text.length;
    final end = selection.isValid ? selection.end : value.text.length;
    final buffer = StringBuffer(value.text.substring(0, start));
    for (final span in spans) {
      _writeSpan(buffer, span);
    }
    final caret = buffer.length;
    buffer.write(value.text.substring(end));
    final text = buffer.toString();
    _reconcileChipMap(text);
    super.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: caret),
    );
  }

  void _writeSpan(StringBuffer buffer, InlineSpan span) {
    if (span is MyChipSpan<T>) {
      buffer.write(_characterFor(_allocateChip(span.value)));
      return;
    }
    if (span is TextSpan) {
      buffer.write(span.text ?? '');
      for (final child in span.children ?? const <InlineSpan>[]) {
        _writeSpan(buffer, child);
      }
    }
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final renderData = context.maybeWatch<_MyChipRenderData<T>>();
    if (renderData == null) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }

    final children = <InlineSpan>[];
    final buffer = StringBuffer();
    var bufferIsComposing = false;
    final composingValid = withComposing && value.isComposingRangeValid;
    final composingStyle = style?.merge(
      const TextStyle(decoration: TextDecoration.underline),
    );

    void flushText() {
      if (buffer.isEmpty) return;
      children.add(
        TextSpan(
          text: buffer.toString(),
          style: bufferIsComposing ? composingStyle : style,
        ),
      );
      buffer.clear();
    }

    for (var index = 0; index < value.text.length; index++) {
      final codeUnit = value.text.codeUnitAt(index);
      final id = _idForCodeUnit(codeUnit);
      if (id != null) {
        flushText();
        final previousIsChip =
            index > 0 &&
            _idForCodeUnit(value.text.codeUnitAt(index - 1)) != null;
        final nextIsChip =
            index < value.text.length - 1 &&
            _idForCodeUnit(value.text.codeUnitAt(index + 1)) != null;
        children.add(
          MyChipSpan<T>(
            value: _chipMap[id] as T,
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: previousIsChip
                    ? renderData.spacing / 2
                    : index == 0
                    ? 0
                    : renderData.spacing,
                end: nextIsChip ? renderData.spacing / 2 : renderData.spacing,
              ),
              child: renderData.builder(context, id, _chipMap[id] as T),
            ),
          ),
        );
        continue;
      }

      final isComposing =
          composingValid &&
          index >= value.composing.start &&
          index < value.composing.end;
      if (buffer.isNotEmpty && isComposing != bufferIsComposing) flushText();
      bufferIsComposing = isComposing;
      buffer.writeCharCode(codeUnit);
    }
    flushText();
    return TextSpan(style: style, children: children);
  }
}

/// An [Intent] that submits the text at the cursor as a chip.
///
/// Bound to the enter key by [MyChipInput].
class MyChipSubmitIntent extends Intent {
  /// Creates a [MyChipSubmitIntent].
  const MyChipSubmitIntent();
}

/// A text input that turns typed text into chips of type [T].
///
/// When the user submits (enter key, [onSubmitted] or an accepted autocomplete
/// suggestion), the text at the cursor is passed to [onChipSubmitted]. A non-
/// null result is inserted as a chip, which is built by [chipBuilder]. Most of
/// the remaining parameters are passed on to the underlying [MyInput].
///
/// ```dart
/// MyChipInput<String>(
///   chipBuilder: (context, chip) => Text(chip),
///   onChipSubmitted: (text) => text.trim().isEmpty ? null : text.trim(),
///   onChipsChanged: (chips) => debugPrint('$chips'),
/// )
/// ```
class MyChipInput<T> extends StatefulWidget {
  /// Creates a [MyChipInput].
  ///
  /// The [initialValue] and [initialChips] parameters cannot be used together
  /// with a [controller].
  MyChipInput({
    required this.chipBuilder,
    required this.onChipSubmitted,
    super.key,
    this.controller,
    this.initialValue = '',
    this.initialChips = const [],
    this.chipWrapperBuilder,
    this.onChipsChanged,
    this.useChips = true,
    this.removable = true,
    this.spacing = 4,
    this.autoInsertSuggestion = true,
    this.clipboardHandler,
    this.groupId = EditableText,
    this.focusNode,
    this.decoration,
    this.placeholder,
    this.placeholderStyle,
    this.leading,
    this.trailing,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.style,
    this.textAlign = TextAlign.start,
    this.textAlignVertical,
    this.textDirection,
    this.readOnly = false,
    this.autofocus = false,
    this.autocorrect,
    this.enableSuggestions = true,
    this.maxLines = 1,
    this.minLines,
    this.expands = false,
    this.maxLength,
    this.maxLengthEnforcement,
    this.onChanged,
    this.onEditingComplete,
    this.onSubmitted,
    this.inputFormatters,
    this.enabled,
    this.ignorePointers,
    this.scrollPadding = const EdgeInsets.all(20),
    this.dragStartBehavior = DragStartBehavior.start,
    this.enableInteractiveSelection,
    this.onTap,
    this.onTapOutside,
    this.onTapUpOutside,
    this.scrollController,
    this.scrollPhysics,
    this.autofillHints = const [],
    this.clipBehavior = Clip.hardEdge,
    this.canRequestFocus = true,
    this.keyboardToolbarBuilder,
  }) : assert(
         controller == null || (initialValue.isEmpty && initialChips.isEmpty),
         'initialValue and initialChips cannot be used with a controller.',
       );

  /// The controller holding the chips and text.
  ///
  /// If null, the input creates and owns one.
  final MyChipEditingController<T>? controller;

  /// The initial plain text. Cannot be used with [controller].
  final String initialValue;

  /// The initial chips. Cannot be used with [controller].
  final List<T> initialChips;

  /// Builds the content of each chip.
  final MyChipWidgetBuilder<T> chipBuilder;

  /// Wraps the content of each chip.
  ///
  /// If null, the chip is shown in a rounded accent background with a remove
  /// button when [removable] is true. Ignored when [useChips] is false.
  final MyChipInputWrapperBuilder<T>? chipWrapperBuilder;

  /// Converts submitted text into a chip, or returns null to reject it.
  final MyChipSubmissionCallback<T> onChipSubmitted;

  /// Called with the current chips whenever they change.
  final ValueChanged<List<T>>? onChipsChanged;

  /// Whether chips are wrapped by [chipWrapperBuilder] or the default wrapper.
  ///
  /// When false the built chip content is shown as is. Defaults to true.
  final bool useChips;

  /// Whether the default chip wrapper shows a button that removes the chip.
  /// Defaults to true.
  final bool removable;

  /// The horizontal space around each chip, in logical pixels. Defaults to 4.
  final double spacing;

  /// Whether accepting an [MyAutoComplete] suggestion adds it as a chip.
  ///
  /// The suggestion is converted with [onChipSubmitted]. Defaults to true.
  final bool autoInsertSuggestion;

  /// Converts chips to and from text when copying and pasting.
  ///
  /// If null, a [MyDefaultChipClipboardHandler] is used.
  final MyChipClipboardHandler<T>? clipboardHandler;

  /// The group id of the underlying text field, see [MyInput.groupId].
  final Object groupId;

  /// The focus node of the underlying input, see [MyInput.focusNode].
  final FocusNode? focusNode;

  /// The decoration of the underlying input, see [MyInput.decoration].
  final MyDecoration? decoration;

  /// The hint shown when the input is empty, see [MyInput.placeholder].
  final String? placeholder;

  /// The style of the [placeholder], see [MyInput.placeholderStyle].
  final TextStyle? placeholderStyle;

  /// The widget shown before the input, see [MyInput.leading].
  final Widget? leading;

  /// The widget shown after the input, see [MyInput.trailing].
  final Widget? trailing;

  /// The type of keyboard to show, see [MyInput.keyboardType].
  final TextInputType? keyboardType;

  /// The action button of the keyboard.
  ///
  /// Defaults to [TextInputAction.done].
  final TextInputAction? textInputAction;

  /// How text is capitalized, see [MyInput.textCapitalization].
  final TextCapitalization textCapitalization;

  /// The text style of the input, see [MyInput.style].
  final TextStyle? style;

  /// How the text is aligned horizontally, see [MyInput.textAlign].
  final TextAlign textAlign;

  /// How the text is aligned vertically, see [MyInput.textAlignVertical].
  final TextAlignVertical? textAlignVertical;

  /// The direction of the text, see [MyInput.textDirection].
  final TextDirection? textDirection;

  /// Whether the text can be edited, see [MyInput.readOnly].
  final bool readOnly;

  /// Whether the input is focused on build, see [MyInput.autofocus].
  final bool autofocus;

  /// Whether to enable autocorrection, see [MyInput.autocorrect].
  final bool? autocorrect;

  /// Whether to show input suggestions, see [MyInput.enableSuggestions].
  final bool enableSuggestions;

  /// The maximum number of lines, see [MyInput.maxLines]. Defaults to 1.
  final int? maxLines;

  /// The minimum number of lines, see [MyInput.minLines].
  final int? minLines;

  /// Whether the input fills its parent's height, see [MyInput.expands].
  final bool expands;

  /// The maximum number of characters, see [MyInput.maxLength].
  final int? maxLength;

  /// How [maxLength] is enforced, see [MyInput.maxLengthEnforcement].
  final MaxLengthEnforcement? maxLengthEnforcement;

  /// Called with the plain text, without chips, whenever it changes.
  final ValueChanged<String>? onChanged;

  /// Called when editing is complete.
  ///
  /// If null, the composing region is cleared.
  final VoidCallback? onEditingComplete;

  /// Called with the plain text after the user submits and the text at the
  /// cursor has been offered to [onChipSubmitted].
  final ValueChanged<String>? onSubmitted;

  /// Formatters applied to the typed text, see [MyInput.inputFormatters].
  final List<TextInputFormatter>? inputFormatters;

  /// Whether the input is enabled, see [MyInput.enabled].
  final bool? enabled;

  /// Whether the input ignores pointer events, see [MyInput.ignorePointers].
  final bool? ignorePointers;

  /// The padding used when scrolling the input into view, see
  /// [MyInput.scrollPadding].
  final EdgeInsets scrollPadding;

  /// How drag gestures start, see [MyInput.dragStartBehavior].
  final DragStartBehavior dragStartBehavior;

  /// Whether the text can be selected, see
  /// [MyInput.enableInteractiveSelection].
  final bool? enableInteractiveSelection;

  /// Called when the input is tapped, see [MyInput.onTap].
  final GestureTapCallback? onTap;

  /// Called when a pointer goes down outside the input, see
  /// [MyInput.onTapOutside].
  final TapRegionCallback? onTapOutside;

  /// Called when a pointer is released outside the input, see
  /// [MyInput.onTapUpOutside].
  final TapRegionUpCallback? onTapUpOutside;

  /// The controller of the input's scroll position, see
  /// [MyInput.scrollController].
  final ScrollController? scrollController;

  /// The physics of the input's scrolling, see [MyInput.scrollPhysics].
  final ScrollPhysics? scrollPhysics;

  /// Hints for the autofill service, see [MyInput.autofillHints].
  final Iterable<String> autofillHints;

  /// How the input's content is clipped, see [MyInput.clipBehavior].
  final Clip clipBehavior;

  /// Whether the input can take focus, see [MyInput.canRequestFocus].
  final bool canRequestFocus;

  /// Builds the keyboard toolbar, see [MyInput.keyboardToolbarBuilder].
  final WidgetBuilder? keyboardToolbarBuilder;

  /// Returns whether [codeUnit] stands for a chip in the text of a
  /// [MyChipEditingController].
  static bool isChipUnicode(int codeUnit) {
    return MyChipEditingController.isChipUnicode(codeUnit);
  }

  /// Returns whether the first code unit of [character] stands for a chip.
  static bool isChipCharacter(String character) {
    return character.isNotEmpty && isChipUnicode(character.codeUnitAt(0));
  }

  @override
  State<MyChipInput<T>> createState() => _MyChipInputState<T>();
}

class _MyChipInputState<T> extends State<MyChipInput<T>> {
  late MyChipEditingController<T> _controller;
  var _ownsController = false;
  late List<T> _lastChips;
  late String _lastPlainText;

  MyChipClipboardHandler<T> get _clipboardHandler =>
      widget.clipboardHandler ?? MyDefaultChipClipboardHandler<T>();

  @override
  void initState() {
    super.initState();
    _attachController(widget.controller);
  }

  void _attachController(MyChipEditingController<T>? controller) {
    _ownsController = controller == null;
    _controller =
        controller ??
        MyChipEditingController<T>(
          text: widget.initialValue,
          initialChips: widget.initialChips,
        );
    _lastChips = _controller.chips;
    _lastPlainText = _controller.plainText;
    _controller.addListener(_handleControllerChanged);
  }

  void _detachController() {
    _controller.removeListener(_handleControllerChanged);
    if (_ownsController) _controller.dispose();
  }

  void _handleControllerChanged() {
    final chips = _controller.chips;
    final plainText = _controller.plainText;
    if (!listEquals(chips, _lastChips)) {
      _lastChips = chips;
      widget.onChipsChanged?.call(chips);
    }
    if (plainText != _lastPlainText) {
      _lastPlainText = plainText;
      widget.onChanged?.call(plainText);
    }
  }

  @override
  void didUpdateWidget(covariant MyChipInput<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _detachController();
      _attachController(widget.controller);
    }
  }

  @override
  void dispose() {
    _detachController();
    super.dispose();
  }

  void _submitCurrentToken() {
    _controller.insertChipAtCursor(widget.onChipSubmitted);
  }

  void _handleSubmitted(String _) {
    _submitCurrentToken();
    widget.onSubmitted?.call(_controller.plainText);
  }

  void _handleCopy(CopySelectionTextIntent intent) {
    final selection = _controller.selection;
    if (!selection.isValid || selection.isCollapsed) return;
    final serialized = _clipboardHandler.serializeClipboard(
      _controller.getSelectionSpans(selection),
    );
    if (serialized.isNotEmpty) {
      unawaited(Clipboard.setData(ClipboardData(text: serialized)));
    }
    if (intent.collapseSelection) {
      _controller.replaceSelectionWithSpans(const []);
    }
  }

  Future<void> _handlePaste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted || data?.text == null || data!.text!.isEmpty) return;
    _controller.replaceSelectionWithSpans(
      _clipboardHandler.deserializeClipboard(data.text!),
    );
  }

  Widget _defaultChipWrapper(
    BuildContext context,
    T chip,
    Widget child,
    VoidCallback onDeleted,
  ) {
    return Container(
      padding: const EdgeInsetsDirectional.only(
        start: 8,
        top: 2,
        bottom: 2,
        end: 2,
      ),
      decoration: BoxDecoration(
        color: context.colorScheme.accent,
        borderRadius: MyBorderRadius.small,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DefaultTextStyle.merge(
            style: context.textTheme.bodySmall,
            child: child,
          ),
          if (widget.removable) ...[
            const SizedBox(width: 4),
            MyButton(
              width: 20,
              height: 20,
              padding: EdgeInsets.zero,
              type: MyButtonType.text,
              shape: MyButtonShape.square,
              icon: LucideIcons.x,
              semanticLabel:
                  Localizations.of<MaterialLocalizations>(
                    context,
                    MaterialLocalizations,
                  )?.deleteButtonTooltip ??
                  'Delete',
              // A dense control inside the field; Backspace also removes
              // chips from the keyboard.
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              focus: const MyFocusableParams(canRequestFocus: false),
              onTap: onDeleted,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildChip(BuildContext context, int id, T chip) {
    final child = widget.chipBuilder(context, chip);
    if (!widget.useChips) return child;
    void delete() => _controller._removeChipId(id);
    return widget.chipWrapperBuilder?.call(context, chip, child, delete) ??
        _defaultChipWrapper(context, chip, child, delete);
  }

  @override
  Widget build(BuildContext context) {
    final renderData = _MyChipRenderData<T>(
      spacing: widget.spacing,
      builder: _buildChip,
    );
    Widget input = MyInput(
      groupId: widget.groupId,
      controller: _controller,
      focusNode: widget.focusNode,
      decoration: widget.decoration,
      placeholder: widget.placeholder,
      placeholderStyle: widget.placeholderStyle,
      leading: widget.leading,
      trailing: widget.trailing,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction ?? TextInputAction.done,
      textCapitalization: widget.textCapitalization,
      style: widget.style,
      textAlign: widget.textAlign,
      textAlignVertical: widget.textAlignVertical,
      textDirection: widget.textDirection,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      autocorrect: widget.autocorrect,
      enableSuggestions: widget.enableSuggestions,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      expands: widget.expands,
      maxLength: widget.maxLength,
      maxLengthEnforcement: widget.maxLengthEnforcement,
      onEditingComplete:
          widget.onEditingComplete ?? () => _controller.clearComposing(),
      onSubmitted: _handleSubmitted,
      inputFormatters: widget.inputFormatters,
      enabled: widget.enabled,
      ignorePointers: widget.ignorePointers,
      scrollPadding: widget.scrollPadding,
      dragStartBehavior: widget.dragStartBehavior,
      enableInteractiveSelection: widget.enableInteractiveSelection,
      onTap: widget.onTap,
      onTapOutside: widget.onTapOutside,
      onTapUpOutside: widget.onTapUpOutside,
      scrollController: widget.scrollController,
      scrollPhysics: widget.scrollPhysics,
      autofillHints: widget.autofillHints,
      clipBehavior: widget.clipBehavior,
      canRequestFocus: widget.canRequestFocus,
      keyboardToolbarBuilder: widget.keyboardToolbarBuilder,
    );

    input = Actions(
      actions: {
        CopySelectionTextIntent: CallbackAction<CopySelectionTextIntent>(
          onInvoke: (intent) {
            _handleCopy(intent);
            return null;
          },
        ),
        PasteTextIntent: CallbackAction<PasteTextIntent>(
          onInvoke: (intent) {
            unawaited(_handlePaste());
            return null;
          },
        ),
        MyChipSubmitIntent: CallbackAction<MyChipSubmitIntent>(
          onInvoke: (intent) {
            _submitCurrentToken();
            return null;
          },
        ),
        if (widget.autoInsertSuggestion)
          MyAutoCompleteIntent: CallbackAction<MyAutoCompleteIntent>(
            onInvoke: (intent) {
              _controller.insertChipAtCursor(
                (_) => widget.onChipSubmitted(intent.suggestion),
              );
              return null;
            },
          ),
      },
      child: Shortcuts(
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.enter): MyChipSubmitIntent(),
        },
        child: input,
      ),
    );

    return MyProvider<_MyChipRenderData<T>>(
      data: renderData,
      notifyUpdate: (oldWidget) => oldWidget.data != renderData,
      child: input,
    );
  }
}
