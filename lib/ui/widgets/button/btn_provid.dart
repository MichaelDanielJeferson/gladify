import 'package:flutter/material.dart';
import '../widget_lain/widget_profile.dart';
import '../text/text_ellipsis.dart';
import 'btn_elevated.dart';
import '../text/app_text_style.dart';
import '../widget_lain/format_number.dart';

enum VideoLayoutType {
  feed,
  simple,
}

class BtnProvid extends StatelessWidget {
  final dynamic Function()? onTap;
  final String? images;
  final bool autoPlay;
  final String? thumbnailUrl;
  final double? aspectRatio;
  final String? videoDess;
  final String? profilUrl;
  final String? userName;
  final VideoLayoutType videoLayout;
  final int? numberViewer;
  final int? numberLikes;

  const BtnProvid({
    Key? key,
    this.onTap,
    this.images,
    this.autoPlay = false,
    this.thumbnailUrl,
    this.aspectRatio,
    this.videoDess,
    this.profilUrl,
    this.userName,
    this.videoLayout = VideoLayoutType.feed,
    this.numberViewer,
    this.numberLikes,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BtnElevated(
      onPressed: onTap == null ? null : () => onTap!(),
      borderRadius: BorderRadius.circular(20),
      padding: EdgeInsets.zero,
      child: videoLayout == VideoLayoutType.feed
          ? _buildVideoFeed()
          : _buildVideoSimple(),
    );
  }

  Widget _buildMedia({double? forceRatio}) {
    final ratio = forceRatio ??
        ((aspectRatio != null && aspectRatio! > 0) ? aspectRatio! : 9 / 16);

    return AspectRatio(
      aspectRatio: ratio,
      child: _buildThumbnail(),
    );
  }

  Widget _buildThumbnail() {
    final url = thumbnailUrl;
    final placeholder = Container(color: const Color(0xFF262626));
    if (url == null || url.trim().isEmpty) return placeholder;

    return Image.network(
      url,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return placeholder;
      },
      errorBuilder: (context, error, stack) => placeholder,
    );
  }

  Widget _buildVideoFeed() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF181818),
        borderRadius: BorderRadius.circular(20),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Center(
                child: _buildMedia(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  EllipsisTextWidget(
                    text: videoDess ?? '',
                    maxLines: 2,
                    fontSize: 12,
                    width: 155,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      WidgetProfile(
                        imageUrl: profilUrl ?? '',
                        size: 25,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: EllipsisTextWidget(
                          text: userName ?? '',
                          maxLines: 1,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 5),
                      const Icon(
                        Icons.favorite_outline,
                        size: 14,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        formatNumber(numberLikes ?? 0),
                        style: AppTextStyle.text12,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoSimple() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        fit: StackFit.expand,
        children: [
          _buildThumbnail(),
          Positioned(
            bottom: 8,
            left: 8,
            right: 8,
            child: Row(
              children: [
                const Icon(
                  Icons.play_arrow_outlined,
                  size: 20,
                  color: Colors.white,
                ),
                Text(
                  formatNumber(numberViewer ?? 0),
                  style: AppTextStyle.text12bold,
                ),
                const SizedBox(width: 10),
                const Icon(
                  Icons.favorite_outline,
                  size: 14,
                  color: Colors.white,
                ),
                const SizedBox(width: 3),
                Text(
                  formatNumber(numberLikes ?? 0),
                  style: AppTextStyle.text12bold,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}