import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'dart:io';
import '../box/media_grid_template.dart';
import '../widget_lain/gallery_service.dart';

class MediaPickerWidget extends StatefulWidget {
  final Function(File) onMediaPicked;

  MediaPickerWidget({required this.onMediaPicked});

  @override
  _MediaPickerWidgetState createState() => _MediaPickerWidgetState();
}

class _MediaPickerWidgetState extends State<MediaPickerWidget> {
  late PageController _pageController;
  int _selectedIndex = 0;
  List<AssetEntity> _images = [];
  List<AssetEntity> _videos = [];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _loadMedia();
  }

  Future<void> _loadMedia() async {
    final images = await GalleryService.getImages();
    final videos = await GalleryService.getVideos();

    setState(() {
      _images = images;
      _videos = videos;
    });
  }

  void _onPageChanged(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _onItemPress(int index) {
    _pageController.animateToPage(index, duration: Duration(milliseconds: 300), curve: Curves.easeInOut);
    setState(() {
      _selectedIndex = index;
    });
  }

  Future<void> _sendAsset(AssetEntity asset) async {
    final file = await asset.file;
    if (file != null) {
      widget.onMediaPicked(file);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFF075AA).withOpacity(0.2), 
              Color(0xFFAF47D2).withOpacity(0.2), 
              Color(0xFFFFD700).withOpacity(0.2)
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Container(
              color: Colors.white,
              height: 3,
              width: 40,
              margin: EdgeInsets.only(top: 10),
            ),
            Container(
              height: 40,
              child: Stack(
                children: [
                  AnimatedPositioned(
                    duration: Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    bottom: 0,
                    left: MediaQuery.of(context).size.width / 2 * _selectedIndex,
                    width: MediaQuery.of(context).size.width / 2,
                    child: Container(
                      height: 1,
                      color: Colors.grey[600],
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      IconButton(
                        icon: Icon(Icons.image_outlined, color: _selectedIndex == 0 ? Colors.white : Colors.grey,),
                        onPressed: () => _onItemPress(0),
                      ),
                      IconButton(
                        icon: Icon(Icons.video_collection_outlined, color: _selectedIndex == 1 ? Colors.white : Colors.grey,),
                        onPressed: () => _onItemPress(1),
                      )
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: _onPageChanged,
                children: [
                  _buildImageFromGalleryPage(),
                  _buildVideoFromGalleryPage(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageFromGalleryPage() {
    return MediaGridTemplate(
      assets: _images,
      onTap: (asset) => _sendAsset(asset),
    );
  }

  Widget _buildVideoFromGalleryPage() {
    return MediaGridTemplate(
      assets: _videos,
      onTap: (asset) => _sendAsset(asset),
    );
  }
}
