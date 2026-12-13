// delete_message_dialog.dart
import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';

Future<void> showDeleteMessageDialog(
  BuildContext context,
  String messageId,
  GlobalKey key,
  bool isSender,
  Function(String) onDelete, // Callback untuk menghapus pesan
) async {
  RenderBox? renderBox = key.currentContext?.findRenderObject() as RenderBox?;
  if (renderBox == null) return; // Handle jika key.currentContext null
  Offset offset = renderBox.localToGlobal(Offset(0, renderBox.size.height));

  return showDialog<void>(
    barrierColor: const Color(0xFFAF47D2).withOpacity(0.01),
    context: context,
    builder: (BuildContext context) {
      return Stack(
        children: [
          Positioned(
            right: isSender ? offset.dx + 7 : null,
            left: isSender ? null : offset.dx + 7,
            top: offset.dy - 30,
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 15.0),
                decoration: BoxDecoration(
                  color: const Color.fromARGB(255, 36, 36, 36),
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton(
                      onPressed: () {
                        onDelete(messageId); // Panggil callback onDelete
                        Navigator.pop(context);
                      },
                      child: Row(
                        children: [
                          Icon(Icons.delete_outlined, color: Colors.white),
                          SizedBox(width: 10),
                          Text(
                            AppLocalizations.of(context)!.delete,
                            style: TextStyle(color: Colors.white, fontSize: 15)
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}