import 'package:flutter/material.dart';
import 'w_a_c_p/link_modal.dart';
import '../profile_page/profile_page.dart';
import '../../widgets/chat/chat_page_template.dart';
import '../../../routes.dart';

class ChattingPage extends StatefulWidget {
  final bool isGroup;
  final String userId;
  final String nama;
  final String userStatus;
  final String image;
  final String businessDescription;
  final List<Map<String, dynamic>> members;

  const ChattingPage({
    super.key,
    required this.isGroup,
    required this.userId,
    required this.nama,
    required this.userStatus,
    required this.image,
    this.businessDescription = "",
    this.members = const []
  });

  @override
  State<ChattingPage> createState() => _ChattingState();
}

class _ChattingState extends State<ChattingPage> {
  final List<String> links = [
    "https://neurora.com",
    "https://instagram.com/neurora",
    "https://youtube.com/@neurora",
    "https://t.me/neurora",
    "https://neurora.com",
    "https://instagram.com/neurora",
    "https://youtube.com/@neurora",
    "https://t.me/neurora",
  ];

  String? validateHttpsUrl(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'URL tidak boleh kosong';
    }
    final regex = RegExp(
      r'^https:\/\/([a-zA-Z0-9-]+\.)+[a-zA-Z]{2,}(\/[^\s]*)?$',
      caseSensitive: false,
    );
    if (!regex.hasMatch(value.trim())) {
      return 'Masukkan URL HTTPS yang valid';
    }
    return null;
  }

  void _showLinkModal() {
    showDialog(
      context: context,
      builder: (context) {
        return LinkModal(
          links: links,
          onAddLink: () {
            Navigator.pop(context);
            Future.delayed(
              const Duration(milliseconds: 200),
              () {
                _showAddLinkModal();
              },
            );
          },
        );
      },
    );
  }


  void _showAddLinkModal() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AddLinkModal(
          controller: controller,
          validator: validateHttpsUrl,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChatPageTemplate(
      isGroup: widget.isGroup,
      currentUserId: widget.userId,
      imgBusiness: widget.image,
      businessName: widget.nama,
      businessDes: widget.businessDescription!,
      memberPhoto: widget.members!
        .map((member) => member["imguser"].toString())
        .toList(),
      title: widget.nama,
      subtitle: widget.userStatus,
      profileImage: widget.image,
      onProfileTap: () => Navigator.pushNamed(
        context,
        AppRoutes.profilePage,
        arguments: ProfileSource.home,
      ),
      onSettPressed: () => Navigator.pushNamed(
        context,
        AppRoutes.settingsBusinessPage,
        arguments: {
          "image": widget.image,
          "title": widget.nama,
          "businessDescription": widget.businessDescription,
          "members": widget.members,
        },
      ),
      onLinkTap: _showLinkModal,
      onCallTap: () {},
    );
  }
}