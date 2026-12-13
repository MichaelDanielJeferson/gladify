import 'package:flutter/material.dart';
import '../text/app_text_style.dart';

class SearchBox extends StatefulWidget {
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String hintText;

  const SearchBox({
    Key? key,
    required this.hintText,
    this.controller,
    this.focusNode,
  }) : super(key: key);

  @override
  _SearchBoxState createState() => _SearchBoxState();
}

class _SearchBoxState extends State<SearchBox> {
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 7),
        decoration: BoxDecoration(
          color: Color(0xFF383838),
          borderRadius: BorderRadius.all(Radius.circular(20))
        ),
        child: Row(
          children: [
            Icon(Icons.search, size: 24, color: Colors.white),
            const SizedBox(width: 5),
            Expanded(
              child: TextField(
                controller: widget.controller,
                focusNode: widget.focusNode, 
                decoration: InputDecoration(
                  hintText: widget.hintText,
                  hintStyle: AppTextStyle.text14,
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.only(
                    top: 6, bottom: 6
                  )
                ),
              )
            )
          ],
        )
      )
    );
  }
}
