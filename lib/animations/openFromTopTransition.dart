import 'package:flutter/material.dart';

class OpenFromTopTransition extends StatelessWidget {
  final Widget child;
  final Animation<double> animation;
  final Offset buttonPosition;

  const OpenFromTopTransition(
      {super.key,
      required this.child,
      required this.animation,
      required this.buttonPosition});

  @override
  Widget build(BuildContext context) {
    // Slide animation from the top-center
    var slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, -1.0), // Starts off-screen, directly above
      end: Offset.zero, // Ends in place
    ).animate(CurvedAnimation(
      parent: animation,
      curve: Curves.easeInOut,
    ));

    // Scale animation to start very small and grow into full size
    var scaleAnimation = Tween<double>(
      begin: 0.0, // Starts from a small point (almost invisible)
      end: 1.0, // Grows to full size
    ).animate(CurvedAnimation(
      parent: animation,
      curve: Curves.easeInOut,
    ));

    return SlideTransition(
      position: slideAnimation,
      child: ScaleTransition(
        scale: scaleAnimation,
        child: child,
      ),
    );
  }
}
