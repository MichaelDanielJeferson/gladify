import 'package:flutter/material.dart';

class BtnElevated extends StatelessWidget {
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final BorderRadiusGeometry? borderRadius;
  final double elevation;
  final Color? backgroundColor;
  final Size? minimumSize;
  final MaterialTapTargetSize? tapTargetSize;
  final AlignmentGeometry? alignment;

  const BtnElevated({
    Key? key,
    required this.onPressed,
    this.onLongPress,
    required this.child,
    this.padding,
    this.borderRadius,
    this.elevation = 0,
    this.backgroundColor = const Color(0xFF181818),
    this.minimumSize,
    this.tapTargetSize,
    this.alignment
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        padding: padding,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius ?? BorderRadius.circular(12),
        ),
        alignment: alignment,
        backgroundColor: backgroundColor,
        shadowColor: Colors.transparent,
        splashFactory: NoSplash.splashFactory,
        overlayColor: Colors.transparent,
        elevation: elevation,
        minimumSize: minimumSize,
        tapTargetSize: tapTargetSize
      ),
      onPressed: onPressed,
      onLongPress: onLongPress,
      child: child,
    );
  }
}