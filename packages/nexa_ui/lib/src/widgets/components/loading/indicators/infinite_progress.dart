// Internal: not exported from package:nexa_ui.
// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:flutter/widgets.dart';

mixin InfiniteProgressMixin {
  late Animation<double> _animation;
  late CurvedAnimation _curve;
  late AnimationController controller;

  double get animationValue => _animation.value;

  void startEngine(TickerProvider vsync, Duration duration) {
    controller = AnimationController(vsync: vsync, duration: duration);
    _curve = CurvedAnimation(parent: controller, curve: Curves.linear);
    _animation = Tween<double>(begin: 0, end: 90).animate(_curve)
      ..addStatusListener((AnimationStatus status) {
        if (status == AnimationStatus.completed) {
          unawaited(controller.reverse());
        } else if (status == AnimationStatus.dismissed) {
          unawaited(controller.forward());
        }
      });
    unawaited(controller.forward());
  }

  Size measureSize();

  void closeEngine() {
    _curve.dispose();
    controller.dispose();
  }
}
