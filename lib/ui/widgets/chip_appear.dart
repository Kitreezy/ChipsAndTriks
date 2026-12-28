import 'dart:async';

import 'package:flutter/material.dart';

/// Обёртка появления чипа: плавное проявление со сдвигом и масштабом.
class ChipAppear extends StatefulWidget {
  const ChipAppear({super.key, required this.delay, required this.child});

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
  late final Animation<double> _scale;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    const Curve curve = Curves.easeOutCubic;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    final CurvedAnimation curved = CurvedAnimation(
      parent: _controller,
      curve: curve,
    );
    _opacity = curved;
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(curved);
    _scale = Tween<double>(begin: 0.85, end: 1).animate(curved);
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
        child: ScaleTransition(
          scale: _scale,
          child: widget.child,
        ),
      ),
    );
  }
}