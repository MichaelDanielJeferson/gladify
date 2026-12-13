import 'package:flutter/material.dart';

class LineSpace extends StatelessWidget {
  final double height;
  final double width;
  final Color color;
  final double marginHorizontal;

  const LineSpace({
    Key? key,
    this.height = 10,
    this.width = 1,
    this.color = Colors.grey,
    this.marginHorizontal = 5,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      color: color,
      margin: EdgeInsets.symmetric(horizontal: marginHorizontal),
    );
  }
}