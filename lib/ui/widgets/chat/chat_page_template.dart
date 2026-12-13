import 'dart:io';
import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import '../widget_lain/widget_profile.dart';
import '../button/btn_icon.dart';
import '../text/app_text_style.dart';
import '../widget_lain/line_space.dart';
import 'message_model.dart';
import 'chat_list_view.dart';
import 'chat_input_box.dart';
import 'custom_appbar.dart';
import 'image_full_screen.dart';
import 'video_player_screen.dart';
import 'delete_message_dialog.dart';

class ChatPageTemplate extends StatefulWidget {
  final bool isGroup;
  final String currentUserId;
  final String imgBusiness;
  final String businessName;
  final String businessDes;
  final List<String> memberPhoto;
  final VoidCallback onSettPressed;
  final VoidCallback onProfileTap;
  final VoidCallback onLinkTap;
  final VoidCallback onCallTap;

  final String title;
  final String subtitle;
  final String profileImage;

  const ChatPageTemplate({
    super.key,
    required this.isGroup,
    required this.currentUserId,
    required this.imgBusiness,
    required this.businessName,
    required this.businessDes,
    required this.memberPhoto,
    required this.onSettPressed,
    required this.onProfileTap,
    required this.onLinkTap,
    required this.onCallTap,
    required this.title,
    required this.subtitle,
    required this.profileImage,
  });

  @override
  State<ChatPageTemplate> createState() => _ChatPageTemplateState();
}

class _ChatPageTemplateState extends State<ChatPageTemplate> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  bool get isBusiness => widget.isGroup;
  List<MessageModel> messages = [];

  @override
  void initState() {
    super.initState();

    // contoh data awal
    messages = [
      MessageModel(
        id: "1",
        senderId: "user_2",
        text: "Halo 👋",
        status: "seen",
        senderName: "John",
      ),
      MessageModel(
        id: "2",
        senderId: widget.currentUserId,
        text: "Hai juga!",
        status: "sent",
      ),
    ];
  }

  // ================= SEND =================

  void _sendText() {
    if (_controller.text.trim().isEmpty) return;

    setState(() {
      messages.add(MessageModel(
        id: DateTime.now().toString(),
        senderId: widget.currentUserId,
        text: _controller.text,
        status: "sent",
      ));
    });

    _controller.clear();
    _scrollToBottom();
  }

  void _sendImage(File file) {
    setState(() {
      messages.add(MessageModel(
        id: DateTime.now().toString(),
        senderId: widget.currentUserId,
        imagePath: file.path,
        status: "sent",
      ));
    });
    _scrollToBottom();
  }

  void _sendVideo(File file) {
    setState(() {
      messages.add(MessageModel(
        id: DateTime.now().toString(),
        senderId: widget.currentUserId,
        videoPath: file.path,
        status: "sent",
      ));
    });
    _scrollToBottom();
  }

  void _sendVoice(String path) {
    setState(() {
      messages.add(MessageModel(
        id: DateTime.now().toString(),
        senderId: widget.currentUserId,
        audioPath: path,
        status: "sent",
      ));
    });
    _scrollToBottom();
  }

  // ================= DELETE =================

  void _deleteMessage(String id) {
    setState(() {
      messages.removeWhere((e) => e.id == id);
    });
  }

  void _onLongPress(BuildContext context, MessageModel msg, GlobalKey key, bool isMe) {
    showDeleteMessageDialog(
      context,
      msg.id,
      key,
      isMe,
      _deleteMessage,
    );
  }

  // ================= MEDIA =================

  void _openMedia(String path, bool isImage) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => isImage
            ? ImageFullScreen(imagePath: path)
            : VideoPlayerScreen(videoPath: path),
      ),
    );
  }

  // ================= SCROLL =================

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    int maxShow = 4;
    var photos = widget.memberPhoto;
    int extraCount = photos.length - maxShow;
    return Scaffold(
      appBar: isBusiness
          ? AppBar(
              title: Center(
                child: WidgetProfile(
                  imageUrl: widget.imgBusiness,
                  size: 40,
                ),
              ),
              actions: [
                BtnIcon(
                  onPressed: widget.onSettPressed, 
                  icon: Icons.settings_outlined
                ),
                SizedBox(width: 15)
              ],
            )
          : CustomChatAppBar(
              username: widget.title.trim().isEmpty ? AppLocalizations.of(context)!.usna : widget.title,
              userStatus: widget.subtitle,
              profileImageUrl: widget.profileImage,
              onBack: () => Navigator.pop(context),
              onProfileTap: widget.onProfileTap
            ),
      body: SafeArea(
        top: false,
        child: isBusiness
          ? Container(
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(widget.businessName, style: AppTextStyle.text18bold),
                  SizedBox(height: 5),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      widget.businessDes,
                      style: AppTextStyle.text14,
                      textAlign: TextAlign.center,
                    )
                  ),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ...List.generate(
                            photos.length > maxShow ? maxShow : photos.length,
                            (index) => Padding(
                              padding: const EdgeInsets.only(left: 9),
                              child: CircleAvatar(
                                radius: 15,
                                backgroundImage: NetworkImage(photos[index]),
                              ),
                            ),
                          ),

                          // 🔥 kalau lebih dari maxShow
                          if (photos.length > maxShow)
                            SizedBox(width: 5),
                          if (photos.length > maxShow)
                            Text(
                              "+$extraCount",
                              style: AppTextStyle.text12bold
                            )
                        ],
                      ),
                      LineSpace(height: 20, marginHorizontal: 12),
                      BtnIcon(
                        onPressed: widget.onLinkTap,
                        icon: Icons.link_outlined,
                        backgroundColor: Colors.blue,
                      ),
                      SizedBox(width: 10),
                      BtnIcon(
                        onPressed: widget.onCallTap,
                        icon: Icons.video_call_outlined,
                        backgroundColor: Colors.redAccent,
                      )
                    ],
                  ),
                  Expanded(
                    child: ChatListView(
                      messages: messages,
                      currentUserId: widget.currentUserId,
                      isGroup: widget.isGroup,
                      scrollController: _scrollController,
                      onImageTap: (p) => _openMedia(p, true),
                      onVideoTap: (p) => _openMedia(p, false),
                      onLongPress: _onLongPress,
                    ),
                  ),
                  ChatInputBox(
                    controller: _controller,
                    focusNode: _focusNode,
                    onSend: _sendText,
                    onTextChanged: (_) {},
                    onTextFieldTap: () {},
                    isToggled: true,
                    onKeyboardShown: _scrollToBottom,
                    onSendVoice: _sendVoice,
                    onSendImage: _sendImage,
                    onSendVideo: _sendVideo
                  )
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ChatListView(
                    messages: messages,
                    currentUserId: widget.currentUserId,
                    isGroup: widget.isGroup,
                    scrollController: _scrollController,
                    onImageTap: (p) => _openMedia(p, true),
                    onVideoTap: (p) => _openMedia(p, false),
                    onLongPress: _onLongPress,
                  ),
                ),
                ChatInputBox(
                  controller: _controller,
                  focusNode: _focusNode,
                  onSend: _sendText,
                  onTextChanged: (_) {},
                  onTextFieldTap: () {},
                  isToggled: true,
                  onKeyboardShown: _scrollToBottom,
                  onSendVoice: _sendVoice,
                  onSendImage: _sendImage,
                  onSendVideo: _sendVideo
                )
              ],
            )
      )
    );
  }
}