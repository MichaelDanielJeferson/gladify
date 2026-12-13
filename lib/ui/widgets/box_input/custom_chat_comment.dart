import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';

class ChatComment extends StatelessWidget {
  final VoidCallback? onTextFieldTap;
  final TextEditingController controller;
  final String? hintText;
  final int maxLines;
  final int minLines;
  final VoidCallback? onKeyboardShown;
  final FocusNode? focusNode;
  final ValueChanged<String>? onTextChanged;
  final bool autofocus;

  const ChatComment({
    Key? key,
    this.onTextFieldTap,
    required this.controller,
    this.hintText,
    this.maxLines = 3,
    this.minLines = 1,
    this.onKeyboardShown,
    this.focusNode,
    this.onTextChanged,
    this.autofocus = false
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Color(0xFF383838).withOpacity(0.5),
        borderRadius: BorderRadius.circular(30)
      ),
      child: TextField(
        onTap: () {
          onTextFieldTap?.call();
          onKeyboardShown?.call();
        },
        focusNode: focusNode,
        onChanged: onTextChanged,
        autofocus: autofocus,
        controller: controller,
        keyboardType: TextInputType.multiline,
        textCapitalization: TextCapitalization.sentences,
        maxLines: maxLines,
        minLines: minLines,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hintText ?? AppLocalizations.of(context)!.wrcomm,
          isDense: true,
          contentPadding: EdgeInsets.symmetric(vertical: 7),
          hintStyle: const TextStyle(color: Colors.white),
          border: InputBorder.none,
        ),
      ),
    );
  }
}