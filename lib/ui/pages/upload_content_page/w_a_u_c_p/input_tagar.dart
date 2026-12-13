import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../widgets/button/btn_mini.dart';
import '../../../widgets/text/app_text_style.dart';

class InputTagar extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final VoidCallback onPressed;
  final String text;
  final String tagarCount;
  final int minLines;
  final int maxLines;
  final bool isEmpty;

  const InputTagar({
    Key? key,
    required this.controller,
    required this.hintText,
    required this.text,
    required this.onPressed,
    required this.tagarCount,
    required this.isEmpty,
    this.minLines = 1,
    this.maxLines = 3,
  }) : super(key: key);

  TextInputFormatter _hashtagFormatter() {
    return TextInputFormatter.withFunction(
      (oldValue, newValue) {
        String oldText = oldValue.text;
        String newText = newValue.text;
        if (oldText.isEmpty && newText == ' ') {
          return oldValue;
        }
        if (newText.isEmpty) return newValue;
        bool isDeleting = newText.length < oldText.length;
        if (isDeleting) {
          return newValue;
        }
        if (newText.contains('  ')) {
          return oldValue;
        }
        if (oldText.isEmpty && !newText.startsWith('#')) {
          newText = '#$newText';
          return TextEditingValue(
            text: newText,
            selection: TextSelection.collapsed(offset: newText.length),
          );
        }
        if (oldText.endsWith('#') && newText.endsWith(' ')) {
          return oldValue;
        }
        RegExp validChar = RegExp(r'[a-zA-Z]');
        if (oldText.endsWith('#')) {
          String lastChar = newText.substring(newText.length - 1);
          if (!validChar.hasMatch(lastChar)) {
            return oldValue;
          }
        }
        if (newText.endsWith(' ') && !oldText.endsWith(' ')) {
          int count = '#'.allMatches(newText).length;
          if (count >= 3) return oldValue;
          newText = '$newText#';
          return TextEditingValue(
            text: newText,
            selection: TextSelection.collapsed(offset: newText.length),
          );
        }
        if (oldText.endsWith(' ') && !newText.endsWith(' ')) {
          int count = '#'.allMatches(oldText).length;
          if (count >= 3) return oldValue;
          String lastChar = newText.substring(newText.length - 1);
          newText = '$oldText#$lastChar';
          return TextEditingValue(
            text: newText,
            selection: TextSelection.collapsed(offset: newText.length),
          );
        }
        return newValue;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.only(left: 20, bottom: 3, top: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: const Color(0xFF181818),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.only(right: 20),
            child: TextField(
              controller: controller,
              minLines: minLines,
              maxLines: maxLines,
              style: AppTextStyle.text15,
              inputFormatters: [
                _hashtagFormatter(),
              ],
              decoration: InputDecoration(
                border: InputBorder.none,
                hintStyle: AppTextStyle.text15,
                hintText: hintText,
                counterText: "",
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Row(
              children: [
                Text(
                  tagarCount,
                  style: AppTextStyle.text12bold,
                ),
                const Spacer(),
                isEmpty
                    ? SizedBox(height: 48)
                    : BtnMini(
                        text: text,
                        onPressed: onPressed,
                      )
              ],
            ),
          )
        ],
      ),
    );
  }
}