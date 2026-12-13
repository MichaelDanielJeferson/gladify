import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import 'package:flutter_video_info/flutter_video_info.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'w_a_u_c_p/box_tagar.dart';
import 'w_a_u_c_p/input_title.dart';
import '../../widgets/button/btn_primary.dart';
import '../../widgets/text/app_text_style.dart';
import '../../../routes.dart';
import '../../../state/upload_queue_provider.dart';

class PrepareContentPage extends StatefulWidget {
  final File videoFile;
  final Uint8List? thumbnail;

  const PrepareContentPage({
    Key? key,
    required this.videoFile,
    this.thumbnail,
  }) : super(key: key);

  @override
  _PrepareContentState createState() => _PrepareContentState();
}

class _PrepareContentState extends State<PrepareContentPage> {
  final TextEditingController _textTitleController = TextEditingController();
  final FlutterVideoInfo _videoInfo = FlutterVideoInfo();
  late final VideoController _videoController;
  List<String> selectedHashtags = [];
  late final Player _player;
  bool _isUploading = false;
  bool _isReady = false;
  bool _isPaused = false;
  int? _videoWidth;
  int? _videoHeight;
  int? _videoDuration; 

  @override
  void initState() {
    super.initState();
    _initVideo();
    _loadVideoMetadata();
  }

  Future<void> _loadVideoMetadata() async {
    try {
      final info = await _videoInfo.getVideoInfo(widget.videoFile.path);
      if (info == null) {
        debugPrint('VIDEO INFO: null');
        return;
      }
      debugPrint('VIDEO INFO -> width: ${info.width}, '
          'height: ${info.height}, duration: ${info.duration}');

      if (!mounted) return;
      setState(() {
        _videoWidth = info.width;
        _videoHeight = info.height;
        // info.duration dalam milliseconds -> konversi ke detik
        _videoDuration = info.duration != null
            ? (info.duration! / 1000).round()
            : null;
      });
    } catch (e) {
      debugPrint('Error load video metadata: $e');
    }
  }

  Future<void> _initVideo() async {
    try {
      _player = Player();
      _videoController = VideoController(_player);

      _player.stream.playing.listen((playing) {
        if (!mounted) return;
        setState(() {
          _isPaused = !playing;
        });
      });

      _player.stream.error.listen((error) {
        debugPrint('MEDIA_KIT ERROR: $error');
      });

      await _player.open(
        Media(widget.videoFile.uri.toString()),
        play: true,
      );

      await _player.setPlaylistMode(PlaylistMode.loop);

      if (!mounted) return;
      setState(() {
        _isReady = true;
        _isPaused = false;
      });
    } catch (e) {
      debugPrint('Error init video: $e');
    }
  }

  void _togglePlayPause() {
    _player.playOrPause();
  }

  /// Validasi dilakukan secara sinkron (instan, tanpa menunggu I/O apapun),
  /// jadi tombol upload bisa langsung memvalidasi lalu berpindah halaman
  /// tanpa jeda. Proses penyalinan file & upload sesungguhnya berjalan di
  /// background lewat UploadQueueProvider, statusnya ditampilkan di
  /// notifikasi sistem (lihat UploadNotifier.preparing()).
  void _publishContent() {
    if (_isUploading) return;
    if (_videoWidth == null || _videoHeight == null || _videoDuration == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Metadata video belum siap. Coba beberapa saat lagi.'),
        ),
      );
      return;
    }
    if (widget.thumbnail == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Thumbnail video tidak tersedia.')),
      );
      return;
    }

    setState(() => _isUploading = true); // cegah double-tap sesaat sebelum navigasi

    // Ambil referensi provider SEBELUM navigasi, karena context halaman ini
    // akan tidak valid lagi setelah di-pop.
    final uploadQueue = context.read<UploadQueueProvider>();
    final videoFile = widget.videoFile;
    final thumbnail = widget.thumbnail!;
    final description = _textTitleController.text.trim();
    final tags = List<String>.from(selectedHashtags);
    final width = _videoWidth!;
    final height = _videoHeight!;
    final duration = _videoDuration!;

    // Langsung kembali ke halaman utama -- TIDAK menunggu proses penyalinan
    // file maupun upload selesai.
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.mainPage,
      (route) => false,
    );

    // Fire-and-forget: proses penyalinan file (bisa beberapa detik untuk
    // video besar) dan upload berjalan di background. Selama penyalinan,
    // banner "Menyiapkan video" tampil singkat di notifikasi sistem, lalu
    // digantikan notifikasi progress upload begitu upload benar-benar mulai.
    uploadQueue.enqueue(
      videoFile: videoFile,
      thumbnail: thumbnail,
      description: description,
      tags: tags,
      width: width,
      height: height,
      duration: duration,
    );
  }

  Widget _buildVideoPlayer(double availableHeight, bool isKeyboardVisible) {
    // Cek apakah video sudah siap dirender
    final videoWidth = _player.state.width;
    final videoHeight = _player.state.height;
    final videoReady = _isReady &&
        videoWidth != null &&
        videoHeight != null &&
        videoWidth > 0 &&
        videoHeight > 0;

    return GestureDetector(
      onTap: videoReady ? _togglePlayPause : null,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            curve: Curves.linear,
            width: isKeyboardVisible ? availableHeight * 0.3 : 200,
            height: isKeyboardVisible ? availableHeight * 0.5 : 350,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Placeholder: thumbnail kalau ada, kalau tidak spinner
                  if (!videoReady)
                    widget.thumbnail != null
                        ? Image.memory(
                            widget.thumbnail!,
                            fit: BoxFit.cover,
                          )
                        : const Center(child: CircularProgressIndicator()),

                  // Video sebenarnya (di balik placeholder)
                  if (videoReady)
                    Center(
                      child: AspectRatio(
                        aspectRatio: videoWidth / videoHeight,
                        child: Video(
                          controller: _videoController,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),

                  // Overlay loading kecil di atas thumbnail
                  if (!videoReady)
                    Positioned(
                      bottom: 12,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Memuat video...',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                  // Overlay pause
                  if (videoReady && _isPaused)
                    Container(
                      margin: EdgeInsets.all(60),
                      decoration: const BoxDecoration(
                        color: Colors.black45,
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(12),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        size: 40,
                        color: Colors.white,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _player.dispose();
    _textTitleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final isKeyboardVisible = keyboardHeight > 0;
    final availableHeight = MediaQuery.of(context).size.height - keyboardHeight;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.upload,
          style: AppTextStyle.text17bold,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          reverse: true,
          child: Column(
            children: [
              const SizedBox(height: 10),
              Center(
                child: _buildVideoPlayer(
                  availableHeight,
                  isKeyboardVisible,
                ),
              ),
              const SizedBox(height: 20),
              InputTitle(
                controller: _textTitleController,
                hintText: AppLocalizations.of(context)!.addTitle,
                maxLength: 200,
              ),
              const SizedBox(height: 20),
              TagarBox(
                hashtags: selectedHashtags,
                subtitle: AppLocalizations.of(context)!.addHtyv,
                onDelete: (tag) {
                  setState(() {
                    selectedHashtags.remove(tag);
                  });
                },
                onAdd: () async {
                  final result = await Navigator.pushNamed(
                    context,
                    AppRoutes.addTagarPage,
                  );
                  if (result != null && result is List<String>) {
                    setState(() {
                      selectedHashtags = result;
                    });
                  }
                },
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: BtnPrimary(
                  text: _isUploading
                      ? 'Uploading...'
                      : AppLocalizations.of(context)!.upload,
                  onPressed: _isUploading ? () {} : _publishContent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}