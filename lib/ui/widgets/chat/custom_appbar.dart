import 'package:flutter/material.dart';
import '../button/btn_icon.dart';
import '../widget_lain/widget_profile.dart';
import '../button/btn_inkwell.dart';

class CustomChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String username;
  final String userStatus;
  final String profileImageUrl;
  final VoidCallback onBack;
  final VoidCallback onProfileTap;

  const CustomChatAppBar({
    Key? key,
    required this.username,
    required this.userStatus,
    required this.profileImageUrl,
    required this.onBack,
    required this.onProfileTap,
  }) : super(key: key);

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      title: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Transform.translate(
            offset: Offset(0, 0),
            child: BtnIcon(
              icon: Icons.arrow_back,
              onPressed: onBack,
            ),
          ),
          Expanded(
            child: BtnInkwell(
              onTap: onProfileTap,
              child: Row(
                children: [
                  WidgetProfile(imageUrl: profileImageUrl, size: 40),
                  SizedBox(width: 3.0),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.0),
                    width: 160,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          username,
                          style: TextStyle(color: Colors.white, fontSize: 15.0, fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 2.0),
                        Text(
                          userStatus,
                          style: TextStyle(color: Colors.white, fontSize: 9.0),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              )
            )
          )
        ],
      )
    );
  }
}
