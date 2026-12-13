import 'package:flutter/material.dart';

class TextUnderlined extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final Color underlineColor;
  final double underlineHeight;

  const TextUnderlined({
    Key? key,
    required this.text,
    this.style,
    this.underlineColor = Colors.white,
    this.underlineHeight = 0.5,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = style ?? const TextStyle();

    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        Text(
          text,
          style: effectiveStyle,
        ),
        Positioned(
          bottom: 0,
          child: Container(
            width: _getTextWidth(text, effectiveStyle),
            height: underlineHeight,
            color: underlineColor,
          ),
        ),
      ],
    );
  }

  double _getTextWidth(String text, TextStyle style) {
    final TextPainter textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    return textPainter.width;
  }
}
