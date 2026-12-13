import 'package:flutter/material.dart';

class WaveformPainter extends CustomPainter {
  final List<double> waveData;

  WaveformPainter(this.waveData);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.yellow.shade300,
          Colors.purple.shade300,
          Colors.pink.shade300,
        ],
      ).createShader(Rect.fromLTWH(0, 0, 0, size.height)); // Tinggi gradient sesuai tinggi canvas

    final barWidth = size.width / (waveData.length * 1.5); // Spasi antar bar
    const maxAmplitude = 30.0; // Skala maksimum visual

    for (var i = 0; i < waveData.length; i++) {
      final x = i * barWidth * 1.5 + barWidth / 2;
      final y = size.height * (1 - (waveData[i] / maxAmplitude).clamp(0.0, 1.0)); // Normalisasi dan skala

      canvas.drawLine(
        Offset(x, size.height),
        Offset(x, y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant WaveformPainter oldDelegate) {
    return oldDelegate.waveData != waveData;
  }
}