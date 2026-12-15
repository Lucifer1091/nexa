import 'package:material_ui/material_ui.dart';

/// Callback that emits a [BuildContext].
typedef MyContextCallback = ValueChanged<BuildContext>;

/// Callback that receives a [BuildContext] and a value.
///
/// Useful in widgets where both context and payload are required.
typedef MyContextValueChanged<T> = void Function(BuildContext context, T value);

/// Builder signature for showing a bottom sheet with a custom child.
///
/// Example:
/// ```dart
/// final MyBottomSheetBuilder builder = <T>(Widget child) {
///   return showModalBottomSheet<T>(
///     context: context,
///     builder: (_) => child,
///   );
/// };
/// ```
typedef MyBottomSheetBuilder = Future<T?> Function<T>(Widget child);
