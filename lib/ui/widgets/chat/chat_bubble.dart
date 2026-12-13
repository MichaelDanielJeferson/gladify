import 'package:flutter/material.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'dart:typed_data';
import 'wave_form_painter.dart';
import 'dart:async';
import 'dart:math';
import 'dart:io';

class ChatBubble extends StatefulWidget {
  final String? message;
  final bool isSender;
  final String? status;
  final String? audioPath;
  final String? imagePath;
  final String? videoPath;
  final Function(String)? onImageTap;
  final Function(String)? onVideoTap;

  const ChatBubble({
    Key? key,
    this.message,
    required this.isSender,
    this.status,
    this.audioPath,
    this.imagePath,
    this.videoPath,
    this.onImageTap,
    this.onVideoTap,
  }) : super(key: key);

  @override
  State<ChatBubble> createState() => _ChatBubbleState();
}

class _ChatBubbleState extends State<ChatBubble> {
  FlutterSoundPlayer _audioPlayer = FlutterSoundPlayer();
  bool _isPlaying = false;
  StreamSubscription? _playerSubscription;
  Timer? _animationTimer;
  List<double> _waveData = List.generate(10, (index) => 5.0);
  Uint8List? _videoThumbnail;

  @override
  void initState() {
    super.initState();
    _audioPlayer.openPlayer();

    if (widget.videoPath != null) {
      _generateThumbnail();
    }
  }

  @override
  void dispose() {
    _playerSubscription?.cancel();
    _audioPlayer.closePlayer();
    _animationTimer?.cancel();
    super.dispose();
  }

  String _getStatusText(String? status) {
    switch (status) {
      case 'sent':
        return AppLocalizations.of(context)!.sent;
      case 'seen':
        return AppLocalizations.of(context)!.seen;
      case 'pending':
        return AppLocalizations.of(context)!.send;
      case 'failed':
        return AppLocalizations.of(context)!.failed;
      default:
        return '';
    }
  }

  Future<void> _togglePlayback() async {
    if (_isPlaying) {
      await _audioPlayer.stopPlayer();
      _animationTimer?.cancel();
      setState(() => _isPlaying = false);
    } else {
      if (widget.audioPath != null) {
        await _audioPlayer.startPlayer(
          fromURI: widget.audioPath,
          whenFinished: () {
            setState(() {
              _isPlaying = false;
              _animationTimer?.cancel();
              _waveData = List.generate(10, (index) => 5.0);
            });
          },
        );
        _startAnimation();
        setState(() => _isPlaying = true);
      }
    }
  }

  void _startAnimation() {
    _animationTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      setState(() {
        _waveData =
            _waveData.map((_) => Random().nextDouble() * 20 + 5).toList();
      });
    });
  }

  Future<void> _generateThumbnail() async {
    if (widget.videoPath == null) return;

    final uint8list = await VideoThumbnail.thumbnailData(
      video: widget.videoPath!,
      imageFormat: ImageFormat.JPEG,
      maxWidth: 300,
      quality: 75,
    );

    if (mounted) {
      setState(() {
        _videoThumbnail = uint8list;
      });
    }
  }

  Widget _buildStatusOverlay() {
    if (!widget.isSender || widget.status == null) return const SizedBox();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        _getStatusText(widget.status),
        style: const TextStyle(fontSize: 10, color: Colors.white),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isVoiceMessage = widget.audioPath != null;
    final isImageMessage = widget.imagePath != null;
    final isVideoMessage = widget.videoPath != null;
    final isMedia = isImageMessage || isVideoMessage;

    double mediaSize = 200.0;

    Widget messageContent;

    if (isVoiceMessage) {
      messageContent = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
            color: Colors.white,
            onPressed: _togglePlayback,
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 30,
            width: 100,
            child: CustomPaint(
              painter: WaveformPainter(_waveData),
            ),
          ),
        ],
      );
    } else if (isImageMessage) {
      messageContent = GestureDetector(
        onTap: () => widget.onImageTap?.call(widget.imagePath!),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(widget.imagePath!),
                width: mediaSize,
                // height: mediaSize,
                fit: BoxFit.cover,
              ),
            ),
            Positioned(
              bottom: 6,
              right: 6,
              child: _buildStatusOverlay(),
            ),
          ],
        ),
      );
    } else if (isVideoMessage) {
      messageContent = GestureDetector(
        onTap: () => widget.onVideoTap?.call(widget.videoPath!),
        child: Stack(
          alignment: Alignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: _videoThumbnail != null
                  ? Image.memory(
                      _videoThumbnail!,
                      width: mediaSize,
                      // height: mediaSize,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      width: mediaSize,
                      // height: mediaSize,
                      color: Colors.grey[800],
                      child: const Center(child: CircularProgressIndicator()),
                    ),
            ),
            Icon(
              Icons.play_circle_fill,
              size: 40,
              color: Colors.white.withOpacity(0.85),
            ),
            Positioned(
              bottom: 6,
              right: 6,
              child: _buildStatusOverlay(),
            ),
          ],
        ),
      );
    } else {
      messageContent = Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            widget.message ?? "",
            style: const TextStyle(fontSize: 15, color: Colors.white),
          ),
          if (widget.isSender && widget.status != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                _getStatusText(widget.status),
                style: const TextStyle(fontSize: 11, color: Colors.white70),
              ),
            ),
        ],
      );
    }

    return Align(
      alignment:
          widget.isSender ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        padding: isMedia
            ? const EdgeInsets.symmetric(horizontal: 4, vertical: 4)
            : const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.6,
        ),
        decoration: BoxDecoration(
          color: widget.isSender
              ? const Color(0xFFAF47D2).withOpacity(0.2)
              : const Color(0xFFAF47D2),
          borderRadius: BorderRadius.only(
            bottomLeft: const Radius.circular(12),
            bottomRight: const Radius.circular(12),
            topLeft: Radius.circular(widget.isSender ? 12 : 0),
            topRight: Radius.circular(widget.isSender ? 0 : 12),
          ),
        ),
        child: messageContent,
      ),
    );
  }
}