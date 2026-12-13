import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import '../../../widgets/widget_lain/widget_profile.dart';
import '../../../widgets/button/btn_elevated.dart';
import '../../../widgets/text/app_text_style.dart';

class ChatCard extends StatelessWidget {
  final String profileImageUrl;
  final String username;
  final String userStatus;
  final String lastMessage;
  final String lastMessageDate;
  final int unreadMessages;
  final bool isOnline;
  final bool isTyping;
  final VoidCallback onPressed;
  final VoidCallback onLongPress;
  final Color? backgroundColor;

  const ChatCard({
    Key? key,
    required this.profileImageUrl,
    required this.username,
    required this.userStatus,
    required this.lastMessage,
    required this.lastMessageDate,
    required this.unreadMessages,
    required this.isOnline,
    required this.isTyping,
    required this.onPressed,
    required this.onLongPress,
    this.backgroundColor
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 4.0, horizontal: 4.0),
      child: BtnElevated(
        onPressed: onPressed,
        onLongPress: onLongPress,
        backgroundColor: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            WidgetProfile(imageUrl: profileImageUrl, size: 50),
            const SizedBox(width: 15),
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        username,
                        style: AppTextStyle.text16bold,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (isOnline)
                        Container(
                          width: 8,
                          height: 8,
                          margin: EdgeInsets.only(left: 5),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    isTyping ? AppLocalizations.of(context)!.typing : lastMessage,
                    style: AppTextStyle.text14gray.copyWith(
                      color: isTyping ? Colors.white : null,
                      fontStyle:
                          isTyping ? FontStyle.italic : FontStyle.normal,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    lastMessageDate,
                    style: AppTextStyle.text12bold,
                  ),
                  const SizedBox(height: 10),
                  if (unreadMessages > 0)
                    Container(
                      padding: EdgeInsets.symmetric(
                          vertical: 1, horizontal: 5.3),
                      decoration: BoxDecoration(
                        color: Colors.redAccent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        unreadMessages.toString(),
                        style: AppTextStyle.text12bold,
                      ),
                    ),
                ],
              ),
            ),
          ],
        )
      )
    );
  }
}