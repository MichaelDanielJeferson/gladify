import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_pool/video_pool.dart';
import '../profile_page/profile_page.dart';
import '../../widgets/widget_lain/video_controll.dart';
import '../../widgets/button/btn_right.dart';
import '../../widgets/widget_lain/widget_profile.dart';
import '../../widgets/widget_lain/verfy.dart';
import '../../widgets/widget_lain/comment_sheet.dart';
import '../../widgets/button/btn_follow.dart';
import '../../widgets/text/text_marketing.dart';
import '../../../services/cek_login/auth_navigation.dart';
import '../../../services/video/get_video_service.dart' show VideoModel;
import '../../../services/video/share_helper.dart';
import '../../../state/video_feed_provider.dart';
import '../../../services/video/visitor_videos_sync_service.dart';
import '../../../routes.dart';

class ForYouFeedView extends StatefulWidget {
  final bool isCommentOpen;
  final ValueChanged<bool> onCommentStateChanged;
  final VoidCallback? onRequestFollowingTab;
  final GlobalKey<VideoPlayerWidgetState>? videoKey;

  const ForYouFeedView({
    super.key,
    required this.isCommentOpen,
    required this.onCommentStateChanged,
    this.onRequestFollowingTab,
    this.videoKey,
  });

  @override
  State<ForYouFeedView> createState() => ForYouFeedViewState();
}

class ForYouFeedViewState extends State<ForYouFeedView> {
  GlobalKey<VideoPlayerWidgetState> get _videoKey =>
      widget.videoKey ?? _fallbackKey;
  final GlobalKey<VideoPlayerWidgetState> _fallbackKey = GlobalKey();

  Future<void> _handleLike(int index) async {
    if (index < 0) return;
    final provider = context.read<VideoFeedProvider>();
    if (index >= provider.videos.length) return;
    final allowed = await AuthNavigation.requireLogin(context);
    if (!allowed || !mounted) return;
    if (index >= provider.videos.length) return;
    final messenger = ScaffoldMessenger.of(context);
    final error = await provider.toggleLike(provider.videos[index]);
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
    }
  }

  Future<void> openComments(int index) async {
    final provider = context.read<VideoFeedProvider>();
    if (index < 0 || index >= provider.videos.length) return;
    final allowed = await AuthNavigation.requireLogin(context);
    if (!allowed || !mounted) return;
    widget.onCommentStateChanged(true);
    final video = provider.videos[index];
    try {
      await CommentSheet.show(
        context,
        videoId: video.id,
        initialCommentCount: provider.commentCount(video),
        imageUrl: video.owner.photoUrl,
        userName: video.owner.username,
        comentar: video.description,
        icon: Icons.arrow_upward,
        onPressed: () {},
        onCommentCountChanged: (delta) {
          provider.incrementCommentCount(video.id, delta);
        },
      );
    } finally {
      if (!mounted) return;
      widget.onCommentStateChanged(false);
    }
  }

  Future<void> _handleFollow(int index) async {
    if (index < 0) return;
    final provider = context.read<VideoFeedProvider>();
    if (index >= provider.videos.length) return;
    final allowed = await AuthNavigation.requireLogin(context);
    if (!allowed || !mounted) return;
    final video = provider.videos[index];
    final messenger = ScaffoldMessenger.of(context);
    final ok = await provider.followUser(video.owner.id);
    if (!ok) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Gagal mengikuti. Periksa koneksi Anda.'),
        ),
      );
    }
  }

  Future<void> _openOwnerProfile(int index) async {
    final provider = context.read<VideoFeedProvider>();
    if (index < 0 || index >= provider.videos.length) return;
    final allowed = await AuthNavigation.requireLogin(context);
    if (!allowed || !mounted) return;
    final video = provider.videos[index];

    debugPrint('OPEN OWNER PROFILE: ownerId="${video.owner.id}" '
        'username=${video.owner.username} myId=${provider.currentUserId}');

    unawaited(VisitorVideosSyncService.instance.load(video.owner.id));

    // Pakai follower count efektif (reaktif terhadap override)
    final effectiveFollowerCount = provider.followerCountOf(
      video.owner.id,
      fallback: video.owner.followerCount,
    );

    await AuthNavigation.handleNavigation(
      context,
      AppRoutes.profilePage,
      arguments: ProfilePageArgs(
        source: ProfileSource.home,
        visitorData: VisitorProfileData(
          userId: video.owner.id,
          username: video.owner.username,
          photoUrl: video.owner.photoUrl,
          followerCount: effectiveFollowerCount.toString(),
          followingCount: video.owner.followingCount.toString(),
          bio: video.owner.bio,
          links: video.owner.links,
          isFollowed: provider.isFollowed(video),
        ),
      ),
    );
  }

  Future<void> _openChat(int index) async {
    final provider = context.read<VideoFeedProvider>();
    if (index < 0 || index >= provider.videos.length) return;
    final allowed = await AuthNavigation.requireLogin(context);
    if (!allowed || !mounted) return;
    final video = provider.videos[index];
    await Navigator.pushNamed(
      context,
      AppRoutes.chattingPage,
      arguments: {
        'isGroup': false,
        'userId': video.owner.id,
        'title': video.owner.username,
        'subtitle': 'Online',
        'image': video.owner.photoUrl,
      },
    );
  }

  Future<void> _shareVideo(int index) async {
    final provider = context.read<VideoFeedProvider>();
    if (index < 0 || index >= provider.videos.length) return;
    final allowed = await AuthNavigation.requireLogin(context);
    if (!allowed || !mounted) return;
    if (index >= provider.videos.length) return;

    final video = provider.videos[index];
    if (provider.isSharePending(video.id)) return;

    final messenger = ScaffoldMessenger.of(context);
    final shareLink = await provider.toggleShare(video);
    if (!mounted) return;
    if (shareLink == null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Gagal membagikan video.')),
      );
      return;
    }

    await ShareHelper.openShareSheet(
      context,
      shareLink: shareLink,
      thumbnailUrl: video.thumbnailUrl,
      videoId: video.id,
      ownerUsername: video.owner.username,
      description: video.description,
    );
  }

  void _onPageChanged(int index) {
    context.read<VideoFeedProvider>().setCurrentIndex(index);
  }

  /// Avatar + badge verified yang REAKTIF terhadap follower override.
  Widget _buildAvatar(VideoModel video, VideoFeedProvider provider) {
    final verified = provider.isOwnerVerified(
      video.owner.id,
      fallback: video.owner.followerCount,
    );
    return Stack(
      children: [
        WidgetProfile(
          imageUrl: video.owner.photoUrl,
          size: 37,
        ),
        if (verified)
          Transform.translate(
            offset: const Offset(8.5, 23),
            child: const Verfy(icon: Icons.verified_rounded),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<VideoFeedProvider>(
      builder: (context, provider, _) {
        if (provider.videos.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.white),
          );
        }

        return VideoPlayerWidget(
          key: _videoKey,
          feedVersion: provider.feedVersion,
          sources: provider.videoSources,
          videoIds: provider.videoIdsCache,
          onIndexChanged: _onPageChanged,
          itemBuilder: (context, index, source) {
            if (index < 0 || index >= provider.videos.length) {
              return const SizedBox.shrink();
            }
            final video = provider.videos[index];
            final isOwn = provider.isOwnVideo(video);
            return AspectRatio(
              aspectRatio: video.resolvedAspectRatio,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  VideoCard(index: index, source: source),
                  if (!widget.isCommentOpen)
                    Align(
                      alignment: const Alignment(0.96, 0.92),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isOwn)
                            _buildAvatar(video, provider)
                          else
                            GestureDetector(
                              onTap: () => _openOwnerProfile(index),
                              child: _buildAvatar(video, provider),
                            ),
                          const SizedBox(height: 20),
                          BtnRight(
                            isLiked: provider.isLiked(video),
                            likeCount: provider.likeCount(video),
                            onLike: () => _handleLike(index),
                            commentCount: provider.commentCount(video),
                            onComments: () => openComments(index),
                            chatCount: 200,
                            onChat: () => _openChat(index),
                            shareCount: provider.shareCount(video),
                            onShare: () => _shareVideo(index),
                          ),
                          const SizedBox(height: 15),
                          if (!isOwn && !provider.isFollowed(video))
                            BtnFollow(
                              onPressed: () => _handleFollow(index),
                            ),
                        ],
                      ),
                    ),
                  if (!widget.isCommentOpen)
                    Align(
                      alignment: Alignment.bottomLeft,
                      child: Padding(
                        padding:
                            const EdgeInsets.only(bottom: 20, right: 16),
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width * 0.75,
                          child: TextMarketing(text: video.description),
                        ),
                      ),
                    ),
                  if (provider.isLoadingMore &&
                      index == provider.videos.length - 1)
                    const Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 20),
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}