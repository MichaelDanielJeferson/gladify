import 'package:flutter/material.dart';
import 'dart:io';
import 'package:gladify/l10n/generated/app_localizations.dart';
import '../text/app_text_style.dart';

class ImageFullScreen extends StatelessWidget {
  final String imagePath;

  ImageFullScreen({required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        title: Text(AppLocalizations.of(context)!.image, style: AppTextStyle.text17bold),
      ),
      body: Center(
        child: Image.file(
          File(imagePath),
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}