import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import '../profile_page.dart';
import '../../../widgets/box/content_grid.dart';
import '../../../widgets/button/btn_provid.dart';
import '../../../../routes.dart';

class VideoListGrid extends StatelessWidget {
  final List<Map<String, dynamic>> videos;
  final bool isLoading;
  final String? error;
  final VoidCallback? onRetry;
  final ProfileSource source;
  final String fromPage;

  const VideoListGrid({
    super.key,
    required this.videos,
    required this.source,
    required this.fromPage,
    this.isLoading = false,
    this.error,
    this.onRetry,
  });

  void _onVideoTap(BuildContext context, int index) {
    Navigator.pushNamed(
      context,
      AppRoutes.videoPage,
      arguments: {
        'videos': videos,
        'initialIndex': index,
        'source': source,
        'fromPage': fromPage,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (videos.isEmpty) {
      if (isLoading) {
        return const Center(child: CircularProgressIndicator());
      }
      if (error != null) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(error!, textAlign: TextAlign.center),
              const SizedBox(height: 10),
              if (onRetry != null)
                ElevatedButton(
                  onPressed: onRetry,
                  child: const Text('Coba Lagi'),
                ),
            ],
          ),
        );
      }
      return Center(child: Text(AppLocalizations.of(context)!.emptydata));
    }

    return ContentGrid(
      itemCount: videos.length,
      itemBuilder: (context, index) {
        final item = videos[index];
        return BtnProvid(
          onTap: () => _onVideoTap(context, index),
          videoLayout: VideoLayoutType.simple,
          thumbnailUrl: item['thumbnailUrl']?.toString(),
          numberViewer: item['viewer'],
          numberLikes: item['like'],
        );
      },
    );
  }
}