import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import 'w_a_c_b_c/chat_card.dart';
import 'w_a_c_b_c/modal_bottom.dart';
import 'w_a_c_b_c/btn_menu.dart';
import '../chatting_page/chatting_page.dart';
import '../../widgets/button/btn_icon.dart';
import '../../widgets/text/app_text_style.dart';
import '../../../routes.dart';

class ChatCardPage extends StatefulWidget{
  @override
  _ChatCardState createState() => _ChatCardState();
}

class _ChatCardState extends State<ChatCardPage>{
  bool isSelected = false;
  int? selectedIndex;
  final List<Map<String, dynamic>> chatList = [
    {
      "userId": "user_andi", 
      "image": "https://i.pravatar.cc/150?img=1",
      "username": "Andi",
      "status": "online",
      "lastMessage": "Halo bro",
      "date": "12:30",
      "unread": 2,
      "isOnline": true,
      "isTyping": false
    },
    {
      "userId": "user_budi",
      "image": "https://i.pravatar.cc/150?img=2",
      "username": "Budi",
      "status": "offline",
      "lastMessage": "Nanti ya",
      "date": "11:20",
      "unread": 0,
      "isOnline": false,
      "isTyping": false
    },
    {
      "userId": "user_citra",
      "image": "https://i.pravatar.cc/150?img=3",
      "username": "Citra",
      "status": "online",
      "lastMessage": "",
      "date": "10:10",
      "unread": 1,
      "isOnline": true,
      "isTyping": true
    },
  ];

  Future<void> _showMenu(BuildContext context) async {
    await ActionBottomSheet.show(
      context: context,
      isRow: true,
      children: [
        ActionIconButton(
          icon: Icons.lock,
          label: AppLocalizations.of(context)!.block,
          onTap: () {}
        ),
        ActionIconButton(
          icon: Icons.delete,
          label: AppLocalizations.of(context)!.delete,
          onTap: () {}
        ),
        ActionIconButton(
          icon: Icons.push_pin,
          label: AppLocalizations.of(context)!.pin,
          onTap: () {}
        )
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.chatting, style: AppTextStyle.text18bold),
        actions: [
          BtnIcon(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.searchContactPage),
            icon: Icons.search_outlined,
          ),
          const SizedBox(width: 10)
        ],
      ),
      floatingActionButton: Container(
        margin: EdgeInsets.only(bottom: 20),
          child: BtnIcon(
          onPressed: () => Navigator.pushNamed(context, AppRoutes.businessPage),
          icon: Icons.groups,
          backgroundColor: Colors.pinkAccent,
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        )
      ),
      body: _buildContentofFriends()
    );
  }

  Widget _buildContentofFriends() {
    return Column(
      children: [
        const SizedBox(height: 5),
        Expanded(
          child: ListView.builder(
            itemCount: chatList.length,
            itemBuilder: (context, index) {
              final chat = chatList[index];
              return ChatCard(
                profileImageUrl: chat['image'],
                username: chat['username'],
                userStatus: chat['status'],
                lastMessage: chat['lastMessage'],
                lastMessageDate: chat['date'],
                unreadMessages: chat['unread'],
                isOnline: chat['isOnline'],
                isTyping: chat['isTyping'],
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChattingPage(
                        isGroup: false,
                        userId: chat['userId'],
                        nama: chat['username'],
                        userStatus: chat['status'],
                        image: chat['image'],
                        businessDescription: "",
                        members: []
                      ),
                    ),
                  );
                },
                onLongPress: () async {
                  setState(() {
                    selectedIndex = index;
                    isSelected = true;
                  });
                  await _showMenu(context);
                  setState(() {
                    selectedIndex = null;
                    isSelected = false;
                  });
                },
                backgroundColor: selectedIndex == index
                      ? Colors.white.withOpacity(0.2)
                      : Color(0xFF181818)
              );
            },
          )
        )
      ],
    );
  }
}