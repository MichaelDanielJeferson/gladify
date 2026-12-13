import 'package:flutter/material.dart';

class Shadows {
  static const Color _color = Colors.black54;
  static const double _blur = 8;
  static const Offset _offset = Offset(0, 2);

  /// Untuk Icon: bayangan mengikuti bentuk glyph.
  static const List<Shadow> iconShadow = [
    Shadow(color: _color, blurRadius: _blur, offset: _offset),
  ];

  static const List<Shadow> textShadow = [
    Shadow(color: _color, blurRadius: _blur, offset: _offset),
  ];
}