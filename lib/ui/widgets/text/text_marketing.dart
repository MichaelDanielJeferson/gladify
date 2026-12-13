import 'package:flutter/material.dart';
import 'app_text_style.dart';
import '../widget_lain/shadow.dart';

class TextMarketing extends StatelessWidget {
  final String text;
  final EdgeInsets padding;
  final TextStyle? style;

  const TextMarketing({
    super.key,
    required this.text,
    this.style = AppTextStyle.text14bold,
    this.padding = const EdgeInsets.only(left: 15, right: 15, bottom: 20),
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicWidth(
      child: Container(
        width: 320,
        padding: padding,
        child: Text(
          text,
          style: style?.copyWith(
            shadows: Shadows.textShadow,
          ),
        ),
      ),
    );
  }
}