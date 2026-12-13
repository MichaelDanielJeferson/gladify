import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import 'w_a_p_p/profile.dart';
import 'w_a_p_p/btn_view_profile.dart';
import 'w_a_p_p/btn_profile.dart';
import 'w_a_p_p/videolistgrid.dart';
import '../../widgets/button/btn_looping.dart';
import '../../widgets/button/btn_icon.dart';
import '../../widgets/button/btn_port.dart';
import '../../../routes.dart';
import '../../../services/user/user_service.dart';
import '../../../services/user_config/sessions_service.dart';
import '../../../services/user/profile_session.dart';
import '../../../services/video/my_videos_session.dart';
import '../../../services/video/my_videos_sync_service.dart';
import '../../../state/video_feed_provider.dart';
import '../../../services/video/visitor_videos_session.dart';
import '../../../services/video/visitor_videos_sync_service.dart';
import '../../../services/portfolio/portfolio_session.dart';
import '../../../services/portfolio/portfolio_sync_service.dart';
import '../../../services/portfolio/get_portfolio_service.dart';

enum ProfileSource { home, main, follow, live, search }

class VisitorProfileData {
  final String userId;
  final String username;
  final String photoUrl;
  final String followerCount;
  final String followingCount;
  final String bio;
  final List<String> links;
  final bool isFollowed;

  const VisitorProfileData({
    required this.userId,
    required this.username,
    required this.photoUrl,
    required this.followerCount,
    required this.followingCount,
    required this.bio,
    required this.links,
    required this.isFollowed,
  });
}

class ProfilePageArgs {
  final ProfileSource source;
  final VisitorProfileData? visitorData;

  const ProfilePageArgs({
    required this.source,
    this.visitorData,
  });
}

class ProfilePage extends StatefulWidget {
  final ProfileSource source;

  const ProfilePage({
    Key? key,
    required this.source,
  }) : super(key: key);

  @override
  ProfileState createState() => ProfileState();
}

class ProfileState extends State<ProfilePage> {
  final VisitorVideosSession _visitorVideosSession = VisitorVideosSession.instance;
  final ProfileSession _profileSession = ProfileSession.instance;
  final MyVideosSession _myVideosSession = MyVideosSession.instance;
  final PortfolioSession _portfolioSession = PortfolioSession.instance;
  final SessionService _sessionService = SessionService();
  final UserService _userService = UserService();

  Future<Map<String, dynamic>>? profileFuture;
  bool _argsResolved = false;
  ProfileSource? _resolvedSource;
  VisitorProfileData? _visitorData;

  ProfileSource get _source => _resolvedSource ?? widget.source;

  bool get _isVisitor =>
      _source == ProfileSource.home ||
      _source == ProfileSource.follow ||
      _source == ProfileSource.live ||
      _source == ProfileSource.search;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_argsResolved) return;
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is ProfilePageArgs) {
      _resolvedSource = args.source;
      _visitorData = args.visitorData;
    } else if (args is ProfileSource) {
      _resolvedSource = args;
      _visitorData = null;
    } else {
      _resolvedSource = widget.source;
      _visitorData = null;
    }
    if (_resolvedSource == ProfileSource.main) {
      profileFuture = _loadProfile();
      if (!_myVideosSession.isLikedLoaded) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          MyVideosSyncService.instance.refreshLiked();
        });
      }
      if (!_myVideosSession.isLoaded) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          MyVideosSyncService.instance.refresh();
        });
      }
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final userId = await _userService.getUserId();
        if (userId == null || userId.trim().isEmpty) return;
        final hasCache = _portfolioSession.belongsTo(userId) && _portfolioSession.items.isNotEmpty;
        if (!hasCache) {
          await PortfolioSyncService.instance.bootstrap(force: true);
        }
      });
    } else if (_visitorData != null) {
      final ownerId = _visitorData!.userId;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        VisitorVideosSyncService.instance.load(ownerId);
      });
    }
    _argsResolved = true;
  }

  Future<Map<String, dynamic>> _loadProfile({bool forceServer = false}) async {
    print('========================================');
    print('LOAD PROFILE (forceServer: $forceServer)');
    print('========================================');
    final userId = await _userService.getUserId();
    if (userId == null || userId.trim().isEmpty) {
      throw Exception('User ID tidak ditemukan. Silakan login kembali.');
    }
    final cleanUserId = userId.trim();
    final hasCache = _profileSession.belongsToUser(cleanUserId);
    if (hasCache && !forceServer) {
      print('PROFILE CACHE DITEMUKAN -> sinkronisasi di background');
      _syncProfileWithServer(cleanUserId);
      return _profileFromSession();
    }
    try {
      await _syncProfileWithServer(cleanUserId, throwOnError: true);
    } catch (e) {
      if (!hasCache) rethrow;
      print('Sinkronisasi gagal, memakai cache: $e');
    }
    return _profileFromSession();
  }

  Future<void> _syncProfileWithServer(
    String userId, {
    bool throwOnError = false,
  }) async {
    try {
      print('SYNC PROFILE: CHECK SESSION');
      await _sessionService.ensureValidSession();
      print('SYNC PROFILE: GET CURRENT USER');
      final user = await _userService.getCurrentUser();
      print('PROFILE KEYS DARI BACKEND: ${user.keys.toList()}');
      final rawLinks = user['links'];
      final List<String> links = [];
      if (rawLinks is List) {
        for (final item in rawLinks) {
          if (item != null) {
            final link = item.toString().trim();
            if (link.isNotEmpty) links.add(link);
          }
        }
      }
      final followerCount = _readInt(user, const [
        'followerCount',
        'follower_count',
        'followersCount',
        'followers_count',
      ]);
      final followingCount = _readInt(user, const [
        'followingCount',
        'following_count',
        'followingsCount',
        'followings_count',
      ]);
      print('followerCount dari backend : $followerCount');
      print('followingCount dari backend: $followingCount');
      final changed = _profileSession.syncFromServer(
        userId: userId,
        photoUrl: user['photo_url']?.toString(),
        username: user['username']?.toString(),
        bio: user['bio']?.toString(),
        links: links,
        followerCount: followerCount,
        followingCount: followingCount,
      );
      print(changed
          ? 'PROFILE BERUBAH -> ProfileSession diperbarui'
          : 'PROFILE SAMA DENGAN BACKEND');
    } catch (e) {
      print('SYNC PROFILE ERROR: $e');
      if (throwOnError) rethrow;
    }
  }

  int? _readInt(Map<String, dynamic> map, List<String> keys) {
    for (final key in keys) {
      if (!map.containsKey(key)) continue;
      final v = map[key];
      if (v is int) return v;
      if (v is num) return v.toInt();
      final parsed = int.tryParse(v?.toString() ?? '');
      if (parsed != null) return parsed;
    }
    return null;
  }

  Map<String, dynamic> _profileFromSession() {
    return {
      'photo_url': _profileSession.photoUrl,
      'username': _profileSession.username,
      'bio': _profileSession.bio,
      'links': List<String>.from(_profileSession.links),
      'followerCount': _profileSession.followerCount,
      'followingCount': _profileSession.followingCount,
    };
  }

  Future<void> _refreshProfile() async {
    if (!mounted) return;
    final future = _loadProfile(forceServer: true);
    setState(() {
      profileFuture = future;
    });
    try {
      await future;
    } catch (_) {
      // error ditampilkan oleh FutureBuilder
    }
  }

  Future<void> _refreshVideos() async {
    if (!mounted) return;
    if (_source == ProfileSource.main) {
      await Future.wait([
        MyVideosSyncService.instance.refresh(),
        MyVideosSyncService.instance.refreshLiked(),
      ]);
    } else if (_visitorData != null) {
      await VisitorVideosSyncService.instance.load(
        _visitorData!.userId,
        force: true,
      );
    }
  }

  Future<void> _refreshPortfolio() async {
    if (!mounted) return;
    if (_source == ProfileSource.main) {
      await PortfolioSyncService.instance.bootstrap(force: true);
    }
  }

  Future<void> _toggleFollow(
    VideoFeedProvider provider,
    bool currentlyFollowed,
  ) async {
    final data = _visitorData;
    if (data == null || data.userId.trim().isEmpty) return;
    final messenger = ScaffoldMessenger.of(context);
    final ok = currentlyFollowed
        ? await provider.unfollowUser(data.userId)
        : await provider.followUser(data.userId);
    if (!ok) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Gagal memproses. Periksa koneksi Anda.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isVisitor = _isVisitor;

    return Scaffold(
      appBar: isVisitor
          ? AppBar()
          : AppBar(
              actions: [
                BtnIcon(
                  onPressed: () {
                    Navigator.pushNamed(context, AppRoutes.settingsPage);
                  },
                  icon: Icons.menu,
                ),
                const SizedBox(width: 10)
              ],
            ),
      body: RefreshIndicator(
        onRefresh: () async {
          await _refreshVideos();
          await _refreshPortfolio();
          if (_source == ProfileSource.main) {
            await _refreshProfile();
          }
        },
        child: isVisitor ? _buildVisitorProfile() : _buildMainProfile(),
      ),
    );
  }

  Widget _buildVisitorProfile() {
    final data = _visitorData;

    return Consumer<VideoFeedProvider>(
      builder: (context, provider, _) {
        final ownerId = data?.userId.trim() ?? '';
        final fallbackFollower = int.tryParse(data?.followerCount ?? '0') ?? 0;
        final effectiveFollower = ownerId.isEmpty
            ? fallbackFollower
            : provider.followerCountOf(ownerId, fallback: fallbackFollower);
        final verified = ownerId.isNotEmpty && effectiveFollower > 0;

        return Column(
          children: [
            buildProfile(
              context,
              data?.photoUrl ?? '',
              data?.username ?? '',
              effectiveFollower.toString(),
              data?.followingCount ?? '0',
              data?.bio ?? '',
              data?.links ?? <String>[],
              () => Navigator.pushNamed(
                context,
                AppRoutes.followPage,
                arguments: 0,
              ),
              () => Navigator.pushNamed(
                context,
                AppRoutes.followPage,
                arguments: 1,
              ),
              isVerified: verified,
            ),
            const SizedBox(height: 15),
            Builder(
              builder: (context) {
                final followed = data == null
                    ? false
                    : provider.isFollowedById(
                        data.userId,
                        fallback: data.isFollowed,
                      );
                return BtnViewProfile(
                  isFollowing: followed,
                  onFollowTap: () => _toggleFollow(provider, followed),
                  onChatTap: () {
                    if (data == null) return;
                    debugPrint('PROFILE CHAT TAP => userId=${data.userId}, '
                        'username=${data.username}, photo=${data.photoUrl}');
                    Navigator.of(context, rootNavigator: true).pushNamed(
                      AppRoutes.chattingPage,
                      arguments: {
                        'isGroup': false,
                        'userId': data.userId,
                        'title': data.username,
                        'subtitle': 'Online',
                        'image': data.photoUrl,
                      },
                    );
                  },
                  onShareTap: () {},
                );
              },
            ),
            const SizedBox(height: 20),
            BtnLooping(
              btnIcon: true,
              icons: [
                Icons.grid_view_outlined,
                Icons.favorite_outline,
              ],
              pages: [
                _buildContentVideo(),
                _buildPrivacyContent(),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildMainProfile() {
    final future = profileFuture;
    if (future == null) {
      return const Center(
        child: Text('Profile belum siap.'),
      );
    }

    return Column(
      children: [
        FutureBuilder<Map<String, dynamic>>(
          future: future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }
            if (snapshot.hasError) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    snapshot.error.toString(),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _refreshProfile,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              );
            }
            if (!snapshot.hasData) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Data profile tidak ditemukan.'),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _refreshProfile,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              );
            }
            return AnimatedBuilder(
              animation: _profileSession,
              builder: (context, _) {
                return buildProfile(
                  context,
                  _profileSession.photoUrl,
                  _profileSession.username,
                  _profileSession.followerCount.toString(),
                  _profileSession.followingCount.toString(),
                  _profileSession.bio,
                  _profileSession.links,
                  () => Navigator.pushNamed(
                    context,
                    AppRoutes.followPage,
                    arguments: 0,
                  ),
                  () => Navigator.pushNamed(
                    context,
                    AppRoutes.followPage,
                    arguments: 1,
                  ),
                );
              },
            );
          },
        ),
        const SizedBox(height: 15),
        BtnProfile(
          onLinkbioTap: () {
            Navigator.pushNamed(context, AppRoutes.bioLinkPage);
          },
          onShareTap: () {
            Navigator.pushNamed(context, AppRoutes.shareAccountPage);
          },
        ),
        const SizedBox(height: 20),
        BtnLooping(
          btnIcon: true,
          icons: [
            Icons.grid_view_outlined,
            Icons.favorite_outline,
            Icons.work_outline,
          ],
          pages: [
            _buildMyVideo(),
            _buildLikeVideo(),
            _buildBtnPort(),
          ],
        ),
      ],
    );
  }

  Widget _buildMyVideo() {
    return AnimatedBuilder(
      animation: _myVideosSession,
      builder: (context, _) {
        return VideoListGrid(
          videos: _myVideosSession.gridVideos,
          isLoading: _myVideosSession.isLoading,
          error: _myVideosSession.error,
          onRetry: () => MyVideosSyncService.instance.refresh(),
          source: _source,
          fromPage: 'myVideo',
        );
      },
    );
  }

  Widget _buildLikeVideo() {
    return AnimatedBuilder(
      animation: _myVideosSession,
      builder: (context, _) {
        return VideoListGrid(
          videos: _myVideosSession.likedGridVideos,
          isLoading: _myVideosSession.isLikedLoading,
          error: _myVideosSession.likedError,
          onRetry: () => MyVideosSyncService.instance.refreshLiked(),
          source: _source,
          fromPage: 'likeVideo',
        );
      },
    );
  }

  Widget _buildContentVideo() {
    final ownerId = _visitorData?.userId.trim() ?? '';
    return AnimatedBuilder(
      animation: _visitorVideosSession,
      builder: (context, _) {
        final mine = _visitorVideosSession.belongsToOwner(ownerId);
        return VideoListGrid(
          videos: mine ? _visitorVideosSession.gridVideos : const [],
          isLoading: mine ? _visitorVideosSession.isLoading : true,
          error: mine ? _visitorVideosSession.error : null,
          onRetry: () => VisitorVideosSyncService.instance.load(ownerId, force: true),
          source: _source,
          fromPage: 'viewProfile',
        );
      },
    );
  }

  Widget _buildBtnPort() {
    return AnimatedBuilder(
      animation: _portfolioSession,
      builder: (context, _) {
        if (_portfolioSession.isLoading && _portfolioSession.items.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (_portfolioSession.error != null &&
            _portfolioSession.items.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_portfolioSession.error!, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () async {
                    await PortfolioSyncService.instance
                        .bootstrap(force: true);
                  },
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          );
        }

        // Meskipun kosong, kirim BtnPort dengan showAddButton = true
        // supaya tombol + tetap muncul.
        final List<Map<String, dynamic>> items = _portfolioSession.items
            .map<Map<String, dynamic>>((PortfolioItem e) {
          return <String, dynamic>{
            'id': e.id,
            'image': e.fileUrl,
            'thumbnail': e.thumbnailUrl,
            'title': e.jobTitle,
            'description': e.description,
            'views': '',
            'raw': e,
          };
        }).toList(growable: false);

        return BtnPort(
          showAddButton: true,
          items: items,
          emptyText: 'Belum ada portfolio.\nTekan tombol + untuk menambah.',
          onPortTap: (index) {
            Navigator.pushNamed(
              context,
              AppRoutes.portfolioPage,
              arguments: items[index]['raw'],
            );
          },
          onAddTap: () =>
              Navigator.pushNamed(context, AppRoutes.addPortfolioPage),
        );
      },
    );
  }

  Widget _buildPrivacyContent() {
    return Center(
      child: Text(AppLocalizations.of(context)!.conpri),
    );
  }
}