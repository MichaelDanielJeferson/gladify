import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'btn_icon.dart';
import '../text/app_text_style.dart';
import '../widget_lain/shadow.dart';

class BtnRight extends StatefulWidget {
  final VoidCallback onLike;
  final VoidCallback onComments;
  final VoidCallback onChat;
  final VoidCallback onShare;
  final bool isLiked;
  final int likeCount;
  final int commentCount;
  final int chatCount;
  final int shareCount;

  const BtnRight({
    super.key,
    required this.onLike,
    required this.onComments,
    required this.onChat,
    required this.onShare,
    required this.isLiked,
    required this.likeCount,
    required this.commentCount,
    required this.chatCount,
    required this.shareCount
  });

  @override
  State<BtnRight> createState() => _BtnRightState();
}

class _BtnRightState extends State<BtnRight>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );

    _animation = Tween<double>(begin: 1.0, end: 1.4).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOut,
      ),
    );
  }

  void _handleTap() {
    _controller.forward().then((_) {
      _controller.reverse();
    });
    widget.onLike();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ScaleTransition(
          scale: _animation,
          child: BtnIcon(
            onPressed: _handleTap,
            icon: FontAwesomeIcons.solidHeart.data,
            color: widget.isLiked ? Colors.red : Colors.white,
            number: widget.likeCount,
            padding: const EdgeInsets.all(5),
            shadows: Shadows.iconShadow,
            style: AppTextStyle.text12bold,
            size: 25.0,
          ),
        ),
        const SizedBox(height: 5),
        BtnIcon(
          onPressed: widget.onComments,
          icon: FontAwesomeIcons.solidCommentDots.data,
          number: widget.commentCount,
          shadows: Shadows.iconShadow,
          style: AppTextStyle.text12bold,
          size: 25.0
        ),
        const SizedBox(height: 5),
        BtnIcon(
          onPressed: widget.onChat,
          icon: FontAwesomeIcons.solidPaperPlane.data,
          number: widget.chatCount,
          shadows: Shadows.iconShadow,
          style: AppTextStyle.text12bold,
          size: 25.0
        ),
        const SizedBox(height: 5),
        BtnIcon(
          onPressed: widget.onShare,
          icon: FontAwesomeIcons.share.data,
          number: widget.shareCount,
          shadows: Shadows.iconShadow,
          style: AppTextStyle.text12bold,
          size: 25.0
        )
      ]
    );
  }
}