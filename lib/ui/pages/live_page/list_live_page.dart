import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import 'w_a_l_p/live_video_card.dart';
import 'w_a_l_p/comment_list.dart';
import '../profile_page/profile_page.dart';
import '../../widgets/button/btn_icon.dart';
import '../../widgets/text/app_text_style.dart';
import '../../../routes.dart';

class ListLivePage extends StatefulWidget {
  const ListLivePage({super.key});

  @override
  State<ListLivePage> createState() => _ListLiveState();
}

class _ListLiveState extends State<ListLivePage> {
  final List<Map<String, dynamic>> videoUrls = [
    {
      'video': 'images/video1.mp4',
      'profile': 'https://i.pravatar.cc/150?img=1',
      'name': 'Michael Daniel Jeferson',
      'judulLive': 'Yang cantik aja yang masuk',
      'profileJoin': [
        'https://i.pravatar.cc/150?img=2',
        'https://i.pravatar.cc/150?img=3',
        'https://i.pravatar.cc/150?img=4',
      ],
      'viewers': 13,
      'liveComments': [
        {
          'profileViewers': 'https://i.pravatar.cc/150?img=1',
          'comments': 'Keren banget 🔥'
        },
        {
          'profileViewers': 'https://i.pravatar.cc/150?img=2',
          'comments': 'Mantap hostnya'
        },
        {
          'profileViewers': 'https://i.pravatar.cc/150?img=3',
          'comments': 'Insightful sekali kamunya next saya aku lagi ya, aku mau wkwk'
        },
      ]
    },
    {
      'video': 'images/video2.mp4',
      'profile': 'https://i.pravatar.cc/150?img=5',
      'name': 'Novrando Hizkia Nathanael',
      'judulLive': 'Ngobrol santai malam ini',
      'profileJoin': [
        'https://i.pravatar.cc/150?img=6',
        'https://i.pravatar.cc/150?img=7',
        'https://i.pravatar.cc/150?img=8',
      ],
      'viewers': 23,
      'liveComments': [
        {
          'profileViewers': 'https://i.pravatar.cc/150?img=1',
          'comments': 'Keren banget 🔥'
        },
        {
          'profileViewers': 'https://i.pravatar.cc/150?img=2',
          'comments': 'Mantap hostnya'
        },
        {
          'profileViewers': 'https://i.pravatar.cc/150?img=3',
          'comments': 'Insightful sekali kamunya next saya aku lagi ya, aku mau wkwk'
        },
      ]
    }
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(
          color: Colors.white,
        ),
        title: Text(
          AppLocalizations.of(context)!.live,
          style: AppTextStyle.text18bold,
        ),
        actions: [
          BtnIcon(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.addRoomPage),
            icon: Icons.add_rounded,
            size: 23,
            color: Colors.white,
          ),
          const SizedBox(width: 15),
        ],
      ),
      body: SafeArea(
        top: false,
        child: _buildLiveCard()
      )
    );
  }

  Widget _buildLiveCard() {
    return PageView.builder(
      scrollDirection: Axis.vertical,
      itemCount: videoUrls.length,
      itemBuilder: (context, index) {
        final content = videoUrls[index];
        final liveComments = List<Map<String, dynamic>>.from(content['liveComments']);
        return GestureDetector(
          onTap: () => Navigator.pushNamed(
            context, AppRoutes.livePage,
            arguments: content
          ),
          child: Stack(
            children: [
              LiveVideoCard(
                videoPath: content['video'],
                profilehost: content['profile'],
                judul: content['judulLive'],
                profileGuest: List<String>.from(content['profileJoin']),
                viewerCount: content['viewers'],
                onProfileTap: () => Navigator.pushNamed(context, AppRoutes.profilePage, arguments: ProfileSource.live),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 40,
                child: CommentList(
                  profileViewers: liveComments.map((e) => e['profileViewers'] as String).toList(),
                  comments: liveComments.map((e) => e['comments'] as String).toList()
                )
              )
            ],
          )
        );
      },
    );
  }
}