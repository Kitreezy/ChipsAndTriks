import 'dart:async';

import 'package:flutter/material.dart';

/// Появление чипа.
class ChipAppear extends StatefulWidget {
  const ChipAppear({
    super.key,
    required this.delay,
    required this.child,
  });

  final Duration delay;
  final Widget child;

  @override
  State<ChipAppear> createState() => _ChipAppearState();
}

class _ChipAppearState extends State<ChipAppear>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    const Curve curve = Curves.easeOutCubic;
    _opacity = CurvedAnimation(parent: _controller, curve: curve);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.35),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: curve));

    if (widget.delay == Duration.zero) {
      unawaited(_controller.forward());
    } else {
      _timer = Timer(widget.delay, () => unawaited(_controller.forward()));
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _slide,
        child: widget.child,
      ),
    );
  }
}