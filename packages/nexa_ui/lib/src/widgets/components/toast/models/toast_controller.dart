import 'package:material_ui/material_ui.dart';

/// A handle to a shown toast that can be used to close it.
@immutable
class ToastController {
  /// Creates a [ToastController] with the toast [id] and a [close] callback.
  const ToastController({required this.id, required this.close});

  /// Creates a controller that is not attached to any toast.
  ///
  /// Closing it does nothing.
  factory ToastController.empty() => ToastController(id: '', close: () {});

  /// The identifier of the toast.
  ///
  /// Empty when no toast was shown.
  final String id;

  /// Closes the toast.
  final VoidCallback close;

  @override
  String toString() => 'ToastController(id: $id, closeToast: $close)';
}
