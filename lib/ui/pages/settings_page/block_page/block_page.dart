import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import '../../../widgets/button/btn_icon.dart';
import '../../../widgets/widget_lain/widget_profile.dart';
import '../../../widgets/button/btn_radio.dart';
import '../../../widgets/text/app_text_style.dart';

class BlockPage extends StatefulWidget{
  @override
  _BlockState createState() => _BlockState();
}

class _BlockState extends State<BlockPage>{
  bool isAddBlock = false;
  final List<Map<String, dynamic>> blockedUsers = [
    {
      "imageUrl": "https://example.com/user-profile.jpg",
      "userName": "Michael Daniel Jeferson Wariki Tuuk",
    },
    {
      "imageUrl": "https://example.com/user2.jpg",
      "userName": "John Doe",
    },
    {
      "imageUrl": "https://example.com/user3.jpg",
      "userName": "Jane Smith",
    },
  ];

  final List<Map<String, dynamic>> allUsers = [
    {
      "imageUrl": "https://example.com/user-profile.jpg",
      "userName": "Joanne Mangi Tuuk Lingga Labbaa",
    },
    {
      "imageUrl": "https://example.com/user2.jpg",
      "userName": "Timoti Landyy",
    },
    {
      "imageUrl": "https://example.com/user3.jpg",
      "userName": "Azkhaa Alik Mukhzakhir",
    },
  ];

  Set<String> selectedUsers = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isAddBlock
              ? AppLocalizations.of(context)!.block
              : AppLocalizations.of(context)!.blocked,
          style: AppTextStyle.text17bold
        ),
        actions: [
          isAddBlock
              ? BtnIcon(
                backgroundColor: Colors.pinkAccent,
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                  onPressed: () {
                    setState(() {
                      isAddBlock = false;
                    });
                  },
                  icon: Icons.check_outlined
                )
              : BtnIcon(
                  onPressed: () {
                    setState(() {
                      isAddBlock = !isAddBlock;
                    });
                  },
                  icon: Icons.add_outlined
                ),
          SizedBox(width: 15)
        ],
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            Text(
              isAddBlock
                  ? AppLocalizations.of(context)!.blkDess
                  : AppLocalizations.of(context)!.blkdDess,
              style: AppTextStyle.text15
            ),
            SizedBox(height: 20),
            if (!isAddBlock)
              ...blockedUsers.map((user) {
                return _buildContiner(
                  user["imageUrl"],
                  user["userName"],
                  () {
                    setState(() {
                      blockedUsers.remove(user);
                    });
                  }
                );
              }).toList(),
            if (isAddBlock)
              ...allUsers.map((user) {
                final userName = user["userName"];

                return BtnRadio(
                  imageUrl: user["imageUrl"],
                  label: userName,
                  isSelected: selectedUsers.contains(userName),
                  onPressed: () {
                    setState(() {
                      if (selectedUsers.contains(userName)) {
                        selectedUsers.remove(userName);
                      } else {
                        selectedUsers.add(userName);
                      }
                    });
                  },
                );
              }).toList(),
          ],
        ),
      )
    );
  }

  Widget _buildContiner(
    String imageUrl,
    String userName,
    VoidCallback onPressed
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.only(left: 12, top: 10, right: 10, bottom: 10),
      decoration: BoxDecoration(
        color: Color(0xFF181818),
        borderRadius: BorderRadius.circular(20)
      ),
      child: Row(
        children: [
          WidgetProfile(
            imageUrl: imageUrl,
            size: 37,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              userName,
              style: AppTextStyle.text15bold,
              overflow: TextOverflow.ellipsis
            )
          ),
          BtnIcon(
            onPressed: onPressed,
            icon: Icons.close_outlined
          )
        ],
      ),
    );
  }
}