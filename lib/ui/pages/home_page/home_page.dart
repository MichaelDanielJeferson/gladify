import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import 'w_a_h_p/appbar_button.dart';
import 'for_you_feed_view.dart';
import 'following_feed_view.dart';
import '../../widgets/widget_lain/video_controll.dart';
import '../../../routes.dart';
import '../../../services/cek_login/auth_navigation.dart';
import '../../../state/video_feed_provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  HomeState createState() => HomeState();
}

class HomeState extends State<HomePage> with WidgetsBindingObserver {
  final GlobalKey<VideoPlayerWidgetState> _videoKey = GlobalKey();
  final GlobalKey<ForYouFeedViewState> _forYouKey = GlobalKey();
  final GlobalKey<FollowingFeedViewState> _followingKey = GlobalKey();
  bool isHomePageActive = true;
  bool isCommentOpen = false;
  String _activeFeedType = 'FOR_YOU';

  void pauseAllVideos() {
    _videoKey.currentState?.pauseAllVideos();
  }

  void playCurrentVideo() {
    _videoKey.currentState?.playCurrentVideo();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await context.read<VideoFeedProvider>().loadCurrentUserId();
      if (!mounted) return;
      setState(() {});
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    isHomePageActive = ModalRoute.of(context)?.isCurrent ?? true;
  }

  Future<void> _changeFeedType(String type) async {
    final provider = context.read<VideoFeedProvider>();
    if (_activeFeedType == type) {
      await provider.refreshFeed(type: type);
      return;
    }
    if (type == 'FOLLOWING') {
      final allowed = await AuthNavigation.requireLogin(context);
      if (!allowed || !mounted) return;
    }
    await provider.loadInitial(type: type);
    if (!mounted) return;
    setState(() {
      _activeFeedType = type;
      isCommentOpen = false;
    });
  }

  void _onCommentStateChanged(bool open) {
    if (!mounted) return;
    setState(() => isCommentOpen = open);
  }

  Future<void> _openLive() async {
    final allowed = await AuthNavigation.requireLogin(context);
    if (!allowed || !mounted) return;
    await AuthNavigation.handleNavigation(context, AppRoutes.listLivePage);
  }

  Future<void> _openNotification() async {
    final allowed = await AuthNavigation.requireLogin(context);
    if (!allowed || !mounted) return;
    await AuthNavigation.handleNavigation(context, AppRoutes.notificationPage);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<VideoFeedProvider>(
      builder: (context, provider, _) {
        if (provider.isLoadingFeed && provider.videos.isEmpty) {
          return const Scaffold(
            backgroundColor: Colors.black,
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (provider.feedError != null && provider.videos.isEmpty) {
          return Scaffold(
            backgroundColor: Colors.black,
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, color: Colors.white, size: 50),
                    const SizedBox(height: 16),
                    Text(
                      provider.feedError!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => provider.loadInitial(type: _activeFeedType),
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: Colors.black,
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AppbarButton(
                  text: AppLocalizations.of(context)!.live,
                  showLiveDot: true,
                  onPressed: _openLive,
                ),
                AppbarButton(
                  text: AppLocalizations.of(context)!.forYou,
                  onPressed: () => _changeFeedType('FOR_YOU'),
                ),
                AppbarButton(
                  text: AppLocalizations.of(context)!.followed,
                  onPressed: () => _changeFeedType('FOLLOWING'),
                ),
                AppbarButton(
                  text: AppLocalizations.of(context)!.notif,
                  onPressed: _openNotification,
                ),
              ],
            ),
          ),
          body: _buildFeedBody(),
        );
      },
    );
  }

  Widget _buildFeedBody() {
    if (_activeFeedType == 'FOLLOWING') {
      return FollowingFeedView(
        key: _followingKey,
        isCommentOpen: isCommentOpen,
        videoKey: _videoKey,
        onCommentStateChanged: _onCommentStateChanged,
      );
    }

    return ForYouFeedView(
      key: _forYouKey,
      isCommentOpen: isCommentOpen,
      videoKey: _videoKey,
      onCommentStateChanged: _onCommentStateChanged,
    );
  }
}