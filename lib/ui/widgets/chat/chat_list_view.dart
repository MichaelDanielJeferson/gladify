import 'package:flutter/material.dart';
import 'chat_bubble.dart';
import 'message_model.dart';

class ChatListView extends StatelessWidget {
  final List<MessageModel> messages;
  final String currentUserId;
  final bool isGroup;
  final ScrollController scrollController;

  final Function(String) onImageTap;
  final Function(String) onVideoTap;
  final Function(BuildContext, MessageModel, GlobalKey, bool) onLongPress;

  const ChatListView({
    super.key,
    required this.messages,
    required this.currentUserId,
    required this.isGroup,
    required this.scrollController,
    required this.onImageTap,
    required this.onVideoTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: scrollController,
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final msg = messages[index];
        final isMe = msg.senderId == currentUserId;
        final key = GlobalKey();

        return GestureDetector(
          key: key,
          onLongPress: () => onLongPress(context, msg, key, isMe),
          child: Column(
            crossAxisAlignment:
                isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              // 🔥 KHUSUS GROUP → tampilkan nama
              if (isGroup && !isMe && msg.senderName != null)
                Padding(
                  padding: const EdgeInsets.only(left: 12, bottom: 2),
                  child: Text(
                    msg.senderName!,
                    style: TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ),

              ChatBubble(
                message: msg.text,
                isSender: isMe,
                status: msg.status,
                audioPath: msg.audioPath,
                imagePath: msg.imagePath,
                videoPath: msg.videoPath,
                onImageTap: onImageTap,
                onVideoTap: onVideoTap,
              ),
            ],
          ),
        );
      },
    );
  }
}