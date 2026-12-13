import 'package:flutter/material.dart';
import '../../../widgets/text/app_text_style.dart';

class AiDescription extends StatelessWidget{
  final String descriptions;
  final bool icon;
  final bool noSize;
  final double? width;

  const AiDescription({
    Key? key,
    required this.descriptions,
    this.icon = false,
    this.noSize = false,
    this.width = 278
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return noSize
      ? Row(
          children: [
            if (icon) ...[
              Icon(Icons.check_circle_outlined),
              SizedBox(width: 10),
            ],
            Text(
              descriptions,
              style: AppTextStyle.text15bold,
            ),
          ],
        )
      : Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon) ...[
              Icon(Icons.check_circle_outlined),
              SizedBox(width: 10),
            ],
            SizedBox(
              width: width,
              child: Text(
                descriptions,
                style: AppTextStyle.text15,
              ),
            ),
          ],
        );
  }
}