// // import 'package:flutter/material.dart';
// // import 'package:provider/provider.dart';
// // import 'package:video_pool/video_pool.dart';
// // import '../profile_page/profile_page.dart';
// // import '../paid_features_page/video_ads_page.dart';
// // import '../paid_features_page/link_page.dart';
// // import '../../widgets/widget_lain/video_controll.dart';
// // import '../../widgets/widget_lain/widget_profile.dart';
// // import '../../widgets/widget_lain/verfy.dart';
// // import '../../widgets/button/btn_right.dart';
// // import '../../widgets/widget_lain/comment_sheet.dart';
// // import '../../widgets/button/btn_follow.dart';
// // import '../../widgets/text/text_marketing.dart';
// // import '../../../routes.dart';
// // import '../../../services/video/video_playback_resolver.dart';
// // import '../../../services/user/user_service.dart';
// // import '../../../services/cek_login/auth_navigation.dart';
// // import '../../../services/follow/follow_service.dart';
// // import '../../../services/user/profile_session.dart';
// // import '../../../services/video/get_video_service.dart' show VideoModel;
// // import '../../../services/video/like_service.dart';
// // import '../../../services/video/my_videos_session.dart';
// // import '../../../services/video/visitor_videos_session.dart';
// // import '../../../services/comments/comments_session.dart';
// // import '../../../state/explore_provider.dart';
// // import '../../../state/video_feed_provider.dart';
// // import 'dart:async';

// // class VideoPage extends StatefulWidget {
// //   const VideoPage({super.key});

// //   @override
// //   State<VideoPage> createState() => _VideoState();
// // }

// // class _VideoState extends State<VideoPage> {
// //   final PageController _verticalController = PageController();
// //   List<Map<String, dynamic>> videoUrls = [];
// //   List<VideoSource> videoSources = [];
// //   late ProfileSource source;
// //   late String fromPage;
// //   bool isCommentOpen = false;
// //   bool isInit = false;
// //   bool _isResolving = false;
// //   int _selectedIndex = 0;
// //   int currentIndex = 0;
// //   final Map<int, bool> _likeOverrides = {};
// //   final Map<int, int> _likeCountOverrides = {};
// //   final Set<int> _pendingLike = {};
// //   final Map<int, int> _commentCountOverrides = {};
// //   final _resolver = VideoPlaybackResolver();
// //   StreamSubscription<String>? _downloadWatchSub;
// //   final _userService = UserService();
// //   final _likeService = LikeService();
// //   String? _currentUserId;
// //   bool _userIdLoaded = false;
// //   final _followService = FollowService();
// //   final Map<String, bool> _followOverrides = {};
// //   final Set<String> _pendingFollow = {};
// //   final Map<String, int> _followerCountOverrides = {};

// //   VideoModel? _feedVideoOf(VideoFeedProvider provider, Map<String, dynamic> item) {
// //     final id = item['id']?.toString() ?? '';
// //     if (id.isEmpty) return null;
// //     for (final v in provider.videos) {
// //       if (v.id.toString() == id) return v;
// //     }
// //     return null;
// //   }

// //   bool _isLiked(int index, VideoFeedProvider provider) {
// //     if (index < 0 || index >= videoUrls.length) return false;
// //     final item = videoUrls[index];
// //     final video = _feedVideoOf(provider, item);
// //     if (video != null) return provider.isLiked(video);
// //     return _likeOverrides[index] ?? _toBool(item['isLiked']);
// //   }

// //   int _getLikeCount(int index, VideoFeedProvider provider) {
// //     if (index < 0 || index >= videoUrls.length) return 0;
// //     final item = videoUrls[index];
// //     final video = _feedVideoOf(provider, item);
// //     if (video != null) return provider.likeCount(video);
// //     return _likeCountOverrides[index] ?? _toInt(item['like']);
// //   }

// //   int _getCommentCount(int index, VideoFeedProvider provider) {
// //     if (index < 0 || index >= videoUrls.length) return 0;
// //     final item = videoUrls[index];
// //     final video = _feedVideoOf(provider, item);
// //     if (video != null) return provider.commentCount(video);
// //     return _commentCountOverrides[index] ?? _toInt(item['comment']);
// //   }

// //   int _resolveInitialCommentCount(int index, VideoFeedProvider provider) {
// //     if (index < 0 || index >= videoUrls.length) return 0;
// //     final item = videoUrls[index];
// //     final feedVideo = _feedVideoOf(provider, item);
// //     if (feedVideo != null) return provider.commentCount(feedVideo);
// //     final override = _commentCountOverrides[index];
// //     if (override != null) return override;
// //     final videoId = item['id']?.toString() ?? '';
// //     if (videoId.isNotEmpty) {
// //       final cached = CommentsSession.instance.get(videoId);
// //       if (cached != null) return cached.totalComments;
// //     }
// //     return _toInt(item['comment']);
// //   }

// //   Future<void> _handleLike(int index) async {
// //     if (index < 0 || index >= videoUrls.length) return;
// //     if (_pendingLike.contains(index)) return;
// //     final allowed = await AuthNavigation.requireLogin(context);
// //     if (!allowed || !mounted) return;
// //     if (index >= videoUrls.length) return;
// //     final provider = context.read<VideoFeedProvider>();
// //     final messenger = ScaffoldMessenger.of(context);
// //     final item = videoUrls[index];
// //     final video = _feedVideoOf(provider, item);
// //     if (video != null) {
// //       _pendingLike.add(index);
// //       try {
// //         final error = await provider.toggleLike(video);
// //         if (error != null) {
// //           messenger.showSnackBar(SnackBar(content: Text(error)));
// //         }
// //       } finally {
// //         _pendingLike.remove(index);
// //       }
// //       return;
// //     }
// //     final videoId = item['id']?.toString() ?? '';
// //     if (videoId.isEmpty) return;
// //     final ownerId = _ownerIdOf(item);
// //     final oldLiked = _likeOverrides[index] ?? _toBool(item['isLiked']);
// //     final oldCount = _likeCountOverrides[index] ?? _toInt(item['like']);
// //     _pendingLike.add(index);
// //     setState(() {
// //       _likeOverrides[index] = !oldLiked;
// //       _likeCountOverrides[index] = !oldLiked
// //           ? oldCount + 1
// //           : (oldCount > 0 ? oldCount - 1 : 0);
// //     });
// //     bool success = false;
// //     try {
// //       if (oldLiked) {
// //         await _likeService.unlike(videoId);
// //       } else {
// //         await _likeService.like(videoId);
// //       }
// //       success = true;
// //     } catch (e) {
// //       debugPrint('[VideoPage] LIKE ERROR (fallback): $e');
// //     } finally {
// //       _pendingLike.remove(index);
// //     }
// //     if (!mounted) return;
// //     if (!success) {
// //       setState(() {
// //         _likeOverrides[index] = oldLiked;
// //         _likeCountOverrides[index] = oldCount;
// //       });
// //       messenger.showSnackBar(
// //         const SnackBar(
// //           content: Text('Gagal memproses. Periksa koneksi Anda.'),
// //         ),
// //       );
// //       return;
// //     }

// //     final newLiked = !oldLiked;
// //     final newCount = newLiked ? oldCount + 1 : (oldCount > 0 ? oldCount - 1 : 0);

// //     VisitorVideosSession.instance.applyLike(
// //       ownerId: ownerId,
// //       videoId: videoId,
// //       isLiked: newLiked,
// //       likeCount: newCount,
// //     );

// //     MyVideosSession.instance.applyLike(
// //       videoId: videoId,
// //       isLiked: newLiked,
// //       likeCount: newCount,
// //       videoData: newLiked ? item : null,
// //     );
// //   }

// //   int _toInt(dynamic v) {
// //     if (v is int) return v;
// //     if (v is num) return v.toInt();
// //     return int.tryParse(v?.toString() ?? '') ?? 0;
// //   }

// //   bool _toBool(dynamic v) {
// //     if (v is bool) return v;
// //     if (v is num) return v != 0;
// //     if (v is String) {
// //       final s = v.trim().toLowerCase();
// //       return s == 'true' || s == '1';
// //     }
// //     return false;
// //   }

// //   Map<String, dynamic> _ownerOf(Map<String, dynamic> item) {
// //     final o = item['owner'];
// //     return o is Map ? Map<String, dynamic>.from(o) : <String, dynamic>{};
// //   }

// //   String _ownerIdOf(Map<String, dynamic> item) {
// //     final owner = _ownerOf(item);
// //     final id = owner['id']?.toString() ?? item['ownerId']?.toString() ?? '';
// //     return id.trim();
// //   }

// //   bool _isOwnVideo(Map<String, dynamic> item) {
// //     final me = _currentUserId?.trim() ?? '';
// //     final ownerId = _ownerIdOf(item);
// //     if (me.isEmpty || ownerId.isEmpty) return false;
// //     return me == ownerId;
// //   }

// //   int _ownerFollowerCount(Map<String, dynamic> item) {
// //     final ownerId = _ownerIdOf(item);
// //     final override = _followerCountOverrides[ownerId];
// //     if (override != null) return override;
// //     final owner = _ownerOf(item);
// //     return _toInt(owner['followerCount'] ?? item['followerCount']);
// //   }

// //   bool _hasFollowers(Map<String, dynamic> item) => _ownerFollowerCount(item) >= 1;

// //   Future<void> _loadCurrentUserId() async {
// //     String? id;
// //     try {
// //       id = await _userService.getUserId();
// //     } catch (e) {
// //       debugPrint('[VideoPage] gagal ambil user id: $e');
// //     }
// //     if (!mounted) return;
// //     setState(() {
// //       _currentUserId = id;
// //       _userIdLoaded = true;
// //     });
// //     debugPrint('[VideoPage] currentUserId = $_currentUserId');
// //   }

// //   bool _isFollowed(Map<String, dynamic> item) {
// //     final owner = _ownerOf(item);
// //     final ownerId = _ownerIdOf(item);
// //     final apiFollowed = _toBool(owner['isFollowed']) ||
// //         _toBool(item['isFollowed']) ||
// //         _toBool(owner['isFollowing']) ||
// //         _toBool(item['isFollowing']) ||
// //         _toBool(owner['is_followed']) ||
// //         _toBool(item['is_followed']);
// //     final override = _followOverrides[ownerId];
// //     final result = override ?? apiFollowed;
// //     if (ownerId.isEmpty) return apiFollowed;
// //     return result;
// //   }

// //   Future<void> _handleFollow(Map<String, dynamic> item) async {
// //     final ownerId = _ownerIdOf(item);
// //     if (ownerId.isEmpty) return;
// //     if (_isOwnVideo(item)) return;
// //     if (_pendingFollow.contains(ownerId)) return;
// //     final allowed = await AuthNavigation.requireLogin(context);
// //     if (!allowed || !mounted) return;
// //     final messenger = ScaffoldMessenger.of(context);
// //     final baseCount = _ownerFollowerCount(item);
// //     setState(() {
// //       _pendingFollow.add(ownerId);
// //       _followOverrides[ownerId] = true;
// //       _followerCountOverrides[ownerId] = baseCount + 1;
// //     });
// //     context.read<ExploreProvider>().setFollowState(ownerId, true);
// //     bool success = false;
// //     try {
// //       await _followService.follow(ownerId).timeout(const Duration(seconds: 25));
// //       success = true;
// //     } catch (e) {
// //       debugPrint('[VideoPage] FOLLOW ERROR: $e');
// //     }
// //     if (success) {
// //       ProfileSession.instance.adjustFollowingCount(1);
// //     }
// //     if (!mounted) return;
// //     setState(() {
// //       _pendingFollow.remove(ownerId);
// //       if (!success) {
// //         _followOverrides[ownerId] = false;
// //         _followerCountOverrides[ownerId] = baseCount;
// //       }
// //     });
// //     if (!success) {
// //       context.read<ExploreProvider>().setFollowState(ownerId, false);
// //       messenger.showSnackBar(
// //         const SnackBar(
// //           content: Text('Gagal mengikuti. Periksa koneksi Anda.'),
// //         ),
// //       );
// //     }
// //   }

// //   Future<void> _openOwnerProfile(Map<String, dynamic> item) async {
// //     if (_isOwnVideo(item)) return;
// //     final owner = _ownerOf(item);
// //     final ownerId = _ownerIdOf(item);
// //     if (ownerId.isEmpty) return;
// //     final allowed = await AuthNavigation.requireLogin(context);
// //     if (!allowed || !mounted) return;
// //     final wasFollowed = _isFollowed(item);
// //     final baseFollowers = _ownerFollowerCount(item);
// //     final rawLinks = owner['links'];
// //     final links = rawLinks is List
// //         ? rawLinks.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList()
// //         : <String>[];
// //     final visitorData = VisitorProfileData(
// //       userId: ownerId,
// //       username: owner['username']?.toString() ?? '',
// //       photoUrl: owner['photoUrl']?.toString() ?? '',
// //       followerCount: baseFollowers.toString(),
// //       followingCount: _toInt(owner['followingCount']).toString(),
// //       bio: owner['bio']?.toString() ?? '',
// //       links: links,
// //       isFollowed: wasFollowed,
// //     );
// //     await Navigator.pushNamed(
// //       context,
// //       AppRoutes.profilePage,
// //       arguments: ProfilePageArgs(
// //         source: ProfileSource.home,
// //         visitorData: visitorData,
// //       ),
// //     );
// //     if (!mounted) return;
// //     final updated = context.read<VideoFeedProvider>().followOverrides[ownerId];
// //     if (updated != null && updated != wasFollowed) {
// //       final next = baseFollowers + (updated ? 1 : -1);
// //       setState(() {
// //         _followOverrides[ownerId] = updated;
// //         _followerCountOverrides[ownerId] = next < 0 ? 0 : next;
// //       });
// //       context.read<ExploreProvider>().setFollowState(ownerId, updated);
// //     }
// //   }

// //   Widget _buildOwnerAvatar(Map<String, dynamic> item) {
// //     final ownerPhoto = _ownerOf(item)['photoUrl']?.toString() ?? '';
// //     return Stack(
// //       children: [
// //         WidgetProfile(
// //           imageUrl: ownerPhoto,
// //           size: 37,
// //         ),
// //         if (_hasFollowers(item))
// //           Transform.translate(
// //             offset: const Offset(8.5, 23),
// //             child: const Verfy(icon: Icons.verified_rounded),
// //           ),
// //       ],
// //     );
// //   }

// //   double _aspectOf(Map<String, dynamic> item) {
// //     final r = item['aspectRatio'];
// //     if (r is num && r > 0) return r.toDouble();
// //     final w = _toInt(item['width']);
// //     final h = _toInt(item['height']);
// //     if (w > 0 && h > 0) return w / h;
// //     return 9 / 16;
// //   }

// //   void _onItemTap(int index) {
// //     setState(() => _selectedIndex = index);
// //     _verticalController.animateToPage(
// //       index,
// //       duration: const Duration(milliseconds: 300),
// //       curve: Curves.easeInOut,
// //     );
// //   }

// //   @override
// //   void didChangeDependencies() {
// //     super.didChangeDependencies();
// //     if (!isInit) {
// //       final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
// //       videoUrls = (args['videos'] as List).map((item) => Map<String, dynamic>.from(item)).toList();
// //       final rawIndex = args['initialIndex'];
// //       currentIndex = (rawIndex is int && rawIndex >= 0 && rawIndex < videoUrls.length)
// //           ? rawIndex
// //           : 0;
// //       source = args['source'] ?? ProfileSource.main;
// //       fromPage = args['fromPage'] ?? '';
// //       isInit = true;
// //       _syncFollowFromProvider();
// //       _loadCurrentUserId();
// //       _resolveAllSources();
// //       _watchDownloadForCurrentIndex();
// //     }
// //   }

// //   void _syncFollowFromProvider() {
// //     final provider = context.read<ExploreProvider>();
// //     for (final item in videoUrls) {
// //       final ownerId = _ownerIdOf(item);
// //       if (ownerId.isEmpty) continue;
// //       final matches = provider.videos.where((v) => v.owner.id == ownerId);
// //       if (matches.isEmpty) continue;
// //       final followed = provider.isFollowed(matches.first);
// //       _followOverrides[ownerId] = followed;
// //       final owner = _ownerOf(item);
// //       owner['isFollowed'] = followed;
// //       item['owner'] = owner;
// //       item['isFollowed'] = followed;
// //     }
// //   }

// //   Future<void> _resolveAllSources() async {
// //     setState(() => _isResolving = true);
// //     final sources = List<VideoSource>.filled(
// //       videoUrls.length,
// //       const VideoSource(url: '', type: VideoSourceType.network),
// //       growable: false,
// //     );
// //     for (var i = 0; i < videoUrls.length; i++) {
// //       final item = videoUrls[i];
// //       final url = item['video']?.toString() ?? '';
// //       if ((i - currentIndex).abs() <= 1) {
// //         final ready = await _resolver.waitUntilReady(
// //           url,
// //           timeout: const Duration(seconds: 15),
// //           onProgress: (p) {
// //             debugPrint('[VideoPage] Download video $i: ${(p * 100).toStringAsFixed(1)}%');
// //           },
// //         );
// //         if (ready != null) {
// //           sources[i] = VideoSource(
// //             url: ready,
// //             type: VideoSourceType.file,
// //             thumbnailUrl: item['thumbnail']?.toString(),
// //           );
// //           continue;
// //         }
// //       }
// //       sources[i] = await _resolver.resolve(item);
// //     }
// //     if (!mounted) return;
// //     setState(() {
// //       videoSources = sources;
// //       _isResolving = false;
// //     });
// //   }

// //   void _watchDownloadForCurrentIndex() {
// //     _downloadWatchSub?.cancel();
// //     if (currentIndex < 0 || currentIndex >= videoUrls.length) return;
// //     final url = videoUrls[currentIndex]['video']?.toString() ?? '';
// //     if (url.isEmpty) return;
// //     _downloadWatchSub = _resolver.watchDownload(url).listen((localPath) {
// //       if (!mounted) return;
// //       if (currentIndex < 0 || currentIndex >= videoSources.length) return;
// //       if (videoSources[currentIndex].type == VideoSourceType.file) return;
// //       setState(() {
// //         videoSources[currentIndex] = VideoSource(
// //           url: localPath,
// //           type: VideoSourceType.file,
// //           thumbnailUrl: videoUrls[currentIndex]['thumbnail']?.toString(),
// //         );
// //       });
// //     });
// //   }

// //   @override
// //   void dispose() {
// //     _downloadWatchSub?.cancel();
// //     _verticalController.dispose();
// //     super.dispose();
// //   }

// //   Future<void> openComments() async {
// //     setState(() => isCommentOpen = true);
// //     final item = videoUrls[currentIndex];
// //     final videoId = item['id']?.toString() ?? '';
// //     if (videoId.isEmpty) {
// //       setState(() => isCommentOpen = false);
// //       return;
// //     }
// //     final owner = _ownerOf(item);
// //     final ownerPhoto = owner['photoUrl']?.toString() ?? '';
// //     final ownerName = owner['username']?.toString() ?? '';
// //     final desc = item['description']?.toString() ?? '';
// //     final commentIndex = currentIndex;
// //     final provider = context.read<VideoFeedProvider>();
// //     final initialCount = _resolveInitialCommentCount(commentIndex, provider);
// //     final feedVideo = _feedVideoOf(provider, item);
// //     try {
// //       await CommentSheet.show(
// //         context,
// //         videoId: videoId,
// //         initialCommentCount: initialCount,
// //         imageUrl: ownerPhoto,
// //         userName: ownerName,
// //         comentar: desc,
// //         icon: Icons.arrow_upward,
// //         onPressed: () => debugPrint("Kirim komentar"),
// //         onReplayButton: (index) => debugPrint("Reply komentar ke $index"),
// //         onLikeButton: (index, isLiked) => debugPrint("Komentar $index like status: $isLiked"),
// //         onCommentCountChanged: (delta) {
// //           if (!mounted) return;
// //           setState(() {
// //             final base = _getCommentCount(commentIndex, provider);
// //             _commentCountOverrides[commentIndex] = (base + delta).clamp(0, 1 << 31);
// //             final rawBase = _toInt(videoUrls[commentIndex]['comment']);
// //             final rawNext = rawBase + delta;
// //             videoUrls[commentIndex]['comment'] = rawNext < 0 ? 0 : rawNext;
// //           });
// //           if (feedVideo != null) {
// //             provider.incrementCommentCount(feedVideo.id, delta);
// //           }
// //         },
// //       );
// //     } finally {
// //       if (mounted) setState(() => isCommentOpen = false);
// //     }
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     if (!isInit || _isResolving || !_userIdLoaded) {
// //       return const Scaffold(
// //         backgroundColor: Colors.black,
// //         body: Center(
// //           child: Column(
// //             mainAxisSize: MainAxisSize.min,
// //             children: [
// //               CircularProgressIndicator(),
// //               SizedBox(height: 16),
// //               Text('Menyiapkan video...', style: TextStyle(color: Colors.white70)),
// //             ],
// //           ),
// //         ),
// //       );
// //     }

// //     return PopScope(
// //       canPop: _selectedIndex == 0,
// //       onPopInvokedWithResult: (didPop, result) {
// //         if (_selectedIndex == 1) _onItemTap(0);
// //         if (_selectedIndex == 2) _onItemTap(1);
// //       },
// //       child: SafeArea(
// //         child: Scaffold(
// //           backgroundColor: Colors.black,
// //           body: PageView(
// //             controller: _verticalController,
// //             physics: const NeverScrollableScrollPhysics(),
// //             children: [
// //               VideoPlayerWidget(
// //                 sources: videoSources,
// //                 videoIds: videoUrls.map((v) => v['id']?.toString() ?? v['video']?.toString() ?? '').toList(),
// //                 initialIndex: currentIndex,
// //                 onIndexChanged: (index) {
// //                   setState(() => currentIndex = index);
// //                   _watchDownloadForCurrentIndex();
// //                 },
// //                 itemBuilder: (context, index, source) {
// //                   if (index < 0 || index >= videoUrls.length) {
// //                     return const SizedBox.shrink();
// //                   }
// //                   final item = videoUrls[index];
// //                   final owner = _ownerOf(item);
// //                   final ownerPhoto = owner['photoUrl']?.toString() ?? '';
// //                   final ownerName = owner['username']?.toString() ?? '';
// //                   final isFollowed = _isFollowed(item);
// //                   final desc = item['description']?.toString() ?? '';
// //                   final tags = (item['tags'] as List?)?.map((e) => '#$e').join(' ') ?? '';
// //                   final bool hideGesturBtn = source == ProfileSource.main && fromPage == 'myVideo';
// //                   final bool promoBtn = fromPage == 'myVideo';
// //                   final bool navigator = fromPage == 'viewProfile';
// //                   final bool isOwnVideo = _isOwnVideo(item);

// //                   return AspectRatio(
// //                     aspectRatio: _aspectOf(item),
// //                     child: Stack(
// //                       fit: StackFit.expand,
// //                       children: [
// //                         Padding(
// //                           padding: const EdgeInsets.only(top: 30),
// //                           child: VideoCard(index: index, source: source),
// //                         ),
// //                         if (!isCommentOpen)
// //                           Align(
// //                             alignment: const Alignment(0.96, 0.83),
// //                             child: Column(
// //                               mainAxisSize: MainAxisSize.min,
// //                               children: [
// //                                 if (!hideGesturBtn)
// //                                   if (isOwnVideo)
// //                                     _buildOwnerAvatar(item)
// //                                   else
// //                                     GestureDetector(
// //                                       onTap: () => navigator
// //                                           ? Navigator.pop(context)
// //                                           : _openOwnerProfile(item),
// //                                       child: _buildOwnerAvatar(item),
// //                                     ),
// //                                 const SizedBox(height: 20),
// //                                 Consumer<VideoFeedProvider>(
// //                                   builder: (context, provider, _) => BtnRight(
// //                                     isLiked: _isLiked(index, provider),
// //                                     likeCount: _getLikeCount(index, provider),
// //                                     onLike: () => _handleLike(index),
// //                                     commentCount: _getCommentCount(index, provider),
// //                                     onComments: openComments,
// //                                     chatCount: _toInt(item['chat']),
// //                                     onChat: () => Navigator.pushNamed(
// //                                       context,
// //                                       AppRoutes.chattingPage,
// //                                       arguments: {
// //                                         "isGroup": false,
// //                                         "title": ownerName,
// //                                         "subtitle": "Online",
// //                                         "image": ownerPhoto,
// //                                       },
// //                                     ),
// //                                     shareCount: _toInt(item['share']),
// //                                     onShare: () {},
// //                                   ),
// //                                 ),
// //                                 const SizedBox(height: 10),
// //                                 if (promoBtn)
// //                                   BtnFollow(
// //                                     type: true,
// //                                     onAdsPress: () => _onItemTap(1),
// //                                   ),
// //                                 if (!promoBtn && !isOwnVideo && !isFollowed)
// //                                   BtnFollow(
// //                                     type: false,
// //                                     onPressed: () => _handleFollow(item),
// //                                   ),
// //                               ],
// //                             ),
// //                           ),
// //                         if (!isCommentOpen)
// //                           Align(
// //                             alignment: Alignment.bottomLeft,
// //                             child: Padding(
// //                               padding: const EdgeInsets.only(bottom: 25),
// //                               child: TextMarketing(
// //                                 text: tags.isEmpty ? desc : '$desc\n$tags',
// //                               ),
// //                             ),
// //                           ),
// //                       ],
// //                     ),
// //                   );
// //                 },
// //               ),
// //               VideoAdsPage(
// //                 onPressed: () => _onItemTap(0),
// //                 onDailyTap: () => _onItemTap(2),
// //                 onWeeklyTap: () => _onItemTap(2),
// //               ),
// //               LinkPage(
// //                 onPressed: () => _onItemTap(1),
// //               ),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }









// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:video_pool/video_pool.dart';
// import '../profile_page/profile_page.dart';
// import '../paid_features_page/video_ads_page.dart';
// import '../paid_features_page/link_page.dart';
// import '../../widgets/widget_lain/video_controll.dart';
// import '../../widgets/widget_lain/widget_profile.dart';
// import '../../widgets/widget_lain/verfy.dart';
// import '../../widgets/button/btn_right.dart';
// import '../../widgets/widget_lain/comment_sheet.dart';
// import '../../widgets/button/btn_follow.dart';
// import '../../widgets/text/text_marketing.dart';
// import '../../../routes.dart';
// import '../../../services/video/video_playback_resolver.dart';
// import '../../../services/user/user_service.dart';
// import '../../../services/cek_login/auth_navigation.dart';
// import '../../../services/follow/follow_service.dart';
// import '../../../services/user/profile_session.dart';
// import '../../../services/video/get_video_service.dart' show VideoModel;
// import '../../../services/video/like_service.dart';
// import '../../../services/video/share_helper.dart';
// import '../../../services/video/my_videos_session.dart';
// import '../../../services/video/visitor_videos_session.dart';
// import '../../../services/comments/comments_session.dart';
// import '../../../state/explore_provider.dart';
// import '../../../state/video_feed_provider.dart';
// import 'dart:async';

// class VideoPage extends StatefulWidget {
//   const VideoPage({super.key});

//   @override
//   State<VideoPage> createState() => _VideoState();
// }

// class _VideoState extends State<VideoPage> {
//   final PageController _verticalController = PageController();
//   List<Map<String, dynamic>> videoUrls = [];
//   List<VideoSource> videoSources = [];
//   late ProfileSource source;
//   late String fromPage;
//   bool isCommentOpen = false;
//   bool isInit = false;
//   bool _isResolving = false;
//   int _selectedIndex = 0;
//   int currentIndex = 0;
//   final Map<int, bool> _likeOverrides = {};
//   final Map<int, int> _likeCountOverrides = {};
//   final Set<int> _pendingLike = {};
//   final Map<int, int> _commentCountOverrides = {};
//   final _resolver = VideoPlaybackResolver();
//   StreamSubscription<String>? _downloadWatchSub;
//   final _userService = UserService();
//   final _likeService = LikeService();
//   String? _currentUserId;
//   bool _userIdLoaded = false;
//   final _followService = FollowService();
//   final Map<String, bool> _followOverrides = {};
//   final Set<String> _pendingFollow = {};
//   final Map<String, int> _followerCountOverrides = {};

//   VideoModel? _feedVideoOf(VideoFeedProvider provider, Map<String, dynamic> item) {
//     final id = item['id']?.toString() ?? '';
//     if (id.isEmpty) return null;
//     for (final v in provider.videos) {
//       if (v.id.toString() == id) return v;
//     }
//     return null;
//   }

//   bool _isLiked(int index, VideoFeedProvider provider) {
//     if (index < 0 || index >= videoUrls.length) return false;
//     final item = videoUrls[index];
//     final video = _feedVideoOf(provider, item);
//     if (video != null) return provider.isLiked(video);
//     return _likeOverrides[index] ?? _toBool(item['isLiked']);
//   }

//   int _getLikeCount(int index, VideoFeedProvider provider) {
//     if (index < 0 || index >= videoUrls.length) return 0;
//     final item = videoUrls[index];
//     final video = _feedVideoOf(provider, item);
//     if (video != null) return provider.likeCount(video);
//     return _likeCountOverrides[index] ?? _toInt(item['like']);
//   }

//   int _getCommentCount(int index, VideoFeedProvider provider) {
//     if (index < 0 || index >= videoUrls.length) return 0;
//     final item = videoUrls[index];
//     final video = _feedVideoOf(provider, item);
//     if (video != null) return provider.commentCount(video);
//     return _commentCountOverrides[index] ?? _toInt(item['comment']);
//   }

//   int _resolveInitialCommentCount(int index, VideoFeedProvider provider) {
//     if (index < 0 || index >= videoUrls.length) return 0;
//     final item = videoUrls[index];
//     final feedVideo = _feedVideoOf(provider, item);
//     if (feedVideo != null) return provider.commentCount(feedVideo);
//     final override = _commentCountOverrides[index];
//     if (override != null) return override;
//     final videoId = item['id']?.toString() ?? '';
//     if (videoId.isNotEmpty) {
//       final cached = CommentsSession.instance.get(videoId);
//       if (cached != null) return cached.totalComments;
//     }
//     return _toInt(item['comment']);
//   }

//   Future<void> _handleLike(int index) async {
//     if (index < 0 || index >= videoUrls.length) return;
//     if (_pendingLike.contains(index)) return;
//     final allowed = await AuthNavigation.requireLogin(context);
//     if (!allowed || !mounted) return;
//     if (index >= videoUrls.length) return;
//     final provider = context.read<VideoFeedProvider>();
//     final messenger = ScaffoldMessenger.of(context);
//     final item = videoUrls[index];
//     final video = _feedVideoOf(provider, item);
//     if (video != null) {
//       _pendingLike.add(index);
//       try {
//         final error = await provider.toggleLike(video);
//         if (error != null) {
//           messenger.showSnackBar(SnackBar(content: Text(error)));
//         }
//       } finally {
//         _pendingLike.remove(index);
//       }
//       return;
//     }
//     final videoId = item['id']?.toString() ?? '';
//     if (videoId.isEmpty) return;
//     final ownerId = _ownerIdOf(item);
//     final oldLiked = _likeOverrides[index] ?? _toBool(item['isLiked']);
//     final oldCount = _likeCountOverrides[index] ?? _toInt(item['like']);
//     _pendingLike.add(index);
//     setState(() {
//       _likeOverrides[index] = !oldLiked;
//       _likeCountOverrides[index] = !oldLiked
//           ? oldCount + 1
//           : (oldCount > 0 ? oldCount - 1 : 0);
//     });
//     bool success = false;
//     try {
//       if (oldLiked) {
//         await _likeService.unlike(videoId);
//       } else {
//         await _likeService.like(videoId);
//       }
//       success = true;
//     } catch (e) {
//       debugPrint('[VideoPage] LIKE ERROR (fallback): $e');
//     } finally {
//       _pendingLike.remove(index);
//     }
//     if (!mounted) return;
//     if (!success) {
//       setState(() {
//         _likeOverrides[index] = oldLiked;
//         _likeCountOverrides[index] = oldCount;
//       });
//       messenger.showSnackBar(
//         const SnackBar(
//           content: Text('Gagal memproses. Periksa koneksi Anda.'),
//         ),
//       );
//       return;
//     }

//     final newLiked = !oldLiked;
//     final newCount = newLiked ? oldCount + 1 : (oldCount > 0 ? oldCount - 1 : 0);

//     VisitorVideosSession.instance.applyLike(
//       ownerId: ownerId,
//       videoId: videoId,
//       isLiked: newLiked,
//       likeCount: newCount,
//     );

//     MyVideosSession.instance.applyLike(
//       videoId: videoId,
//       isLiked: newLiked,
//       likeCount: newCount,
//       videoData: newLiked ? item : null,
//     );
//   }

//   int _toInt(dynamic v) {
//     if (v is int) return v;
//     if (v is num) return v.toInt();
//     return int.tryParse(v?.toString() ?? '') ?? 0;
//   }

//   bool _toBool(dynamic v) {
//     if (v is bool) return v;
//     if (v is num) return v != 0;
//     if (v is String) {
//       final s = v.trim().toLowerCase();
//       return s == 'true' || s == '1';
//     }
//     return false;
//   }

//   Map<String, dynamic> _ownerOf(Map<String, dynamic> item) {
//     final o = item['owner'];
//     return o is Map ? Map<String, dynamic>.from(o) : <String, dynamic>{};
//   }

//   String _ownerIdOf(Map<String, dynamic> item) {
//     final owner = _ownerOf(item);
//     final id = owner['id']?.toString() ?? item['ownerId']?.toString() ?? '';
//     return id.trim();
//   }

//   bool _isOwnVideo(Map<String, dynamic> item) {
//     final me = _currentUserId?.trim() ?? '';
//     final ownerId = _ownerIdOf(item);
//     if (me.isEmpty || ownerId.isEmpty) return false;
//     return me == ownerId;
//   }

//   int _ownerFollowerCount(Map<String, dynamic> item) {
//     final ownerId = _ownerIdOf(item);
//     final override = _followerCountOverrides[ownerId];
//     if (override != null) return override;
//     final owner = _ownerOf(item);
//     return _toInt(owner['followerCount'] ?? item['followerCount']);
//   }

//   bool _hasFollowers(Map<String, dynamic> item) =>
//       _ownerFollowerCount(item) >= 1;

//   Future<void> _loadCurrentUserId() async {
//     String? id;
//     try {
//       id = await _userService.getUserId();
//     } catch (e) {
//       debugPrint('[VideoPage] gagal ambil user id: $e');
//     }
//     if (!mounted) return;
//     setState(() {
//       _currentUserId = id;
//       _userIdLoaded = true;
//     });
//     debugPrint('[VideoPage] currentUserId = $_currentUserId');
//   }

//   bool _isFollowed(Map<String, dynamic> item) {
//     final owner = _ownerOf(item);
//     final ownerId = _ownerIdOf(item);
//     final apiFollowed = _toBool(owner['isFollowed']) ||
//         _toBool(item['isFollowed']) ||
//         _toBool(owner['isFollowing']) ||
//         _toBool(item['isFollowing']) ||
//         _toBool(owner['is_followed']) ||
//         _toBool(item['is_followed']);
//     final override = _followOverrides[ownerId];
//     final result = override ?? apiFollowed;
//     if (ownerId.isEmpty) return apiFollowed;
//     return result;
//   }

//   Future<void> _handleFollow(Map<String, dynamic> item) async {
//     final ownerId = _ownerIdOf(item);
//     if (ownerId.isEmpty) return;
//     if (_isOwnVideo(item)) return;
//     if (_pendingFollow.contains(ownerId)) return;
//     final allowed = await AuthNavigation.requireLogin(context);
//     if (!allowed || !mounted) return;
//     final messenger = ScaffoldMessenger.of(context);
//     final baseCount = _ownerFollowerCount(item);
//     setState(() {
//       _pendingFollow.add(ownerId);
//       _followOverrides[ownerId] = true;
//       _followerCountOverrides[ownerId] = baseCount + 1;
//     });
//     context.read<ExploreProvider>().setFollowState(ownerId, true);
//     bool success = false;
//     try {
//       await _followService.follow(ownerId).timeout(const Duration(seconds: 25));
//       success = true;
//     } catch (e) {
//       debugPrint('[VideoPage] FOLLOW ERROR: $e');
//     }
//     if (success) {
//       ProfileSession.instance.adjustFollowingCount(1);
//     }
//     if (!mounted) return;
//     setState(() {
//       _pendingFollow.remove(ownerId);
//       if (!success) {
//         _followOverrides[ownerId] = false;
//         _followerCountOverrides[ownerId] = baseCount;
//       }
//     });
//     if (!success) {
//       context.read<ExploreProvider>().setFollowState(ownerId, false);
//       messenger.showSnackBar(
//         const SnackBar(
//           content: Text('Gagal mengikuti. Periksa koneksi Anda.'),
//         ),
//       );
//     }
//   }

//   Future<void> _openOwnerProfile(Map<String, dynamic> item) async {
//     if (_isOwnVideo(item)) return;
//     final owner = _ownerOf(item);
//     final ownerId = _ownerIdOf(item);
//     if (ownerId.isEmpty) return;
//     final allowed = await AuthNavigation.requireLogin(context);
//     if (!allowed || !mounted) return;
//     final wasFollowed = _isFollowed(item);
//     final baseFollowers = _ownerFollowerCount(item);
//     final rawLinks = owner['links'];
//     final links = rawLinks is List
//         ? rawLinks
//             .map((e) => e.toString().trim())
//             .where((e) => e.isNotEmpty)
//             .toList()
//         : <String>[];
//     final visitorData = VisitorProfileData(
//       userId: ownerId,
//       username: owner['username']?.toString() ?? '',
//       photoUrl: owner['photoUrl']?.toString() ?? '',
//       followerCount: baseFollowers.toString(),
//       followingCount: _toInt(owner['followingCount']).toString(),
//       bio: owner['bio']?.toString() ?? '',
//       links: links,
//       isFollowed: wasFollowed,
//     );
//     await Navigator.pushNamed(
//       context,
//       AppRoutes.profilePage,
//       arguments: ProfilePageArgs(
//         source: ProfileSource.home,
//         visitorData: visitorData,
//       ),
//     );
//     if (!mounted) return;
//     final updated = context.read<VideoFeedProvider>().followOverrides[ownerId];
//     if (updated != null && updated != wasFollowed) {
//       final next = baseFollowers + (updated ? 1 : -1);
//       setState(() {
//         _followOverrides[ownerId] = updated;
//         _followerCountOverrides[ownerId] = next < 0 ? 0 : next;
//       });
//       context.read<ExploreProvider>().setFollowState(ownerId, updated);
//     }
//   }

//   Widget _buildOwnerAvatar(Map<String, dynamic> item) {
//     final ownerPhoto = _ownerOf(item)['photoUrl']?.toString() ?? '';
//     return Stack(
//       children: [
//         WidgetProfile(
//           imageUrl: ownerPhoto,
//           size: 37,
//         ),
//         if (_hasFollowers(item))
//           Transform.translate(
//             offset: const Offset(8.5, 23),
//             child: const Verfy(icon: Icons.verified_rounded),
//           ),
//       ],
//     );
//   }

//   double _aspectOf(Map<String, dynamic> item) {
//     final r = item['aspectRatio'];
//     if (r is num && r > 0) return r.toDouble();
//     final w = _toInt(item['width']);
//     final h = _toInt(item['height']);
//     if (w > 0 && h > 0) return w / h;
//     return 9 / 16;
//   }

//   void _onItemTap(int index) {
//     setState(() => _selectedIndex = index);
//     _verticalController.animateToPage(
//       index,
//       duration: const Duration(milliseconds: 300),
//       curve: Curves.easeInOut,
//     );
//   }

//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     if (!isInit) {
//       final args =
//           ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
//       videoUrls = (args['videos'] as List)
//           .map((item) => Map<String, dynamic>.from(item))
//           .toList();
//       final rawIndex = args['initialIndex'];
//       currentIndex =
//           (rawIndex is int && rawIndex >= 0 && rawIndex < videoUrls.length)
//               ? rawIndex
//               : 0;
//       source = args['source'] ?? ProfileSource.main;
//       fromPage = args['fromPage'] ?? '';
//       isInit = true;
//       _syncFollowFromProvider();
//       _loadCurrentUserId();
//       _resolveAllSources();
//       _watchDownloadForCurrentIndex();
//     }
//   }

//   void _syncFollowFromProvider() {
//     final provider = context.read<ExploreProvider>();
//     for (final item in videoUrls) {
//       final ownerId = _ownerIdOf(item);
//       if (ownerId.isEmpty) continue;
//       final matches = provider.videos.where((v) => v.owner.id == ownerId);
//       if (matches.isEmpty) continue;
//       final followed = provider.isFollowed(matches.first);
//       _followOverrides[ownerId] = followed;
//       final owner = _ownerOf(item);
//       owner['isFollowed'] = followed;
//       item['owner'] = owner;
//       item['isFollowed'] = followed;
//     }
//   }

//   Future<void> _resolveAllSources() async {
//     setState(() => _isResolving = true);
//     final sources = List<VideoSource>.filled(
//       videoUrls.length,
//       const VideoSource(url: '', type: VideoSourceType.network),
//       growable: false,
//     );
//     for (var i = 0; i < videoUrls.length; i++) {
//       final item = videoUrls[i];
//       final url = item['video']?.toString() ?? '';
//       if ((i - currentIndex).abs() <= 1) {
//         final ready = await _resolver.waitUntilReady(
//           url,
//           timeout: const Duration(seconds: 15),
//           onProgress: (p) {
//             debugPrint(
//                 '[VideoPage] Download video $i: ${(p * 100).toStringAsFixed(1)}%');
//           },
//         );
//         if (ready != null) {
//           sources[i] = VideoSource(
//             url: ready,
//             type: VideoSourceType.file,
//             thumbnailUrl: item['thumbnail']?.toString(),
//           );
//           continue;
//         }
//       }
//       sources[i] = await _resolver.resolve(item);
//     }
//     if (!mounted) return;
//     setState(() {
//       videoSources = sources;
//       _isResolving = false;
//     });
//   }

//   void _watchDownloadForCurrentIndex() {
//     _downloadWatchSub?.cancel();
//     if (currentIndex < 0 || currentIndex >= videoUrls.length) return;
//     final url = videoUrls[currentIndex]['video']?.toString() ?? '';
//     if (url.isEmpty) return;
//     _downloadWatchSub = _resolver.watchDownload(url).listen((localPath) {
//       if (!mounted) return;
//       if (currentIndex < 0 || currentIndex >= videoSources.length) return;
//       if (videoSources[currentIndex].type == VideoSourceType.file) return;
//       setState(() {
//         videoSources[currentIndex] = VideoSource(
//           url: localPath,
//           type: VideoSourceType.file,
//           thumbnailUrl: videoUrls[currentIndex]['thumbnail']?.toString(),
//         );
//       });
//     });
//   }

//   @override
//   void dispose() {
//     _downloadWatchSub?.cancel();
//     _verticalController.dispose();
//     super.dispose();
//   }

//   Future<void> openComments() async {
//     setState(() => isCommentOpen = true);
//     final item = videoUrls[currentIndex];
//     final videoId = item['id']?.toString() ?? '';
//     if (videoId.isEmpty) {
//       setState(() => isCommentOpen = false);
//       return;
//     }
//     final owner = _ownerOf(item);
//     final ownerPhoto = owner['photoUrl']?.toString() ?? '';
//     final ownerName = owner['username']?.toString() ?? '';
//     final desc = item['description']?.toString() ?? '';
//     final commentIndex = currentIndex;
//     final provider = context.read<VideoFeedProvider>();
//     final initialCount = _resolveInitialCommentCount(commentIndex, provider);
//     final feedVideo = _feedVideoOf(provider, item);
//     try {
//       await CommentSheet.show(
//         context,
//         videoId: videoId,
//         initialCommentCount: initialCount,
//         imageUrl: ownerPhoto,
//         userName: ownerName,
//         comentar: desc,
//         icon: Icons.arrow_upward,
//         onPressed: () => debugPrint("Kirim komentar"),
//         onReplayButton: (index) => debugPrint("Reply komentar ke $index"),
//         onLikeButton: (index, isLiked) =>
//             debugPrint("Komentar $index like status: $isLiked"),
//         onCommentCountChanged: (delta) {
//           if (!mounted) return;
//           setState(() {
//             final base = _getCommentCount(commentIndex, provider);
//             _commentCountOverrides[commentIndex] =
//                 (base + delta).clamp(0, 1 << 31);
//             final rawBase = _toInt(videoUrls[commentIndex]['comment']);
//             final rawNext = rawBase + delta;
//             videoUrls[commentIndex]['comment'] = rawNext < 0 ? 0 : rawNext;
//           });
//           if (feedVideo != null) {
//             provider.incrementCommentCount(feedVideo.id, delta);
//           }
//         },
//       );
//     } finally {
//       if (mounted) setState(() => isCommentOpen = false);
//     }
//   }

//   Future<void> _shareVideo(int index) async {
//     if (index < 0 || index >= videoUrls.length) return;
//     final allowed = await AuthNavigation.requireLogin(context);
//     if (!allowed || !mounted) return;
//     if (index >= videoUrls.length) return;

//     final item = videoUrls[index];
//     final videoId = item['id']?.toString() ?? '';
//     if (videoId.isEmpty) return;

//     final owner = _ownerOf(item);
//     await ShareHelper.shareVideo(
//       context,
//       videoId: videoId,
//       ownerUsername: owner['username']?.toString(),
//       description: item['description']?.toString(),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (!isInit || _isResolving || !_userIdLoaded) {
//       return const Scaffold(
//         backgroundColor: Colors.black,
//         body: Center(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               CircularProgressIndicator(),
//               SizedBox(height: 16),
//               Text('Menyiapkan video...',
//                   style: TextStyle(color: Colors.white70)),
//             ],
//           ),
//         ),
//       );
//     }

//     return PopScope(
//       canPop: _selectedIndex == 0,
//       onPopInvokedWithResult: (didPop, result) {
//         if (_selectedIndex == 1) _onItemTap(0);
//         if (_selectedIndex == 2) _onItemTap(1);
//       },
//       child: SafeArea(
//         child: Scaffold(
//           backgroundColor: Colors.black,
//           body: PageView(
//             controller: _verticalController,
//             physics: const NeverScrollableScrollPhysics(),
//             children: [
//               VideoPlayerWidget(
//                 sources: videoSources,
//                 videoIds: videoUrls
//                     .map((v) =>
//                         v['id']?.toString() ?? v['video']?.toString() ?? '')
//                     .toList(),
//                 initialIndex: currentIndex,
//                 onIndexChanged: (index) {
//                   setState(() => currentIndex = index);
//                   _watchDownloadForCurrentIndex();
//                 },
//                 itemBuilder: (context, index, source) {
//                   if (index < 0 || index >= videoUrls.length) {
//                     return const SizedBox.shrink();
//                   }
//                   final item = videoUrls[index];
//                   final owner = _ownerOf(item);
//                   final ownerPhoto = owner['photoUrl']?.toString() ?? '';
//                   final ownerName = owner['username']?.toString() ?? '';
//                   final isFollowed = _isFollowed(item);
//                   final desc = item['description']?.toString() ?? '';
//                   final tags = (item['tags'] as List?)
//                           ?.map((e) => '#$e')
//                           .join(' ') ??
//                       '';
//                   final bool hideGesturBtn =
//                       source == ProfileSource.main && fromPage == 'myVideo';
//                   final bool promoBtn = fromPage == 'myVideo';
//                   final bool navigator = fromPage == 'viewProfile';
//                   final bool isOwnVideo = _isOwnVideo(item);

//                   return AspectRatio(
//                     aspectRatio: _aspectOf(item),
//                     child: Stack(
//                       fit: StackFit.expand,
//                       children: [
//                         Padding(
//                           padding: const EdgeInsets.only(top: 30),
//                           child: VideoCard(index: index, source: source),
//                         ),
//                         if (!isCommentOpen)
//                           Align(
//                             alignment: const Alignment(0.96, 0.83),
//                             child: Column(
//                               mainAxisSize: MainAxisSize.min,
//                               children: [
//                                 if (!hideGesturBtn)
//                                   if (isOwnVideo)
//                                     _buildOwnerAvatar(item)
//                                   else
//                                     GestureDetector(
//                                       onTap: () => navigator
//                                           ? Navigator.pop(context)
//                                           : _openOwnerProfile(item),
//                                       child: _buildOwnerAvatar(item),
//                                     ),
//                                 const SizedBox(height: 20),
//                                 Consumer<VideoFeedProvider>(
//                                   builder: (context, provider, _) => BtnRight(
//                                     isLiked: _isLiked(index, provider),
//                                     likeCount: _getLikeCount(index, provider),
//                                     onLike: () => _handleLike(index),
//                                     commentCount:
//                                         _getCommentCount(index, provider),
//                                     onComments: openComments,
//                                     chatCount: _toInt(item['chat']),
//                                     onChat: () => Navigator.pushNamed(
//                                       context,
//                                       AppRoutes.chattingPage,
//                                       arguments: {
//                                         "isGroup": false,
//                                         "title": ownerName,
//                                         "subtitle": "Online",
//                                         "image": ownerPhoto,
//                                       },
//                                     ),
//                                     shareCount: _toInt(item['share']),
//                                     onShare: () => _shareVideo(index),
//                                   ),
//                                 ),
//                                 const SizedBox(height: 10),
//                                 if (promoBtn)
//                                   BtnFollow(
//                                     type: true,
//                                     onAdsPress: () => _onItemTap(1),
//                                   ),
//                                 if (!promoBtn && !isOwnVideo && !isFollowed)
//                                   BtnFollow(
//                                     type: false,
//                                     onPressed: () => _handleFollow(item),
//                                   ),
//                               ],
//                             ),
//                           ),
//                         if (!isCommentOpen)
//                           Align(
//                             alignment: Alignment.bottomLeft,
//                             child: Padding(
//                               padding: const EdgeInsets.only(bottom: 25),
//                               child: TextMarketing(
//                                 text: tags.isEmpty ? desc : '$desc\n$tags',
//                               ),
//                             ),
//                           ),
//                       ],
//                     ),
//                   );
//                 },
//               ),
//               VideoAdsPage(
//                 onPressed: () => _onItemTap(0),
//                 onDailyTap: () => _onItemTap(2),
//                 onWeeklyTap: () => _onItemTap(2),
//               ),
//               LinkPage(
//                 onPressed: () => _onItemTap(1),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }








import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_pool/video_pool.dart';
import '../profile_page/profile_page.dart';
import '../paid_features_page/video_ads_page.dart';
import '../paid_features_page/link_page.dart';
import '../../widgets/widget_lain/video_controll.dart';
import '../../widgets/widget_lain/widget_profile.dart';
import '../../widgets/widget_lain/verfy.dart';
import '../../widgets/button/btn_right.dart';
import '../../widgets/widget_lain/comment_sheet.dart';
import '../../widgets/button/btn_follow.dart';
import '../../widgets/text/text_marketing.dart';
import '../../../routes.dart';
import '../../../services/video/video_playback_resolver.dart';
import '../../../services/user/user_service.dart';
import '../../../services/cek_login/auth_navigation.dart';
import '../../../services/follow/follow_service.dart';
import '../../../services/user/profile_session.dart';
import '../../../services/video/get_video_service.dart' show VideoModel;
import '../../../services/video/like_service.dart';
import '../../../services/video/share_service.dart';
import '../../../services/video/share_helper.dart';
import '../../../services/video/my_videos_session.dart';
import '../../../services/video/visitor_videos_session.dart';
import '../../../services/comments/comments_session.dart';
import '../../../state/explore_provider.dart';
import '../../../state/video_feed_provider.dart';
import 'dart:async';

class VideoPage extends StatefulWidget {
  const VideoPage({super.key});

  @override
  State<VideoPage> createState() => _VideoState();
}

class _VideoState extends State<VideoPage> {
  final PageController _verticalController = PageController();
  List<Map<String, dynamic>> videoUrls = [];
  List<VideoSource> videoSources = [];
  late ProfileSource source;
  late String fromPage;
  bool isCommentOpen = false;
  bool isInit = false;
  bool _isResolving = false;
  int _selectedIndex = 0;
  int currentIndex = 0;
  final Map<int, bool> _likeOverrides = {};
  final Map<int, int> _likeCountOverrides = {};
  final Set<int> _pendingLike = {};
  final Map<int, int> _commentCountOverrides = {};
  final Map<int, int> _shareCountOverrides = {};
  final Set<int> _pendingShare = {};
  final _resolver = VideoPlaybackResolver();
  StreamSubscription<String>? _downloadWatchSub;
  final _userService = UserService();
  final _likeService = LikeService();
  final _shareService = ShareService();
  String? _currentUserId;
  bool _userIdLoaded = false;
  final _followService = FollowService();
  final Map<String, bool> _followOverrides = {};
  final Set<String> _pendingFollow = {};
  final Map<String, int> _followerCountOverrides = {};

  VideoModel? _feedVideoOf(
    VideoFeedProvider provider,
    Map<String, dynamic> item,
  ) {
    final id = item['id']?.toString() ?? '';
    if (id.isEmpty) return null;
    for (final v in provider.videos) {
      if (v.id.toString() == id) return v;
    }
    return null;
  }

  bool _isLiked(int index, VideoFeedProvider provider) {
    if (index < 0 || index >= videoUrls.length) return false;
    final item = videoUrls[index];
    final video = _feedVideoOf(provider, item);
    if (video != null) return provider.isLiked(video);
    return _likeOverrides[index] ?? _toBool(item['isLiked']);
  }

  int _getLikeCount(int index, VideoFeedProvider provider) {
    if (index < 0 || index >= videoUrls.length) return 0;
    final item = videoUrls[index];
    final video = _feedVideoOf(provider, item);
    if (video != null) return provider.likeCount(video);
    return _likeCountOverrides[index] ?? _toInt(item['like']);
  }

  int _getCommentCount(int index, VideoFeedProvider provider) {
    if (index < 0 || index >= videoUrls.length) return 0;
    final item = videoUrls[index];
    final video = _feedVideoOf(provider, item);
    if (video != null) return provider.commentCount(video);
    return _commentCountOverrides[index] ??
        _toInt(item['comment'] ?? item['commentCount']);
  }

  int _getShareCount(int index, VideoFeedProvider provider) {
    if (index < 0 || index >= videoUrls.length) return 0;
    final item = videoUrls[index];
    final video = _feedVideoOf(provider, item);
    if (video != null) return provider.shareCount(video);
    return _shareCountOverrides[index] ??
        _toInt(item['share'] ?? item['shareCount']);
  }

  int _resolveInitialCommentCount(int index, VideoFeedProvider provider) {
    if (index < 0 || index >= videoUrls.length) return 0;
    final item = videoUrls[index];
    final feedVideo = _feedVideoOf(provider, item);
    if (feedVideo != null) return provider.commentCount(feedVideo);
    final override = _commentCountOverrides[index];
    if (override != null) return override;
    final videoId = item['id']?.toString() ?? '';
    if (videoId.isNotEmpty) {
      final cached = CommentsSession.instance.get(videoId);
      if (cached != null) return cached.totalComments;
    }
    return _toInt(item['comment'] ?? item['commentCount']);
  }

  Future<void> _handleLike(int index) async {
    if (index < 0 || index >= videoUrls.length) return;
    if (_pendingLike.contains(index)) return;
    final allowed = await AuthNavigation.requireLogin(context);
    if (!allowed || !mounted) return;
    if (index >= videoUrls.length) return;
    final provider = context.read<VideoFeedProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final item = videoUrls[index];
    final video = _feedVideoOf(provider, item);
    if (video != null) {
      _pendingLike.add(index);
      try {
        final error = await provider.toggleLike(video);
        if (error != null) {
          messenger.showSnackBar(SnackBar(content: Text(error)));
        }
      } finally {
        _pendingLike.remove(index);
      }
      return;
    }
    final videoId = item['id']?.toString() ?? '';
    if (videoId.isEmpty) return;
    final ownerId = _ownerIdOf(item);
    final oldLiked = _likeOverrides[index] ?? _toBool(item['isLiked']);
    final oldCount = _likeCountOverrides[index] ?? _toInt(item['like']);
    _pendingLike.add(index);
    setState(() {
      _likeOverrides[index] = !oldLiked;
      _likeCountOverrides[index] = !oldLiked
          ? oldCount + 1
          : (oldCount > 0 ? oldCount - 1 : 0);
    });
    bool success = false;
    try {
      if (oldLiked) {
        await _likeService.unlike(videoId);
      } else {
        await _likeService.like(videoId);
      }
      success = true;
    } catch (e) {
      debugPrint('[VideoPage] LIKE ERROR (fallback): $e');
    } finally {
      _pendingLike.remove(index);
    }
    if (!mounted) return;
    if (!success) {
      setState(() {
        _likeOverrides[index] = oldLiked;
        _likeCountOverrides[index] = oldCount;
      });
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Gagal memproses. Periksa koneksi Anda.'),
        ),
      );
      return;
    }

    final newLiked = !oldLiked;
    final newCount =
        newLiked ? oldCount + 1 : (oldCount > 0 ? oldCount - 1 : 0);

    VisitorVideosSession.instance.applyLike(
      ownerId: ownerId,
      videoId: videoId,
      isLiked: newLiked,
      likeCount: newCount,
    );

    MyVideosSession.instance.applyLike(
      videoId: videoId,
      isLiked: newLiked,
      likeCount: newCount,
      videoData: newLiked ? item : null,
    );
  }

  Future<void> _shareVideo(int index) async {
    if (index < 0 || index >= videoUrls.length) return;
    if (_pendingShare.contains(index)) return;

    final allowed = await AuthNavigation.requireLogin(context);
    if (!allowed || !mounted) return;
    if (index >= videoUrls.length) return;

    final provider = context.read<VideoFeedProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final item = videoUrls[index];
    final videoId = item['id']?.toString() ?? '';
    if (videoId.isEmpty) return;

    final owner = _ownerOf(item);
    final ownerName = owner['username']?.toString();
    final desc = item['description']?.toString();
    final thumb = item['thumbnail']?.toString();

    _pendingShare.add(index);
    try {
      final feedVideo = _feedVideoOf(provider, item);
      if (feedVideo != null) {
        final shareLink = await provider.toggleShare(feedVideo);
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
          thumbnailUrl: thumb,
          videoId: videoId,
          ownerUsername: ownerName,
          description: desc,
        );
        return;
      }

      String shareLink;
      try {
        shareLink = await _shareService.shareVideo(videoId);
      } catch (e) {
        if (!mounted) return;
        messenger.showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
          ),
        );
        return;
      }

      if (!mounted) return;

      final oldCount =
          _shareCountOverrides[index] ?? _toInt(item['share'] ?? item['shareCount']);
      _shareCountOverrides[index] = oldCount + 1;
      final rawNext = _toInt(item['share'] ?? item['shareCount']) + 1;
      item['share'] = rawNext < 0 ? 0 : rawNext;
      setState(() {});

      provider.applyShareToFeed(videoId, oldCount + 1);

      await ShareHelper.openShareSheet(
        context,
        shareLink: shareLink,
        thumbnailUrl: thumb,
        videoId: videoId,
        ownerUsername: ownerName,
        description: desc,
      );
    } finally {
      _pendingShare.remove(index);
    }
  }

  int _toInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v?.toString() ?? '') ?? 0;
  }

  bool _toBool(dynamic v) {
    if (v is bool) return v;
    if (v is num) return v != 0;
    if (v is String) {
      final s = v.trim().toLowerCase();
      return s == 'true' || s == '1';
    }
    return false;
  }

  Map<String, dynamic> _ownerOf(Map<String, dynamic> item) {
    final o = item['owner'];
    return o is Map ? Map<String, dynamic>.from(o) : <String, dynamic>{};
  }

  String _ownerIdOf(Map<String, dynamic> item) {
    final owner = _ownerOf(item);
    final id = owner['id']?.toString() ?? item['ownerId']?.toString() ?? '';
    return id.trim();
  }

  bool _isOwnVideo(Map<String, dynamic> item) {
    final me = _currentUserId?.trim() ?? '';
    final ownerId = _ownerIdOf(item);
    if (me.isEmpty || ownerId.isEmpty) return false;
    return me == ownerId;
  }

  int _ownerFollowerCount(Map<String, dynamic> item) {
    final ownerId = _ownerIdOf(item);
    final override = _followerCountOverrides[ownerId];
    if (override != null) return override;
    final owner = _ownerOf(item);
    return _toInt(
      owner['followerCount'] ??
          owner['follower_count'] ??
          item['followerCount'],
    );
  }

  bool _hasFollowers(Map<String, dynamic> item) =>
      _ownerFollowerCount(item) >= 1;

  Future<void> _loadCurrentUserId() async {
    String? id;
    try {
      id = await _userService.getUserId();
    } catch (e) {
      debugPrint('[VideoPage] gagal ambil user id: $e');
    }
    if (!mounted) return;
    setState(() {
      _currentUserId = id;
      _userIdLoaded = true;
    });
    debugPrint('[VideoPage] currentUserId = $_currentUserId');
  }

  bool _isFollowed(Map<String, dynamic> item) {
    final owner = _ownerOf(item);
    final ownerId = _ownerIdOf(item);
    final apiFollowed = _toBool(owner['isFollowed']) ||
        _toBool(item['isFollowed']) ||
        _toBool(owner['isFollowing']) ||
        _toBool(item['isFollowing']) ||
        _toBool(owner['is_followed']) ||
        _toBool(item['is_followed']);
    final override = _followOverrides[ownerId];
    final result = override ?? apiFollowed;
    if (ownerId.isEmpty) return apiFollowed;
    return result;
  }

  Future<void> _handleFollow(Map<String, dynamic> item) async {
    final ownerId = _ownerIdOf(item);
    if (ownerId.isEmpty) return;
    if (_isOwnVideo(item)) return;
    if (_pendingFollow.contains(ownerId)) return;
    final allowed = await AuthNavigation.requireLogin(context);
    if (!allowed || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final baseCount = _ownerFollowerCount(item);
    setState(() {
      _pendingFollow.add(ownerId);
      _followOverrides[ownerId] = true;
      _followerCountOverrides[ownerId] = baseCount + 1;
    });
    context.read<ExploreProvider>().setFollowState(ownerId, true);
    bool success = false;
    try {
      await _followService
          .follow(ownerId)
          .timeout(const Duration(seconds: 25));
      success = true;
    } catch (e) {
      debugPrint('[VideoPage] FOLLOW ERROR: $e');
    }
    if (success) {
      ProfileSession.instance.adjustFollowingCount(1);
    }
    if (!mounted) return;
    setState(() {
      _pendingFollow.remove(ownerId);
      if (!success) {
        _followOverrides[ownerId] = false;
        _followerCountOverrides[ownerId] = baseCount;
      }
    });
    if (!success) {
      context.read<ExploreProvider>().setFollowState(ownerId, false);
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Gagal mengikuti. Periksa koneksi Anda.'),
        ),
      );
    }
  }

  Future<void> _openOwnerProfile(Map<String, dynamic> item) async {
    if (_isOwnVideo(item)) return;
    final owner = _ownerOf(item);
    final ownerId = _ownerIdOf(item);
    if (ownerId.isEmpty) return;
    final allowed = await AuthNavigation.requireLogin(context);
    if (!allowed || !mounted) return;
    final wasFollowed = _isFollowed(item);
    final baseFollowers = _ownerFollowerCount(item);
    final rawLinks = owner['links'];
    final links = rawLinks is List
        ? rawLinks
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList()
        : <String>[];
    final visitorData = VisitorProfileData(
      userId: ownerId,
      username: owner['username']?.toString() ?? '',
      photoUrl: owner['photoUrl']?.toString() ?? '',
      followerCount: baseFollowers.toString(),
      followingCount:
          _toInt(owner['followingCount'] ?? owner['following_count'])
              .toString(),
      bio: owner['bio']?.toString() ?? '',
      links: links,
      isFollowed: wasFollowed,
    );
    await Navigator.pushNamed(
      context,
      AppRoutes.profilePage,
      arguments: ProfilePageArgs(
        source: ProfileSource.home,
        visitorData: visitorData,
      ),
    );
    if (!mounted) return;
    final updated =
        context.read<VideoFeedProvider>().followOverrides[ownerId];
    if (updated != null && updated != wasFollowed) {
      final next = baseFollowers + (updated ? 1 : -1);
      setState(() {
        _followOverrides[ownerId] = updated;
        _followerCountOverrides[ownerId] = next < 0 ? 0 : next;
      });
      context.read<ExploreProvider>().setFollowState(ownerId, updated);
    }
  }

  Widget _buildOwnerAvatar(Map<String, dynamic> item) {
    final ownerPhoto = _ownerOf(item)['photoUrl']?.toString() ?? '';
    return Stack(
      children: [
        WidgetProfile(
          imageUrl: ownerPhoto,
          size: 37,
        ),
        if (_hasFollowers(item))
          Transform.translate(
            offset: const Offset(8.5, 23),
            child: const Verfy(icon: Icons.verified_rounded),
          ),
      ],
    );
  }

  double _aspectOf(Map<String, dynamic> item) {
    final r = item['aspectRatio'];
    if (r is num && r > 0) return r.toDouble();
    final w = _toInt(item['width']);
    final h = _toInt(item['height']);
    if (w > 0 && h > 0) return w / h;
    return 9 / 16;
  }

  void _onItemTap(int index) {
    setState(() => _selectedIndex = index);
    _verticalController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!isInit) {
      final rawArgs = ModalRoute.of(context)?.settings.arguments;
      final args = rawArgs is Map<String, dynamic>
          ? rawArgs
          : <String, dynamic>{};

      final rawVideos = args['videos'];
      videoUrls = <Map<String, dynamic>>[];
      if (rawVideos is List) {
        for (final item in rawVideos) {
          if (item is Map) {
            videoUrls.add(Map<String, dynamic>.from(item));
          }
        }
      }

      final rawIndex = args['initialIndex'];
      currentIndex =
          (rawIndex is int && rawIndex >= 0 && rawIndex < videoUrls.length)
              ? rawIndex
              : 0;

      final rawSource = args['source'];
      source = rawSource is ProfileSource ? rawSource : ProfileSource.main;

      fromPage = args['fromPage']?.toString() ?? '';

      if (videoUrls.isEmpty) {
        isInit = true;
        return;
      }

      isInit = true;
      _syncFollowFromProvider();
      _loadCurrentUserId();
      _resolveAllSources();
      _watchDownloadForCurrentIndex();
    }
  }

  void _syncFollowFromProvider() {
    final provider = context.read<ExploreProvider>();
    for (final item in videoUrls) {
      final ownerId = _ownerIdOf(item);
      if (ownerId.isEmpty) continue;
      final matches = provider.videos.where((v) => v.owner.id == ownerId);
      if (matches.isEmpty) continue;
      final followed = provider.isFollowed(matches.first);
      _followOverrides[ownerId] = followed;
      final owner = _ownerOf(item);
      owner['isFollowed'] = followed;
      item['owner'] = owner;
      item['isFollowed'] = followed;
    }
  }

  Future<void> _resolveAllSources() async {
    setState(() => _isResolving = true);
    final sources = List<VideoSource>.filled(
      videoUrls.length,
      const VideoSource(url: '', type: VideoSourceType.network),
      growable: false,
    );
    for (var i = 0; i < videoUrls.length; i++) {
      final item = videoUrls[i];
      final url = item['video']?.toString() ??
          item['videoUrl']?.toString() ??
          '';
      if ((i - currentIndex).abs() <= 1) {
        final ready = await _resolver.waitUntilReady(
          url,
          timeout: const Duration(seconds: 15),
          onProgress: (p) {
            debugPrint(
                '[VideoPage] Download video $i: ${(p * 100).toStringAsFixed(1)}%');
          },
        );
        if (ready != null) {
          sources[i] = VideoSource(
            url: ready,
            type: VideoSourceType.file,
            thumbnailUrl: item['thumbnail']?.toString(),
          );
          continue;
        }
      }
      sources[i] = await _resolver.resolve(item);
    }
    if (!mounted) return;
    setState(() {
      videoSources = sources;
      _isResolving = false;
    });
  }

  void _watchDownloadForCurrentIndex() {
    _downloadWatchSub?.cancel();
    if (currentIndex < 0 || currentIndex >= videoUrls.length) return;
    final url = videoUrls[currentIndex]['video']?.toString() ??
        videoUrls[currentIndex]['videoUrl']?.toString() ??
        '';
    if (url.isEmpty) return;
    _downloadWatchSub = _resolver.watchDownload(url).listen((localPath) {
      if (!mounted) return;
      if (currentIndex < 0 || currentIndex >= videoSources.length) return;
      if (videoSources[currentIndex].type == VideoSourceType.file) return;
      setState(() {
        videoSources[currentIndex] = VideoSource(
          url: localPath,
          type: VideoSourceType.file,
          thumbnailUrl: videoUrls[currentIndex]['thumbnail']?.toString(),
        );
      });
    });
  }

  @override
  void dispose() {
    _downloadWatchSub?.cancel();
    _verticalController.dispose();
    super.dispose();
  }

  Future<void> openComments() async {
    setState(() => isCommentOpen = true);
    final item = videoUrls[currentIndex];
    final videoId = item['id']?.toString() ?? '';
    if (videoId.isEmpty) {
      setState(() => isCommentOpen = false);
      return;
    }
    final owner = _ownerOf(item);
    final ownerPhoto = owner['photoUrl']?.toString() ?? '';
    final ownerName = owner['username']?.toString() ?? '';
    final desc = item['description']?.toString() ?? '';
    final commentIndex = currentIndex;
    final provider = context.read<VideoFeedProvider>();
    final initialCount = _resolveInitialCommentCount(commentIndex, provider);
    final feedVideo = _feedVideoOf(provider, item);
    try {
      await CommentSheet.show(
        context,
        videoId: videoId,
        initialCommentCount: initialCount,
        imageUrl: ownerPhoto,
        userName: ownerName,
        comentar: desc,
        icon: Icons.arrow_upward,
        onPressed: () => debugPrint("Kirim komentar"),
        onReplayButton: (index) => debugPrint("Reply komentar ke $index"),
        onLikeButton: (index, isLiked) =>
            debugPrint("Komentar $index like status: $isLiked"),
        onCommentCountChanged: (delta) {
          if (!mounted) return;
          setState(() {
            final base = _getCommentCount(commentIndex, provider);
            _commentCountOverrides[commentIndex] =
                (base + delta).clamp(0, 1 << 31);
            final rawBase = _toInt(
              videoUrls[commentIndex]['comment'] ??
                  videoUrls[commentIndex]['commentCount'],
            );
            final rawNext = rawBase + delta;
            videoUrls[commentIndex]['comment'] = rawNext < 0 ? 0 : rawNext;
          });
          if (feedVideo != null) {
            provider.incrementCommentCount(feedVideo.id, delta);
          }
        },
      );
    } finally {
      if (mounted) setState(() => isCommentOpen = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!isInit || _isResolving || !_userIdLoaded) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Menyiapkan video...',
                  style: TextStyle(color: Colors.white70)),
            ],
          ),
        ),
      );
    }

    // BARU: kalau list kosong, tampilkan pesan & tombol back.
    if (videoUrls.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: const Center(
          child: Text(
            'Tidak ada video.',
            style: TextStyle(color: Colors.white70),
          ),
        ),
      );
    }

    return PopScope(
      canPop: _selectedIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (_selectedIndex == 1) _onItemTap(0);
        if (_selectedIndex == 2) _onItemTap(1);
      },
      child: SafeArea(
        child: Scaffold(
          backgroundColor: Colors.black,
          body: PageView(
            controller: _verticalController,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              VideoPlayerWidget(
                sources: videoSources,
                videoIds: videoUrls
                    .map((v) => v['id']?.toString() ?? v['video']?.toString() ?? '')
                    .toList(),
                initialIndex: currentIndex,
                onIndexChanged: (index) {
                  setState(() => currentIndex = index);
                  _watchDownloadForCurrentIndex();
                },
                itemBuilder: (context, index, source) {
                  if (index < 0 || index >= videoUrls.length) {
                    return const SizedBox.shrink();
                  }
                  final item = videoUrls[index];
                  final owner = _ownerOf(item);
                  final ownerPhoto = owner['photoUrl']?.toString() ?? '';
                  final ownerName = owner['username']?.toString() ?? '';
                  final isFollowed = _isFollowed(item);
                  final desc = item['description']?.toString() ?? '';
                  final tags = (item['tags'] as List?)?.map((e) => '#$e').join(' ') ?? '';
                  final bool hideGesturBtn = source == ProfileSource.main && fromPage == 'myVideo';
                  final bool promoBtn = fromPage == 'myVideo';
                  final bool navigator = fromPage == 'viewProfile';
                  final bool isOwnVideo = _isOwnVideo(item);

                  return AspectRatio(
                    aspectRatio: _aspectOf(item),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 30),
                          child: VideoCard(index: index, source: source),
                        ),
                        if (!isCommentOpen)
                          Align(
                            alignment: const Alignment(0.96, 0.83),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (!hideGesturBtn)
                                  if (isOwnVideo)
                                    _buildOwnerAvatar(item)
                                  else
                                    GestureDetector(
                                      onTap: () => navigator
                                          ? Navigator.pop(context)
                                          : _openOwnerProfile(item),
                                      child: _buildOwnerAvatar(item),
                                    ),
                                const SizedBox(height: 20),
                                Consumer<VideoFeedProvider>(
                                  builder: (context, provider, _) => BtnRight(
                                    isLiked: _isLiked(index, provider),
                                    likeCount: _getLikeCount(index, provider),
                                    onLike: () => _handleLike(index),
                                    commentCount: _getCommentCount(index, provider),
                                    onComments: openComments,
                                    chatCount: _toInt(item['chat']),
                                    onChat: () => Navigator.pushNamed(
                                      context,
                                      AppRoutes.chattingPage,
                                      arguments: {
                                        "isGroup": false,
                                        "title": ownerName,
                                        "subtitle": "Online",
                                        "image": ownerPhoto,
                                      },
                                    ),
                                    shareCount:
                                        _getShareCount(index, provider),
                                    onShare: () => _shareVideo(index),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                if (promoBtn)
                                  BtnFollow(
                                    type: true,
                                    onAdsPress: () => _onItemTap(1),
                                  ),
                                if (!promoBtn && !isOwnVideo && !isFollowed)
                                  BtnFollow(
                                    type: false,
                                    onPressed: () => _handleFollow(item),
                                  ),
                              ],
                            ),
                          ),
                        if (!isCommentOpen)
                          Align(
                            alignment: Alignment.bottomLeft,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 25),
                              child: TextMarketing(
                                text: tags.isEmpty ? desc : '$desc\n$tags',
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
              VideoAdsPage(
                onPressed: () => _onItemTap(0),
                onDailyTap: () => _onItemTap(2),
                onWeeklyTap: () => _onItemTap(2),
              ),
              LinkPage(
                onPressed: () => _onItemTap(1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}