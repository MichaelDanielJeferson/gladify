import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../text/app_text_style.dart';
import '../button/btn_icon.dart';

class CustomTextField extends StatefulWidget {
  final String hintText;
  final TextEditingController? controller;
  final bool isPassword;
  final bool isEmail;
  final bool isUrl;
  final bool autofocus;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final IconData? icon;
  final VoidCallback? onPressed;
  final int? minLines;
  final int? maxLines;
  final BorderRadius? borderRadius;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;

  const CustomTextField({
    Key? key,
    required this.hintText,
    this.controller,
    this.isPassword = false,
    this.isEmail = false,
    this.isUrl = false,
    this.validator,
    this.onChanged,
    this.icon,
    this.onPressed,
    this.minLines = 1,
    this.maxLines,
    this.autofocus = false,
    this.borderRadius,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
  }) : super(key: key);

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _obscureText = true;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.isPassword;
  }

  @override
  Widget build(BuildContext context) {
    List<TextInputFormatter>? inputFormatters;

    if (widget.isUrl) {
      inputFormatters = [
        TextInputFormatter.withFunction((oldValue, newValue) {
          final text = newValue.text;
          if (text.isEmpty) {
            return newValue;
          }
          const prefix = "https://";
          if (prefix.startsWith(text)) {
            return newValue;
          }
          if (!text.startsWith(prefix)) {
            return oldValue;
          }
          final regex = RegExp(
            r"^https:\/\/[A-Za-z0-9._~:/?#\[\]@!$&'()*+,;=%-]*$",
          );
          if (!regex.hasMatch(text)) {
            return oldValue;
          }
          return newValue;
        }),
      ];
    } else if (widget.isEmail) {
      inputFormatters = [
        TextInputFormatter.withFunction((oldValue, newValue) {
          final text = newValue.text;
          if (text.isEmpty) {
            return newValue;
          }
          if (!RegExp(r'^[a-zA-Z0-9@._]*$').hasMatch(text)) {
            return oldValue;
          }
          if ('@'.allMatches(text).length > 1) {
            return oldValue;
          }
          final parts = text.split('@');
          final local = parts[0];
          if (!RegExp(r'^[a-zA-Z0-9._]*$').hasMatch(local)) {
            return oldValue;
          }
          if (parts.length == 2) {
            final domain = parts[1];
            if (!RegExp(r'^[a-zA-Z0-9.]*$').hasMatch(domain)) {
              return oldValue;
            }
            if (domain.startsWith('.')) {
              return oldValue;
            }
            if (domain.contains('..')) {
              return oldValue;
            }
          }
          return newValue;
        }),
      ];
    }

    if (widget.inputFormatters != null) {
      inputFormatters = [
        ...?inputFormatters,
        ...widget.inputFormatters!,
      ];
    }

    return Container(
      padding: const EdgeInsets.only(
        left: 16,
        top: 4,
        right: 4,
        bottom: 4,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF383838),
        borderRadius: widget.borderRadius ?? BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextFormField(
              controller: widget.controller,
              obscureText: _obscureText,
              validator: widget.validator,
              autofocus: widget.autofocus,
              onChanged: widget.onChanged,
              keyboardType: widget.isEmail
                  ? TextInputType.emailAddress
                  : widget.isUrl
                      ? TextInputType.url
                      : TextInputType.text,
              textCapitalization: widget.textCapitalization,
              inputFormatters: inputFormatters,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: widget.hintText,
                hintStyle: AppTextStyle.text15gray,
                border: InputBorder.none,
              ),
              minLines: widget.isPassword ? 1 : widget.minLines,
              maxLines: widget.isPassword ? 1 : widget.maxLines,
            ),
          ),
          if (widget.isPassword)
            BtnIcon(
              icon:
                  _obscureText ? Icons.visibility_off : Icons.visibility,
              color: Colors.white54,
              padding: const EdgeInsets.all(12),
              onPressed: () {
                setState(() {
                  _obscureText = !_obscureText;
                });
              },
            ),
          if (widget.icon != null && widget.onPressed != null)
            BtnIcon(
              onPressed: widget.onPressed!,
              icon: widget.icon!,
              backgroundColor: Colors.purple,
            ),
          if (widget.icon != null && widget.onPressed != null)
            const SizedBox(width: 10),
        ],
      ),
    );
  }
}