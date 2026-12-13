import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../../../widgets/widget_lain/widget_profile.dart';
import '../../../widgets/box/elegant_container.dart';
import '../../../widgets/text/app_text_style.dart';
import '../../../widgets/button/btn_icon.dart';
import '../../../widgets/button/btn_inkwell.dart';

class LiveVideoCard extends StatefulWidget {
  final String? videoPath;
  final String profilehost;
  final String? username;
  final String? judul;
  final List<String> profileGuest;
  final int viewerCount;
  final BorderRadiusGeometry? borderRadius;
  final VoidCallback? onOpenJoinTap;
  final bool? openGuest;
  final VoidCallback? onProfileTap;

  const LiveVideoCard({
    super.key,
    this.videoPath,
    required this.profilehost,
    this.username,
    this.judul,
    required this.profileGuest,
    required this.viewerCount,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.onOpenJoinTap,
    this.openGuest = false,
    this.onProfileTap
  });

  @override
  State<LiveVideoCard> createState() => _LiveVideoCardState();
}

class _LiveVideoCardState extends State<LiveVideoCard> {
  VideoPlayerController? _controller;
  int _retryCount = 0;
  static const int _maxRetry = 3;
  bool get _useVideo => widget.videoPath != null && widget.videoPath!.isNotEmpty;
  @override
  void initState() {
    super.initState();
    if (_useVideo) {
      _initializeVideo();
    }
  }

  Future<void> _initializeVideo() async {
    if (mounted) {
      setState(() {});
    }
    try {
      await _controller?.dispose();
      _controller = VideoPlayerController.asset(widget.videoPath!);
      await _controller!.initialize();
      await _controller!.setLooping(true);
      await _controller!.setVolume(0);
      await _controller!.play();
      _retryCount = 0;
      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      debugPrint("Retry $_retryCount : $e");
      if (_retryCount < _maxRetry) {
        _retryCount++;
        await Future.delayed(const Duration(milliseconds: 700));
        if (!mounted) return;
        return _initializeVideo();
      }
      if (mounted) {
        setState(() {});
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Widget _buildOverlay() {
    return Stack(
      children: [
        Positioned(
          top: 10,
          left: 10,
          child: BtnInkwell(
            onTap: widget.onProfileTap ?? () {},
            child: Row(
              children: [
                WidgetProfile(
                  imageUrl: widget.profilehost,
                  size: 30,
                ),
                const SizedBox(width: 5),
                ElegantContainer(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
                  borderRadius: const BorderRadius.all(Radius.circular(7)),
                  children: [
                    Text(
                      widget.username ?? widget.judul ?? '',
                      style: AppTextStyle.text12bold,
                    ),
                  ],
                ),
              ],
            )
          )
        ),
        Positioned(
          top: 5,
          right: 10,
          child: Row(
            children: [
              SizedBox(
                height: 30,
                child: Row(
                  children: List.generate(
                    widget.profileGuest.length > 2 ? 2 : widget.profileGuest.length,
                    (index) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 5),
                        child: WidgetProfile(
                          imageUrl: widget.profileGuest[index],
                          size: 30,
                        ),
                      );
                    },
                  ),
                ),
              ),
              if (widget.profileGuest.length > 2)
                Text("+${widget.profileGuest.length - 2}", style: AppTextStyle.text12bold),
              const SizedBox(width: 5),
              ElegantContainer(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
                borderRadius: const BorderRadius.all(Radius.circular(7)),
                children: [
                  Row(
                    children: [
                      const Icon(Icons.remove_red_eye_rounded, size: 17),
                      const SizedBox(width: 2),
                      Text( widget.viewerCount.toString(), style: AppTextStyle.text12bold),
                    ],
                  ),
                ],
              ),
              if (widget.onOpenJoinTap != null) ...[
                const SizedBox(width: 5),
                BtnIcon(
                  icon: widget.openGuest! ? Icons.meeting_room : Icons.door_front_door,
                  onPressed: widget.onOpenJoinTap!
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {

    if (!_useVideo) {
      return _buildOverlay();
    }

    if (_controller == null ||
        !_controller!.value.isInitialized) {
      return Stack(
        children: [
          Container(
            color: Colors.black,
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          ),
          _buildOverlay(),
        ],
      );
    }

    return Stack(
      children: [
        ClipRRect(
          borderRadius: widget.borderRadius!,
          child: AspectRatio(
            aspectRatio: _controller!.value.aspectRatio,
            child: VideoPlayer(_controller!),
          ),
        ),
        _buildOverlay(),
      ],
    );
  }
}