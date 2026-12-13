import 'package:flutter/material.dart';
import 'btn_elevated.dart';
import '../text/app_text_style.dart';

class BtnPrimary extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final Color? backgroundColor; 
  final IconData? icon;

  const BtnPrimary({
    Key? key,
    required this.text,
    required this.onPressed,
    this.backgroundColor = Colors.pinkAccent,
    this.icon
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BtnElevated(
      onPressed: onPressed,
      padding: EdgeInsets.symmetric(vertical: 16),
      borderRadius: BorderRadius.circular(20),
      backgroundColor: backgroundColor,
      child: Container(
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 24,
                color: Colors.white
              ),
              const SizedBox(width: 8),
            ],
            Text(
              text,
              style: AppTextStyle.text17bold
            ),
          ],
        )
      )
    );
  }
}