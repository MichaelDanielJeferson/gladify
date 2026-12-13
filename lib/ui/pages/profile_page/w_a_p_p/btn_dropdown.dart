import 'package:flutter/material.dart';
import '../../../widgets/button/btn_elevated.dart';
import '../../../widgets/button/btn_inkwell.dart';
import '../../../widgets/text/app_text_style.dart';
import '../../../widgets/widget_lain/animation.dart';

Widget BtnDropDown({
  required VoidCallback onPressed,
  required String label,
  required IconData icon,
  required bool isOpen,
  required List<String> items,
  required Function(String) onItemSelect,
  required BoxConstraints constraints,
}) {
  return Column(
    children: [
      BtnElevated(
        onPressed: onPressed,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        borderRadius: BorderRadius.circular(20),
        child: Row(
          children: [
            Text(label, style: AppTextStyle.text15),
            const Spacer(),
            Icon(icon, color: Colors.white)
          ],
        )
      ),
      animatedItem(
        isOpen: isOpen,
        child: Container(
          margin: const EdgeInsets.only(top: 20),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF181818),
            borderRadius: BorderRadius.circular(20),
          ),
          child: ConstrainedBox(
            constraints: constraints,
            child: SingleChildScrollView(
              child: Column(
                children: items.map((item) {
                  return BtnInkwell(
                    onTap: () => onItemSelect(item),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 10,
                      ),
                      child: Text(item, style: const TextStyle(color: Colors.white)),
                    ),
                  );
                }).toList(),
              ),
            ),
          )
        ),
      ),
    ],
  );
}