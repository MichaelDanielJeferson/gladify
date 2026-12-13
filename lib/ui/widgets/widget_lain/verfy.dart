import 'package:flutter/material.dart';

class Verfy extends StatelessWidget {
  final IconData icon;
  final double size;

  const Verfy({
    Key? key,
    required this.icon,
    this.size = 20.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (Rect bounds) {
        return LinearGradient(
          colors: [
            Color(0xFFFFD700),
            Color(0xFFFFAA00),
            Color(0xFFB8860B),
            Color(0xFFFFFACD), 
            Color(0xFFFFD700), 
          ],
          stops: [
            0.0,
            0.3,
            0.6,
            0.8,
            1.0,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(bounds);
      },
      child: Icon(
        icon,
        size: size,
      ),
    );
  }
}