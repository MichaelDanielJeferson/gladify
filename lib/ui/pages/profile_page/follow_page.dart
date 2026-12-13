// import 'package:flutter/material.dart';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// import 'package:gladify/l10n/generated/app_localizations.dart';
// import 'profile_page.dart';
// import '../../widgets/widget_lain/widget_profile.dart';
// import '../../widgets/text/app_text_style.dart';
// import '../../widgets/button/btn_looping.dart';
// import '../../widgets/text/text_ellipsis.dart';
// import '../../widgets/button/btn_mini.dart';
// import '../../widgets/button/btn_inkwell.dart';
// import '../../../routes.dart';

// class FollowPage extends StatefulWidget{
//   final int initialIndex;

//   const FollowPage({
//     super.key,
//     this.initialIndex = 0,
//   });

//   @override
//   _FollowState createState() => _FollowState();
// }

// class _FollowState extends State<FollowPage>{
//   final List<Map<String, dynamic>> followers = [
//     {
//       "image": "https://i.pravatar.cc/150?img=1",
//       "username": "Andi",
//       "status": "unfollow"
//     },
//     {
//       "image": "https://i.pravatar.cc/150?img=2",
//       "username": "Budi",
//       "status": "follow"
//     },
//     {
//       "image": "https://i.pravatar.cc/150?img=3",
//       "username": "Citra",
//       "status": "follow"
//     },
//   ];

//   List<Map<String, dynamic>> get followingUsers =>
//       followers.where((user) => user['status'] == 'follow').toList();

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Row(
//           children: [
//             WidgetProfile(
//               imageUrl: "https://i.pravatar.cc/150?img=1",
//               size: 30,
//             ),
//             SizedBox(width: 10),
//             Text('Novrando Hizkia Nathanael', style: AppTextStyle.text17bold)
//           ],
//         ),
//       ),
//       body: Container(
//         width: double.infinity,
//         height: double.infinity,
//         child: BtnLooping(
//           btnTxt: true,
//           initialIndex: widget.initialIndex,
//           numbers: [
//             1750,
//             2150
//           ],
//           texts: [
//             AppLocalizations.of(context)!.followers,
//             AppLocalizations.of(context)!.following
//           ],
//           pages: [
//             _buildFollowers(),
//             _buildFollowing()
//           ],
//         )
//       ),
//     );
//   }

//   Widget _buildFollowers() {
//     return ListView.builder(
//       itemCount: followers.length,
//       itemBuilder: (context, index) {
//         final follow = followers[index];

//         return Container(
//           padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
//           child: Row(
//             children: [
//               BtnInkwell(
//                 child: Row(
//                   children: [
//                     WidgetProfile(
//                       imageUrl: follow['image'],
//                       size: 50,
//                     ),
//                     const SizedBox(width: 15),
//                     EllipsisTextWidget(
//                       text: follow['username'],
//                       fontSize: 15,
//                       width: 170,
//                       fontWeight: FontWeight.bold
//                     ),
//                   ],
//                 ),
//                 onTap: () => Navigator.pushNamed(context, AppRoutes.profilePage, arguments: ProfileSource.follow),
//               ),
//               Spacer(),
//               if (follow['status'] == 'unfollow')
//                 BtnMini(
//                   padding: EdgeInsets.symmetric(horizontal: 20),
//                   text: AppLocalizations.of(context)!.folBack,
//                   textStyle: AppTextStyle.text12bold,
//                   onPressed: () {}
//                 )
//               else
//                 BtnMini(
//                   icon: FontAwesomeIcons.solidPaperPlane.data,
//                   color: Color(0xFF181818),
//                   text: AppLocalizations.of(context)!.chat,
//                   onPressed: () {}
//                 )
//             ],
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildFollowing() {
//     return ListView.builder(
//       itemCount: followingUsers.length,
//       itemBuilder: (context, index) {
//         final follow = followingUsers[index];

//         return Container(
//           padding: const EdgeInsets.symmetric(
//             horizontal: 20,
//             vertical: 10,
//           ),
//           child: Row(
//             children: [
//               WidgetProfile(
//                 imageUrl: follow['image'],
//                 size: 50,
//               ),
//               const SizedBox(width: 15),
//               Expanded(
//                 child: EllipsisTextWidget(
//                   text: follow['username'],
//                   fontSize: 15,
//                   fontWeight: FontWeight.bold
//                 ),
//               ),
//               BtnMini(
//                 icon: FontAwesomeIcons.solidPaperPlane.data,
//                 color: const Color(0xFF181818),
//                 text: AppLocalizations.of(context)!.chat,
//                 onPressed: () {},
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
// }







// lib/pages/follow/follow_page.dart
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart'; // <-- tambah
import 'package:gladify/l10n/generated/app_localizations.dart';
import 'profile_page.dart';
import '../../widgets/widget_lain/widget_profile.dart';
import '../../widgets/text/app_text_style.dart';
import '../../widgets/button/btn_looping.dart';
import '../../widgets/text/text_ellipsis.dart';
import '../../widgets/button/btn_mini.dart';
import '../../widgets/button/btn_inkwell.dart';
import '../../../routes.dart';
import '../../../services/follow/get_follower_following_service.dart';
import '../../../services/follow/follow_session.dart';
import '../../../services/user/profile_session.dart';

class FollowPage extends StatefulWidget {
  final int initialIndex;

  const FollowPage({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<FollowPage> createState() => _FollowState();
}

class _FollowState extends State<FollowPage> {
  static const String _userIdKey = 'user_id'; // <-- key local storage

  final GetFollowerFollowingService _service = GetFollowerFollowingService();
  final FollowSession _session = FollowSession.instance;
  final ProfileSession _profileSession = ProfileSession.instance;

  String? _userId;
  bool _resolving = true;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_userIdKey);
    final resolved = raw?.trim();

    if (!mounted) return;
    setState(() {
      _userId = resolved;
      _resolving = false;
    });

    if (resolved == null || resolved.isEmpty) return;

    // Prefetch kedua tab (pakai cache bila ada)
    await Future.wait([
      _session.loadFollowers(_service, resolved),
      _session.loadFollowing(_service, resolved),
    ]);
  }

  Future<void> _refresh() async {
    final userId = _userId;
    if (userId == null || userId.isEmpty) return;
    await Future.wait([
      _session.loadFollowers(_service, userId, force: true),
      _session.loadFollowing(_service, userId, force: true),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    if (_resolving) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final userId = _userId;
    if (userId == null || userId.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(
          child: Text('User ID tidak ditemukan. Silakan login kembali.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: AnimatedBuilder(
          animation: _profileSession,
          builder: (context, _) {
            final photo = _profileSession.photoUrl;
            final username = _profileSession.username;
            return Row(
              children: [
                WidgetProfile(
                  imageUrl: photo.isNotEmpty ? photo : '',
                  size: 30,
                ),
                const SizedBox(width: 10),
                Text(username.isNotEmpty ? username : '-', style: AppTextStyle.text17bold)
              ],
            );
          },
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: AnimatedBuilder(
          animation: _session,
          builder: (context, _) {
            final followers = _session.followersOf(userId);
            final following = _session.followingOf(userId);
            final followerCount = followers?.totalItems ?? 0;
            final followingCount = following?.totalItems ?? 0;

            return Container(
              width: double.infinity,
              height: double.infinity,
              child: BtnLooping(
                btnTxt: true,
                initialIndex: widget.initialIndex,
                numbers: [followerCount, followingCount],
                texts: [
                  AppLocalizations.of(context)!.followers,
                  AppLocalizations.of(context)!.following,
                ],
                pages: [
                  _buildFollowers(userId),
                  _buildFollowing(userId),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFollowers(String userId) {
    final cache = _session.followersOf(userId);
    final loading = _session.isLoadingFollowers(userId);
    final error = _session.followersError(userId);

    if (loading && (cache == null || cache.items.isEmpty)) {
      return const Center(child: CircularProgressIndicator());
    }
    if (error != null && (cache == null || cache.items.isEmpty)) {
      return _buildError(
        error,
        () => _session.loadFollowers(_service, userId, force: true),
      );
    }
    if (cache == null || cache.items.isEmpty) {
      return const Center(child: Text('Belum ada follower.'));
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.pixels >= n.metrics.maxScrollExtent - 200) {
          if (cache.hasMore && !loading) {
            _session.loadFollowers(_service, userId, loadMore: true);
          }
        }
        return false;
      },
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: cache.items.length + (cache.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= cache.items.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          return _buildItem(cache.items[index]);
        },
      ),
    );
  }

  Widget _buildFollowing(String userId) {
    final cache = _session.followingOf(userId);
    final loading = _session.isLoadingFollowing(userId);
    final error = _session.followingError(userId);

    if (loading && (cache == null || cache.items.isEmpty)) {
      return const Center(child: CircularProgressIndicator());
    }
    if (error != null && (cache == null || cache.items.isEmpty)) {
      return _buildError(
        error,
        () => _session.loadFollowing(_service, userId, force: true),
      );
    }
    if (cache == null || cache.items.isEmpty) {
      return const Center(child: Text('Belum mengikuti siapa pun.'));
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.pixels >= n.metrics.maxScrollExtent - 200) {
          if (cache.hasMore && !loading) {
            _session.loadFollowing(_service, userId, loadMore: true);
          }
        }
        return false;
      },
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: cache.items.length + (cache.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= cache.items.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          return _buildItem(cache.items[index]);
        },
      ),
    );
  }

  Widget _buildItem(Map<String, dynamic> user) {
    final photo = (user['photo_url'] as String?) ?? '';
    final username = (user['username'] as String?) ?? '';
    final userId = (user['id'] as String?) ?? '';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          BtnInkwell(
            child: Row(
              children: [
                WidgetProfile(imageUrl: photo, size: 50),
                const SizedBox(width: 15),
                EllipsisTextWidget(
                  text: username,
                  fontSize: 15,
                  width: 170,
                  fontWeight: FontWeight.bold,
                ),
              ],
            ),
            onTap: () {
              Navigator.pushNamed(
                context,
                AppRoutes.profilePage,
                arguments: ProfilePageArgs(
                  source: ProfileSource.follow,
                  visitorData: VisitorProfileData(
                    userId: userId,
                    username: username,
                    photoUrl: photo,
                    followerCount: '0',
                    followingCount: '0',
                    bio: (user['bio'] as String?) ?? '',
                    links: const [],
                    isFollowed: false,
                  ),
                ),
              );
            },
          ),
          const Spacer(),
          BtnMini(
            icon: FontAwesomeIcons.solidPaperPlane.data,
            color: const Color(0xFF181818),
            text: AppLocalizations.of(context)!.chat,
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildError(String message, VoidCallback onRetry) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 24),
          child: Column(
            children: [
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: onRetry,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}