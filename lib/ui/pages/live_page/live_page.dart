import 'dart:math';
import 'package:gladify/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'w_a_l_p/live_video_card.dart';
import 'w_a_l_p/comment_list.dart';
import '../profile_page/profile_page.dart';
import '../../../routes.dart';

class LivePage extends StatefulWidget {
  const LivePage({super.key});

  @override
  State<LivePage> createState() => _LiveState();
}

class _LiveState extends State<LivePage> {
  final TextEditingController controller = TextEditingController();
  bool isJoined = false;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void joinLive() {
    setState(() {
      isJoined = true;
    });
    print("User join live");
  }

  void leaveLive() {
    setState(() {
      isJoined = false;
    });
    print("User leave live");
  }

  @override
  Widget build(BuildContext context) {
    final data = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (data == null) {
      return Scaffold(
        body: Center(
          child: Text(AppLocalizations.of(context)!.notfound),
        ),
      );
    }
    final liveComments = List<Map<String, dynamic>>.from(data['liveComments']);
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.only(top: 45),
              child: LiveVideoCard(
                borderRadius: BorderRadius.circular(0),
                videoPath: data['video'],
                profilehost: data['profile'],
                username: data['name'],
                profileGuest: List<String>.from(data['profileJoin']),
                viewerCount: data['viewers'],
                onProfileTap: () => Navigator.pushNamed(context, AppRoutes.profilePage, arguments: ProfileSource.live),
              )
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: AnimatedPadding(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                padding: EdgeInsets.only(
                  bottom: max(
                    0,
                    MediaQuery.of(context).viewInsets.bottom - 1,
                  ),
                ),
                child: CommentList(
                  profileViewers: liveComments.map((e) => e['profileViewers'] as String).toList(),
                  comments: liveComments.map((e) => e['comments'] as String).toList(),
                  controller: controller,
                  currentUserProfile: 'https://i.pravatar.cc/150?img=1',
                  isJoined: isJoined,
                  onJoin: joinLive,
                  onLeave: leaveLive
                ),
              ),
            )
          ],
        )
      )
    );
  }
}