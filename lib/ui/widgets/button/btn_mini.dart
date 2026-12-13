import 'package:flutter/material.dart';
import 'btn_elevated.dart';
import '../text/app_text_style.dart';
import '../widget_lain/format_number.dart';
import '../widget_lain/line_space.dart';

class BtnMini extends StatelessWidget {
  final IconData? icon;
  final String text;
  final VoidCallback onPressed;
  final Color? color;
  final EdgeInsets padding;
  final Color? colorIcon;
  final double? sizeIcon;
  final TextStyle? textStyle;
  final BorderRadiusGeometry? borderRadius;
  final Size? minimumSize;
  final MaterialTapTargetSize? tapTargetSize;
  final int? number;

  const BtnMini({
    Key? key,
    this.icon,
    this.number,
    this.colorIcon = const Color(0xFFFFFFFF),
    this.sizeIcon = 15,
    this.textStyle,
    required this.text,
    required this.onPressed,
    this.color = Colors.pinkAccent,
    this.minimumSize,
    this.tapTargetSize,
    this.padding = const EdgeInsets.symmetric(vertical: 10, horizontal: 25),
    this.borderRadius = const BorderRadius.all(Radius.circular(20))
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BtnElevated(
      onPressed: onPressed,
      borderRadius: borderRadius,
      backgroundColor: color,
      minimumSize: minimumSize,
      padding: padding,
      tapTargetSize: tapTargetSize,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              color: colorIcon,
              size: sizeIcon,
            ),
            SizedBox(width: 5)
          ],
          if (number != null) ...[
            Text(formatNumber(number ?? 0), style: textStyle),
            LineSpace()
          ],
          Text(
            text,
            style: textStyle ?? AppTextStyle.text15bold,
          ),
        ],
      )
    );
  }
}
