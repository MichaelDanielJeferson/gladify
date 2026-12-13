import 'package:flutter/material.dart';

  Widget animatedItem({
    required bool isOpen,
    required Widget child,
  }) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      child: ConstrainedBox(
        constraints: isOpen
            ? const BoxConstraints()
            : const BoxConstraints(maxHeight: 0),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 300),
          opacity: isOpen ? 1 : 0,
          child: child,
        ),
      ),
    );
  }