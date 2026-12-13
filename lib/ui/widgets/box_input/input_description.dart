import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../text/app_text_style.dart';

class InputDescription extends StatelessWidget {
  final String hintText;
  final TextEditingController controller;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final bool showCounter;
  final int? minLines;
  final int? maxLines;

  const InputDescription({
    super.key,
    required this.hintText,
    required this.controller,
    this.inputFormatters,
    this.maxLength,
    this.showCounter = false,
    this.minLines,
    this.maxLines
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        TextFormField(
          controller: controller,
          minLines: minLines,
          maxLines: maxLines,
          maxLength: maxLength,
          style: AppTextStyle.text15,
          textAlignVertical: TextAlignVertical.top,
          textCapitalization: TextCapitalization.sentences,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          inputFormatters: inputFormatters,
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: AppTextStyle.text15gray,
            filled: true,
            fillColor: const Color(0xFF383838),
            counterText: "", 
            alignLabelWithHint: true,
            contentPadding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 16,
              bottom: showCounter ? 40 : 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide.none,
            ),
          ),
        ),

        if (showCounter)
          Positioned(
            right: 20,
            bottom: 12,
            child: ValueListenableBuilder(
              valueListenable: controller,
              builder: (context, TextEditingValue value, child) {
                return Text(
                  '${value.text.length}/${maxLength ?? 0}',
                  style: AppTextStyle.text12gray,
                );
              },
            ),
          ),
      ],
    );
  }
}