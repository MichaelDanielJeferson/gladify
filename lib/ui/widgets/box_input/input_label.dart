import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../text/app_text_style.dart';
import '../button/btn_icon.dart';

class InputLabel extends StatelessWidget {
  final String label;
  final String hintText;
  final TextEditingController? controller;
  final TextStyle? titleStyle;
  final TextStyle? textStyle;
  final bool isPassword;
  final bool isNumber;
  final Color? color;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? backgroundColor;

  const InputLabel({
    Key? key,
    required this.label,
    required this.controller,
    required this.hintText,
    this.titleStyle,
    this.textStyle,
    this.isNumber = false,
    this.isPassword = false,
    this.color,
    this.onPressed,
    this.icon,
    this.backgroundColor
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 10),
      decoration: BoxDecoration(
        color: color ?? Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: titleStyle ?? AppTextStyle.text12bold,
          ),
          Row(
            children: [
              if (icon != null && onPressed != null)
                Transform.rotate(
                  angle: 2.3,
                  child: Icon(Icons.link_outlined, color: Colors.grey, size: 18,),
                ),
              Expanded(
                child: TextField(
                  controller: controller,
                  style: textStyle ?? AppTextStyle.text15,
                  keyboardType:
                      isNumber ? TextInputType.number : TextInputType.text,
                  inputFormatters: isNumber
                      ? [FilteringTextInputFormatter.digitsOnly]
                      : null,
                  obscureText: isPassword,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: hintText,
                    hintStyle: const TextStyle(color: Colors.grey),
                  ),
                ),
              ),
              if (icon != null && onPressed != null)
                BtnIcon(
                  onPressed: onPressed ?? () {},
                  backgroundColor: backgroundColor ?? Colors.pinkAccent,
                  icon: icon!,
                )
            ],
          )
        ],
      )
    );
  }
}