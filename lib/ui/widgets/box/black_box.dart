import 'package:flutter/material.dart';
import '../text/app_text_style.dart';
import '../button/btn_icon.dart';

class BlackBox extends StatelessWidget{
  final String label;
  final String data;
  final Color? color;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? backgroundColor;

  const BlackBox({
    Key? key,
    required this.label,
    required this.data,
    this.color,
    this.onPressed,
    this.icon,
    this.backgroundColor
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 20),
      padding: EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      decoration: BoxDecoration(
        color: color ?? Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20)
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyle.text12bold),
          SizedBox(height: 5),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (icon != null && onPressed != null)
                Transform.rotate(
                  angle: 2.3,
                  child: Icon(Icons.link_outlined, size: 18,),
                ),
              Expanded(
                child: Text(data, style: AppTextStyle.text15bold),
              ),
              if (icon != null && onPressed != null)
                BtnIcon(
                  onPressed: onPressed ?? () {},
                  backgroundColor: backgroundColor,
                  icon: icon!
                )
            ],
          )
        ],
      )
    );
  }
}