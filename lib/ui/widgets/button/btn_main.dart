import 'package:flutter/material.dart';
import 'btn_elevated.dart';

class BtnMain extends StatelessWidget{
  final VoidCallback onPressed;
  final IconData icon;
  final String label;
  final Color? iconColor;
  final Color? txtColor;
  final FontWeight? fontWeight;
  final double? size;

  const BtnMain({
    Key? key,
    required this.onPressed,
    required this.icon,
    required this.label,
    this.iconColor = Colors.white,
    this.txtColor = Colors.white,
    this.fontWeight,
    this.size = 15
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: BtnElevated(
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        backgroundColor: Colors.transparent,
        borderRadius: BorderRadius.circular(1),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: iconColor,
              size: size,
            ),
            Text(
              label,
              style: TextStyle(
                color: txtColor,
                fontSize: 10,
                fontWeight: fontWeight
              ),
            ),
          ],
        ),
      )
    );
  }
}