import 'package:flutter/material.dart';

class ZoomInZoomOutTransition extends StatelessWidget {
  final Widget child;
  final Animation<double> animation;

  const ZoomInZoomOutTransition(
      {super.key, required this.child, required this.animation});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        var scaleAnimation = Tween<double>(
          begin: 0.0,
          end: 1.0,
        ).animate(CurvedAnimation(
          parent: animation,
          curve: Curves.easeInOut,
        ));

        return ScaleTransition(
          scale: scaleAnimation,
          child: child,
        );
      },
      child: child,
    );
  }
}
