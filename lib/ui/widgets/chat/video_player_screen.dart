import 'package:flutter/material.dart';
import 'dart:io';
import 'package:video_player/video_player.dart';
import 'package:flutter/services.dart';

class VideoPlayerScreen extends StatefulWidget {
  final String videoPath;

  const VideoPlayerScreen({Key? key, required this.videoPath})
      : super(key: key);

  @override
  _VideoPlayerScreenState createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late VideoPlayerController _videoController;
  bool _isLoading = true;
  bool _userPaused = false;
  int _rotation = 0;
  static const platform = MethodChannel("com.example.app/video_info");

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  // =======================
  // INIT
  // =======================
  Future<void> _initialize() async {
    await _getVideoInfo(); // 🔥 ambil rotation dari native
    await _initVideo();
  }

  // =======================
  // AMBIL ROTATION
  // =======================
  Future<void> _getVideoInfo() async {
    try {
      final result = await platform.invokeMethod("getVideoInfo", {
        "path": widget.videoPath,
      });

      _rotation = result["rotation"] ?? 0;
    } catch (e) {
      _rotation = 0;
    }
  }

  // =======================
  // INIT VIDEO
  // =======================
  Future<void> _initVideo() async {
    _videoController = VideoPlayerController.file(File(widget.videoPath));

    await _videoController.initialize();

    setState(() {
      _isLoading = false;
    });

    _videoController.play();
  }

  // =======================
  // PLAY / PAUSE
  // =======================
  void _togglePlayPause() {
    setState(() {
      if (_videoController.value.isPlaying) {
        _videoController.pause();
        _userPaused = true;
      } else {
        _videoController.play();
        _userPaused = false;
      }
    });
  }

  @override
  void dispose() {
    _videoController.dispose();
    super.dispose();
  }

  // =======================
  // UI VIDEO (FIX UTAMA)
  // =======================
  Widget _buildVideo() {
    final size = _videoController.value.size;
    final isRotated = _rotation == 90 || _rotation == 270;
    final width = isRotated ? size.height : size.width;
    final height = isRotated ? size.width : size.height;

    return Center(
      child: RotatedBox(
        quarterTurns: _rotation ~/ 90,
        child: AspectRatio(
          aspectRatio: width / height,
          child: VideoPlayer(_videoController),
        ),
      ),
    );
  }

  // =======================
  // BUILD
  // =======================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Video'),
        backgroundColor: Colors.black,
      ),
      body: Center(
        child: _isLoading
            ? const CircularProgressIndicator()
            : GestureDetector(
                onTap: _togglePlayPause,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    _buildVideo(),

                    // ▶️ icon play saat pause
                    if (_userPaused)
                      Container(
                        decoration: const BoxDecoration(
                          color: Colors.black45,
                          shape: BoxShape.circle,
                        ),
                        padding: const EdgeInsets.all(12),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          size: 64,
                          color: Colors.white,
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}