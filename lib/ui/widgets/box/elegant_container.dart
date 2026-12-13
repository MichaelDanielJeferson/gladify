import 'package:flutter/material.dart';

class ElegantContainer extends StatelessWidget {
  final List<Widget> children;
  final CrossAxisAlignment crossAxisAlignment;
  final MainAxisAlignment mainAxisAlignment;
  final MainAxisSize mainAxisSize;
  final EdgeInsets padding; 
  final BorderRadius borderRadius;
  final EdgeInsets? margin;
  final Color? color;

  const ElegantContainer({
    Key? key,
    required this.children,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.mainAxisSize = MainAxisSize.min,
    this.padding = const EdgeInsets.all(15),
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.margin,
    this.color
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? Color(0xFF181818),
        borderRadius: borderRadius
      ),
      child: Column(
        crossAxisAlignment: crossAxisAlignment,
        mainAxisAlignment: mainAxisAlignment,
        mainAxisSize: mainAxisSize,
        children: children,
      ),
    );
  }
}
