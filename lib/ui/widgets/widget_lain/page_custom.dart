import 'package:flutter/material.dart';

class PageCustom extends StatelessWidget {
  final PreferredSizeWidget appBar;
  final Widget child;

  const PageCustom({
    Key? key,
    required this.appBar,
    required this.child
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar,
      extendBodyBehindAppBar: true,
      body: Container(
        padding: EdgeInsets.only(
          top: 100, left: 20, right: 20
        ),
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF7B1FA2),
              Color(0xFF1565C0),
              Color(0xFF7B1FA2)
            ],
          ),
        ),
        child: child
      ),
    );
  }
}