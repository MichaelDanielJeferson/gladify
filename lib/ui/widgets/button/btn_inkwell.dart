import 'package:flutter/material.dart';

class BtnInkwell extends StatelessWidget {
  final VoidCallback onTap;
  final Widget child;
  
  const BtnInkwell({
    super.key,
    required this.onTap,
    required this.child
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      highlightColor: Colors.transparent,
      splashFactory: NoSplash.splashFactory,
      onTap: onTap,
      child: child,
    );
  }
}