import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import 'w_a_u_c_p/prepare_content_args.dart';
import '../../widgets/text/app_text_style.dart';
import '../../widgets/button/btn_mini.dart';
import '../../../routes.dart';
import '../../../services/video/video_gallery_session.dart';

class ChooseVideo extends StatefulWidget {
  const ChooseVideo({Key? key}) : super(key: key);

  @override
  State<ChooseVideo> createState() => _ChooseVideoState();
}

class _ChooseVideoState extends State<ChooseVideo> {
  final ScrollController _scrollController = ScrollController();
  final Map<String, Uint8List?> _thumbnails = {};
  bool get _hasSelected => _selectedItem != null;
  CachedVideoItem? _selectedItem;
  Uint8List? _selectedPreview;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _generateMissingThumbnails();
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 400) {
      final session = VideoGallerySession.instance;
      if (!session.isLoadingMore && session.hasMore) {
        session.loadNextBatch().then((_) {
          if (!mounted) return;
          _generateMissingThumbnails();
          _maybeAutoSelect();
        });
      }
    }
  }

  Future<void> _generateMissingThumbnails() async {
    final session = VideoGallerySession.instance;
    for (final item in session.items) {
      if (_thumbnails.containsKey(item.file.path)) {
        continue;
      }
      await _generateThumbnail(item);
      if (!mounted) return;
    }
    _maybeAutoSelect();
  }

  Future<void> _generateThumbnail(CachedVideoItem item) async {
    try {
      final thumb = await VideoThumbnail.thumbnailData(
        video: item.file.path,
        imageFormat: ImageFormat.JPEG,
        maxWidth: 300,
        quality: 60,
      );
      if (!mounted) return;
      setState(() {
        _thumbnails[item.file.path] = thumb;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _thumbnails[item.file.path] = null;
      });
    }
  }

  void _maybeAutoSelect() {
    if (_selectedItem != null) return;
    final session = VideoGallerySession.instance;
    if (session.items.isEmpty) return;
    for (final item in session.items) {
      final thumb = _thumbnails[item.file.path];
      if (thumb == null) continue;
      setState(() {
        _selectedItem = item;
        _selectedPreview = thumb;
      });
      return;
    }
  }

  Future<void> _selectVideo(CachedVideoItem item) async {
    var thumb = _thumbnails[item.file.path];
    if (thumb == null) {
      await _generateThumbnail(item);
      thumb = _thumbnails[item.file.path];
    }
    if (!mounted) return;
    setState(() {
      _selectedItem = item;
      _selectedPreview = thumb;
    });
  }

  Future<void> _openEditor() async {
    final item = _selectedItem;
    if (item == null) return;
    Navigator.pushNamed(
      context,
      AppRoutes.prepareContentPage,
      arguments: PrepareContentArgs(
        file: item.file,
        thumbnail: _selectedPreview,
      ),
    );
  }

  Widget _buildPreview() {
    if (_selectedPreview == null) {
      return Container(
        height: 250,
        width: 200,
        color: Colors.black12,
        child: Center(
          child: Text(AppLocalizations.of(context)!.seVid),
        ),
      );
    }
    return Container(
      height: 250,
      width: 150,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: MemoryImage(_selectedPreview!),
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remain = seconds % 60;
    return '$minutes:${remain.toString().padLeft(2, '0')}';
  }

  Widget _buildGrid() {
    return Consumer<VideoGallerySession>(
      builder: (context, session, _) {
        if (!session.isInitialized && session.items.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (session.items.isEmpty) {
          return Center(
            child: Text(AppLocalizations.of(context)!.seVid),
          );
        }
        final items = session.items;
        final showLoader = session.isLoadingMore || session.hasMore;
        return GridView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.all(4),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 4,
            mainAxisSpacing: 4,
          ),
          itemCount: items.length + (showLoader ? 3 : 0),
          itemBuilder: (context, index) {
            if (index >= items.length) {
              return const Center(child: CircularProgressIndicator());
            }
            final item = items[index];
            final thumb = _thumbnails[item.file.path];
            final isSelected = identical(item, _selectedItem);
            return GestureDetector(
              onTap: () => _selectVideo(item),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                decoration: BoxDecoration(
                  border: isSelected
                      ? Border.all(color: Colors.white, width: 2)
                      : null,
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (thumb != null)
                      Image.memory(thumb, fit: BoxFit.cover)
                    else
                      const Center(child: CircularProgressIndicator()),
                    Positioned(
                      bottom: 4,
                      right: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          _formatDuration(item.asset.duration),
                          style: AppTextStyle.text12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.selVideo,
          style: AppTextStyle.text18bold,
        ),
        actions: [
          BtnMini(
            text: AppLocalizations.of(context)!.next,
            onPressed: _hasSelected ? _openEditor : () {},
          ),
        ],
      ),
      body: Column(
        children: [
          _buildPreview(),
          const SizedBox(height: 6),
          Expanded(child: _buildGrid()),
        ],
      ),
    );
  }
}