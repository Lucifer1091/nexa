import 'package:material_ui/material_ui.dart';

/// A handle to a shown toast that can be used to close it.
@immutable
class MyToastHandle {
  /// Creates a [MyToastHandle] with the toast [id] and a [close] callback.
  const MyToastHandle({required this.id, required this.close});

  /// Creates a controller that is not attached to any toast.
  ///
  /// Closing it does nothing.
  factory MyToastHandle.empty() => MyToastHandle(id: '', close: () {});

  /// The identifier of the toast.
  ///
  /// Empty when no toast was shown.
  final String id;

  /// Closes the toast.
  final VoidCallback close;

  @override
  String toString() => 'MyToastHandle(id: $id, closeToast: $close)';
}
