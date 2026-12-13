import 'package:flutter/material.dart';
import '../../../widgets/text/app_text_style.dart';

class BtnSearch extends StatelessWidget {
  final VoidCallback onPressed;
  final String label;

  const BtnSearch({
    super.key,
    required this.onPressed,
    required this.label
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Color(0xFF383838),
          padding: const EdgeInsets.symmetric(horizontal: 7),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          minimumSize: const Size(0, 35),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          splashFactory: NoSplash.splashFactory,
          animationDuration: Duration.zero,
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          mainAxisSize: MainAxisSize.max,  
          children: [
            Icon(Icons.search, size: 24, color: Colors.white),
            const SizedBox(width: 5),
            Text(
              label,
              style: AppTextStyle.text14,
            ),
          ],
        ),
      )
    );
  }
}