import 'package:photo_manager/photo_manager.dart';

class GalleryService {
  /// Ambil semua gambar
  static Future<List<AssetEntity>> getImages() async {
    final permission = await PhotoManager.requestPermissionExtend();

    if (permission.isAuth || permission.hasAccess) {
      final albums = await PhotoManager.getAssetPathList(
        type: RequestType.image,
      );

      List<AssetEntity> images = [];

      for (var album in albums) {
        final result = await album.getAssetListPaged(page: 0, size: 100);
        images.addAll(result);
      }

      return images;
    } else {
      PhotoManager.openSetting();
      return [];
    }
  }

  /// Ambil semua video
  static Future<List<AssetEntity>> getVideos() async {
    final permission = await PhotoManager.requestPermissionExtend();

    if (permission.isAuth || permission.hasAccess) {
      final albums = await PhotoManager.getAssetPathList(
        type: RequestType.video,
      );

      List<AssetEntity> videos = [];

      for (var album in albums) {
        final result = await album.getAssetListPaged(page: 0, size: 100);
        videos.addAll(result);
      }

      return videos;
    } else {
      PhotoManager.openSetting();
      return [];
    }
  }
}