import 'package:material_ui/material_ui.dart';

/// Elevation shadows of the design system, as lists for
/// [BoxDecoration.boxShadow].
///
/// The scale goes from the subtle [sm] to the large [xl2].
class MyBoxShadows {
  const MyBoxShadows._();

  /// A very subtle shadow for small elements.
  static const sm = [
    BoxShadow(color: Color(0x0d000000), offset: Offset(0, 1), blurRadius: 2),
  ];

  /// The default shadow for cards and similar surfaces.
  static const regular = [
    BoxShadow(color: Color(0x1a000000), offset: Offset(0, 1), blurRadius: 3),
    BoxShadow(
      color: Color(0x1a000000),
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: -1,
    ),
  ];

  /// A medium shadow, for example for dropdowns.
  static const md = [
    BoxShadow(
      color: Color(0x1a000000),
      offset: Offset(0, 4),
      blurRadius: 6,
      spreadRadius: -1,
    ),
    BoxShadow(
      color: Color(0x1a000000),
      offset: Offset(0, 2),
      blurRadius: 4,
      spreadRadius: -2,
    ),
  ];

  /// A large shadow, for example for popovers.
  static const lg = [
    BoxShadow(
      color: Color(0x1a000000),
      offset: Offset(0, 10),
      blurRadius: 15,
      spreadRadius: -3,
    ),
    BoxShadow(
      color: Color(0x1a000000),
      offset: Offset(0, 4),
      blurRadius: 6,
      spreadRadius: -4,
    ),
  ];

  /// A soft layered large shadow with a slight spread on all sides.
  static const lg2 = [
    BoxShadow(
      color: Color(0x0d000000),
      blurRadius: 8,
      spreadRadius: 2,
      offset: Offset(0, 2),
    ),
    BoxShadow(
      color: Color(0x0f000000),
      blurRadius: 10,
      spreadRadius: 1,
      offset: Offset(0, 8),
    ),
    BoxShadow(
      color: Color(0x1a000000),
      blurRadius: 5,
      spreadRadius: -3,
      offset: Offset(0, 5),
    ),
  ];

  /// An extra large shadow, for example for dialogs.
  static const xl = [
    BoxShadow(
      color: Color(0x1a000000),
      offset: Offset(0, 20),
      blurRadius: 25,
      spreadRadius: -5,
    ),
    BoxShadow(
      color: Color(0x1a000000),
      offset: Offset(0, 8),
      blurRadius: 10,
      spreadRadius: -6,
    ),
  ];

  /// The largest and darkest shadow, for the highest elevated surfaces.
  static const xl2 = [
    BoxShadow(
      color: Color(0x40000000),
      offset: Offset(0, 25),
      blurRadius: 50,
      spreadRadius: -12,
    ),
  ];

  /// An inner shadow that makes a surface look inset.
  static const inner = [
    BoxShadow(
      color: Color(0x0d000000),
      offset: Offset(0, 2),
      blurRadius: 4,
      blurStyle: BlurStyle.inner,
    ),
  ];
}
