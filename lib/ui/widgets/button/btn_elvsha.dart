import 'package:flutter/material.dart';
import 'btn_elevated.dart';
import '../../widgets/text/app_text_style.dart';

class BtnElvsha extends StatelessWidget{
  final VoidCallback onPressed;
  final IconData? icon;
  final IconData iconArrow;
  final String btnName;

  const BtnElvsha({
    Key? key,
    required this.onPressed,
    required this.iconArrow,
    required this.btnName,
    this.icon
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BtnElevated(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      borderRadius: BorderRadius.circular(0),
      backgroundColor: Colors.black,
      elevation: 0,
      onPressed: onPressed, 
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: Colors.white),
            SizedBox(width: 15),
          ],
          Text(btnName, style: AppTextStyle.text15),
          Spacer(),
          Icon(iconArrow, size: 24, color: Colors.white)
        ],
      )
    );
  }
}