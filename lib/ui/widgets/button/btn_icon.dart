import 'package:flutter/material.dart';
import 'btn_inkwell.dart';
import '../text/app_text_style.dart';
import '../widget_lain/format_number.dart';

class BtnIcon extends StatelessWidget {
  final VoidCallback onPressed;
  final IconData icon;
  final Color? color;
  final double? size;
  final Color? backgroundColor;
  final BorderRadius borderRadius;
  final EdgeInsets padding;
  final int? number;
  final List<Shadow>? shadows;
  final TextStyle? style;

  const BtnIcon({
    Key? key,
    required this.onPressed,
    required this.icon,
    this.color,
    this.size,
    this.backgroundColor,
    this.borderRadius = const BorderRadius.all(Radius.circular(50)),
    this.padding = const EdgeInsets.all(8.0),
    this.number,
    this.shadows,
    this.style = AppTextStyle.text12bold
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BtnInkwell(
      onTap: onPressed,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: backgroundColor ?? Colors.transparent,
          borderRadius: borderRadius,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: color ?? Colors.white,
              size: size ?? 24.0,
              shadows: shadows
            ),
            if (number != null) ...[
              Text(
                formatNumber(number ?? 0),
                style: style
              )
            ]
          ],
        )
      )
    );
  }
}
