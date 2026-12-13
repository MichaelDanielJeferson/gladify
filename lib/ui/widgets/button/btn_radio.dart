import 'package:flutter/material.dart';
import '../widget_lain/widget_profile.dart';
import 'btn_elevated.dart';
import '../text/app_text_style.dart';

class BtnRadio extends StatelessWidget {
  final VoidCallback onPressed;
  final String label;
  final bool isSelected;
  final String? imageUrl;

  const BtnRadio({
    Key? key,
    required this.onPressed,
    required this.label,
    required this.isSelected,
    this.imageUrl
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: BtnElevated(
        onPressed: onPressed,
        borderRadius: BorderRadius.circular(20),
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
        child: Row(
          children: [
            if (imageUrl != null) ...[
              WidgetProfile(
                imageUrl: imageUrl!,
                size: 37,
              ),
              const SizedBox(width: 10)
            ],
            Expanded(
              child: Text(
                label,
                style: AppTextStyle.text15,
                overflow: TextOverflow.ellipsis
              )
            ),
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: Colors.white,
            ),
          ],
        )
      )
    );
  }
}