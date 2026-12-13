import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../widgets/text/app_text_style.dart';

class InputTitle extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final int? maxLength;
  final int minLines;
  final int maxLines;

  const InputTitle({
    Key? key,
    required this.controller,
    required this.hintText,
    this.maxLength,
    this.minLines = 2,
    this.maxLines = 3
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.only(left: 20, bottom: 14, top: 5),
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
              maxLength: maxLength,
              textCapitalization: TextCapitalization.sentences,
              inputFormatters: maxLength != null
                  ? [LengthLimitingTextInputFormatter(maxLength)]
                  : null,
              style: AppTextStyle.text15,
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
                ValueListenableBuilder(
                  valueListenable: controller,
                  builder: (context, TextEditingValue value, _) {
                    final length = value.text.length;
                    return Text(
                      maxLength != null
                          ? '$length/$maxLength'
                          : '$length',
                      style: AppTextStyle.text12gray,
                    );
                  },
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}