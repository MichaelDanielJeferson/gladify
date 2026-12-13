import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import '../profile_page.dart';
import '../../../widgets/box/content_grid.dart';
import '../../../widgets/button/btn_provid.dart';
import '../../../../routes.dart';

class VideoFutureGrid extends StatelessWidget {
  final Future<List<Map<String, dynamic>>> future;
  final ProfileSource source;
  final String fromPage;

  const VideoFutureGrid({
    super.key,
    required this.future,
    required this.source,
    required this.fromPage,
  });

  void onVideoTap(
    BuildContext context, {
    required List<Map<String, dynamic>> videos,
    required int index,
    required ProfileSource source,
    required String fromPage,
  }) {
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
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Text('Error : ${snapshot.error}'),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Text(AppLocalizations.of(context)!.emptydata),
          );
        }

        final videos = snapshot.data!;

        return ContentGrid(
          itemCount: videos.length,
          itemBuilder: (context, index) {
            final item = videos[index];

            return BtnProvid(
              onTap: () => onVideoTap(
                context,
                videos: videos,
                index: index,
                source: source,
                fromPage: fromPage,
              ),
              videoLayout: VideoLayoutType.simple,
              thumbnailUrl: item['thumbnailUrl']?.toString(),
              numberViewer: item['viewer'],
              numberLikes: item['like'],
            );
          },
        );
      },
    );
  }
}