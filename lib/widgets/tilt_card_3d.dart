import 'dart:math' as math;

import 'package:flutter/material.dart';

class TiltCard3D extends StatefulWidget {
  const TiltCard3D({
    super.key,
    required this.child,
    this.tiltAmount = 0.03,
  });

  final Widget child;
  final double tiltAmount;

  @override
  State<TiltCard3D> createState() => _TiltCard3DState();
}

class _TiltCard3DState extends State<TiltCard3D> with SingleTickerProviderStateMixin {
  Offset _tilt = Offset.zero;
  late final AnimationController _controller;
  Animation<Offset>? _tiltAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )
      ..addListener(() {
        if (_tiltAnimation != null) {
          setState(() => _tilt = _tiltAnimation!.value);
        }
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _resetTilt() {
    _tiltAnimation = Tween<Offset>(begin: _tilt, end: Offset.zero)
        .chain(CurveTween(curve: Curves.easeOutCubic))
        .animate(_controller);
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanUpdate: (details) {
        setState(() {
          _tilt += details.delta;
          _tilt = Offset(
            _tilt.dx.clamp(-30, 30),
            _tilt.dy.clamp(-30, 30),
          );
        });
      },
      onPanEnd: (_) => _resetTilt(),
      onPanCancel: _resetTilt,
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.001)
          ..rotateX(_tilt.dy * widget.tiltAmount * math.pi / 180)
          ..rotateY(-_tilt.dx * widget.tiltAmount * math.pi / 180),
        child: Stack(
          children: [
            widget.child,
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment(-1 + (_tilt.dx / 30), -1 + (_tilt.dy / 30)),
                      end: Alignment(1 + (_tilt.dx / 30), 1 + (_tilt.dy / 30)),
                      colors: const [
                        Color(0x22FFFFFF),
                        Color(0x00FFFFFF),
                        Color(0x11000000),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
