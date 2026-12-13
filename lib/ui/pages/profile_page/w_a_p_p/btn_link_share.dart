import 'package:flutter/material.dart';
import '../../../widgets/button/btn_elevated.dart';

  Widget buildBtn(
    VoidCallback onPressed,
    IconData icon,
    String text,
  ) {
    return BtnElevated(
      backgroundColor: Colors.white,
      padding: EdgeInsets.symmetric(vertical: 10),
      onPressed: onPressed,
      child: Column(
        children: [
          Icon(icon, color: Colors.black),
          Text(text, style: TextStyle(
              color: Colors.black,
              fontSize: 15,
              fontWeight: FontWeight.bold
            )
          )
        ],
      )
    );
  }