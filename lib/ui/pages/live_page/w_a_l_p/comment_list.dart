import 'dart:math';
import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import '../../../widgets/button/btn_mini.dart';
import '../../../widgets/widget_lain/widget_profile.dart';
import '../../../widgets/widget_lain/shadow.dart';
import '../../../widgets/box_input/custom_chat_comment.dart';
import '../../../widgets/button/btn_icon.dart';
import '../../../widgets/text/app_text_style.dart';

class CommentList extends StatefulWidget {
  final List<String> profileViewers;
  final List<String> comments;
  final TextEditingController? controller;
  final String? currentUserProfile;
  final VoidCallback? onJoin;
  final bool? isJoined;
  final VoidCallback? onLeave;

  const CommentList({
    super.key,
    required this.profileViewers,
    required this.comments,
    this.currentUserProfile,
    this.controller,
    this.onJoin,
    this.isJoined,
    this.onLeave
  });

  @override
  State<CommentList> createState() => _CommentListState();
}

class _CommentListState extends State<CommentList>
    with TickerProviderStateMixin {
  bool isTyping = false;
  late List<String> localComments;
  late List<String> localProfiles;
  final List<LoveData> loves = [];

  @override
  void initState() {
    super.initState();
    localComments = List.from(widget.comments);
    localProfiles = List.from(widget.profileViewers);
    widget.controller?.addListener(() {
      final typing = widget.controller!.text.trim().isNotEmpty;
      if (typing != isTyping) {
        setState(() {
          isTyping = typing;
        });
      }
    });
  }

  void sendComment() {
    final text = widget.controller!.text.trim();
    if (text.isEmpty) return;
    setState(() {
      localComments.add(text);
      localProfiles.add(widget.currentUserProfile!);
    });
    widget.controller!.clear();
  }

  void showLoveAnimation() {
    final random = Random();
    final controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    final animation = CurvedAnimation(
      parent: controller,
      curve: Curves.easeOut,
    );
    final love = LoveData(
      controller: controller,
      animation: animation,
      left: random.nextDouble() * 80 - 40,
      size: 30 + random.nextDouble() * 30,
      color: Colors.primaries[
          random.nextInt(Colors.primaries.length)],
    );
    setState(() {
      loves.add(love);
    });
    controller.forward();
    controller.addListener(() {
      setState(() {});
    });
    controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        controller.dispose();
        setState(() {
          loves.remove(love);
        });
      }
    });
  }

  @override
  void dispose() {
    for (final love in loves) {
      love.controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final itemCount =
        localComments.length < localProfiles.length
            ? localComments.length
            : localProfiles.length;

    return SizedBox(
      height: 400,
      child: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: ListView.builder(
                        reverse: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.only(top: 10),
                        itemCount: itemCount,
                        itemBuilder: (context, index) {
                          final reverseIndex = itemCount - 1 - index;
                          return Padding(
                            padding: const EdgeInsets.only(left: 10, right: 10, bottom: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                WidgetProfile(
                                  imageUrl: localProfiles[reverseIndex],
                                  size: 30,
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    localComments[reverseIndex],
                                    style: AppTextStyle.text15.copyWith(
                                      shadows: Shadows.textShadow,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    if (widget.isJoined ?? false) ...[
                      BtnMini(
                        text: AppLocalizations.of(context)!.exit,
                        color: Colors.white.withOpacity(0.2),
                        minimumSize: Size(0, 0),
                        textStyle: AppTextStyle.text12bold,
                        padding: EdgeInsets.symmetric(vertical: 7, horizontal: 15),
                        onPressed: widget.onLeave ?? () {}
                      ),
                      SizedBox(width: 10)
                    ]
                  ],
                )
              ),
              if (widget.controller != null && !(widget.isJoined ?? false)) ...[
                Padding(
                  padding: const EdgeInsets.only(left: 10, bottom: 10, right: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: ChatComment(
                          controller: widget.controller!,
                        ),
                      ),
                      const SizedBox(width: 10),
                      if (isTyping)
                        BtnIcon(
                          onPressed: sendComment,
                          backgroundColor: Colors.pinkAccent,
                          padding: const EdgeInsets.all(7),
                          icon: Icons.arrow_upward,
                        ),
                      if (!isTyping) ...[
                        BtnIcon(
                          onPressed: showLoveAnimation,
                          backgroundColor: const Color(0xFF383838).withOpacity(0.5),
                          padding: const EdgeInsets.all(7),
                          icon: Icons.favorite,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 10),
                      ],
                      if (!isTyping)
                        SizedBox(
                          height: 35,
                          child: BtnMini(
                            text: AppLocalizations.of(context)!.join,
                            onPressed: widget.onJoin ?? () {},
                            minimumSize: Size(0, 0),
                            textStyle: AppTextStyle.text12bold,
                            padding: EdgeInsets.symmetric(vertical: 7, horizontal: 15),
                          )
                        )
                    ],
                  ),
                ),
              ]
            ],
          ),
          IgnorePointer(
            child: Stack(
              children: loves.map((love) {
                final value = love.animation.value;
                return Positioned(
                  bottom: 70 + (value * 250),
                  left: MediaQuery.of(context).size.width / 2 + love.left,
                  child: Opacity(
                    opacity: 1 - value,
                    child: Transform.scale(
                      scale: 0.8 + (value * 0.8),
                      child: Transform.rotate(
                        angle: value,
                        child: Icon(
                          Icons.favorite,
                          color: love.color,
                          size: love.size,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class LoveData {
  final AnimationController controller;
  final Animation<double> animation;
  final double left;
  final double size;
  final Color color;

  LoveData({
    required this.controller,
    required this.animation,
    required this.left,
    required this.size,
    required this.color,
  });
}