import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';

class MediaGridTemplate extends StatelessWidget {
  final List<AssetEntity> assets;
  final Function(AssetEntity) onTap;

  const MediaGridTemplate({
    Key? key,
    required this.assets,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 4.0,
          crossAxisSpacing: 4.0,
          childAspectRatio: 1,
        ),
        itemCount: assets.length,
        itemBuilder: (context, index) {
          final asset = assets[index];

          return GestureDetector(
            onTap: () => onTap(asset),
            child: FutureBuilder<Uint8List?>(
              future: asset.thumbnailData,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done &&
                    snapshot.hasData) {
                  return Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      image: DecorationImage(
                        image: MemoryImage(snapshot.data!),
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                } else {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[800],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                }
              },
            ),
          );
        },
      ),
    );
  }
}





// ===================== CARA PAKAI =====================
/*

// 1. Ambil data
List<AssetEntity> images = await GalleryService.getImages();
List<AssetEntity> videos = await GalleryService.getVideos();

// 2. Tampilkan grid
MediaGridTemplate(
  assets: images, // atau videos
  onTap: (asset) async {
    final file = await asset.file;
    if (file != null) {
      print(file.path);
    }
  },
)

*/
