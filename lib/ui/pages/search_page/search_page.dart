// // lib/ui/pages/search_page/search_page.dart

// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:gladify/l10n/generated/app_localizations.dart';
// import 'w_a_s_p/btn_search.dart';
// import '../../widgets/box/content_grid.dart';
// import '../../widgets/button/btn_provid.dart';
// import '../../../routes.dart';
// import '../../../state/explore_provider.dart';

// class SearchPage extends StatelessWidget {
//   const SearchPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Padding(
//         padding: const EdgeInsets.only(top: 45.0),
//         child: Column(
//           children: [
//             Row(
//               children: [
//                 const SizedBox(width: 20),
//                 BtnSearch(
//                   onPressed: () => Navigator.pushNamed(
//                     context,
//                     AppRoutes.recommendationPage
//                   ),
//                   label: AppLocalizations.of(context)!.src
//                 ),
//                 const SizedBox(width: 20),
//               ],
//             ),
//             Expanded(child: _buildContentCard(context)),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildContentCard(BuildContext context) {
//     final explore = context.watch<ExploreProvider>();
//     final videos = explore.videos;

//     if (videos.isEmpty && explore.isLoading) {
//       return const Center(child: CircularProgressIndicator());
//     }

//     if (videos.isEmpty && explore.error != null) {
//       return Center(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Text('Error : ${explore.error}', textAlign: TextAlign.center),
//             const SizedBox(height: 12),
//             TextButton(
//               onPressed: () => context.read<ExploreProvider>().refresh(),
//               child: const Text('Coba lagi'),
//             ),
//           ],
//         ),
//       );
//     }

//     if (videos.isEmpty) {
//       return Center(child: Text(AppLocalizations.of(context)!.emptydata));
//     }

//     return ContentGrid(
//       childAspectRatio: 0.435,
//       itemCount: videos.length,
//       itemBuilder: (context, index) {
//         final item = videos[index];
//         return BtnProvid(
//           onTap: () async {
//             final provider = context.read<ExploreProvider>();
//             provider.ensureDownloaded(index);
//             if (!context.mounted) return;

//             final freshMaps = provider.videoMaps;

//             debugPrint('========== SEARCHPAGE PUSH ==========');
//             debugPrint('Index: $index');
//             for (var i = 0; i < freshMaps.length; i++) {
//               final m = freshMaps[i];
//               final ownerMap = m['owner'] as Map?;
//               debugPrint('#$i id=${m['id']} '
//                   'ownerId=${m['ownerId']} '
//                   'top.isFollowed=${m['isFollowed']} '
//                   'owner.isFollowed=${ownerMap?['isFollowed']}');
//             }
//             debugPrint('=====================================');

//             Navigator.pushNamed(
//               context,
//               AppRoutes.videoPage,
//               arguments: {
//                 'videos': freshMaps,
//                 'initialIndex': index,
//               },
//             );
//           },
//           videoLayout: VideoLayoutType.feed,
//           thumbnailUrl: item.thumbnailUrl,
//           aspectRatio: item.aspectRatio > 0 ? item.aspectRatio : null,
//           videoDess: item.description,
//           profilUrl: item.owner.photoUrl,
//           userName: item.owner.username,
//           numberLikes: item.likeCount,
//         );
//       },
//     );
//   }
// }






// lib/ui/pages/search_page/search_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import 'w_a_s_p/btn_search.dart';
import '../../widgets/box/content_grid.dart';
import '../../widgets/button/btn_provid.dart';
import '../../../routes.dart';
import '../../../state/explore_provider.dart';
import '../../../state/popular_tags_provider.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.only(top: 45.0),
        child: Column(
          children: [
            Row(
              children: [
                const SizedBox(width: 20),
                BtnSearch(
                  onPressed: () {
                    // 1. Trigger load taggar di background (tanpa await).
                    context.read<PopularTagsProvider>().load();

                    // 2. Langsung navigate ke RecommendationPage.
                    Navigator.pushNamed(
                      context,
                      AppRoutes.recommendationPage,
                    );
                  },
                  label: AppLocalizations.of(context)!.src,
                ),
                const SizedBox(width: 20),
              ],
            ),
            Expanded(child: _buildContentCard(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildContentCard(BuildContext context) {
    final explore = context.watch<ExploreProvider>();
    final videos = explore.videos;

    if (videos.isEmpty && explore.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (videos.isEmpty && explore.error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Error : ${explore.error}', textAlign: TextAlign.center),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => context.read<ExploreProvider>().refresh(),
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      );
    }

    if (videos.isEmpty) {
      return Center(child: Text(AppLocalizations.of(context)!.emptydata));
    }

    return ContentGrid(
      childAspectRatio: 0.435,
      itemCount: videos.length,
      itemBuilder: (context, index) {
        final item = videos[index];
        return BtnProvid(
          onTap: () async {
            final provider = context.read<ExploreProvider>();
            provider.ensureDownloaded(index);
            if (!context.mounted) return;

            final freshMaps = provider.videoMaps;

            debugPrint('========== SEARCHPAGE PUSH ==========');
            debugPrint('Index: $index');
            for (var i = 0; i < freshMaps.length; i++) {
              final m = freshMaps[i];
              final ownerMap = m['owner'] as Map?;
              debugPrint('#$i id=${m['id']} '
                  'ownerId=${m['ownerId']} '
                  'top.isFollowed=${m['isFollowed']} '
                  'owner.isFollowed=${ownerMap?['isFollowed']}');
            }
            debugPrint('=====================================');

            Navigator.pushNamed(
              context,
              AppRoutes.videoPage,
              arguments: {
                'videos': freshMaps,
                'initialIndex': index,
              },
            );
          },
          videoLayout: VideoLayoutType.feed,
          thumbnailUrl: item.thumbnailUrl,
          aspectRatio: item.aspectRatio > 0 ? item.aspectRatio : null,
          videoDess: item.description,
          profilUrl: item.owner.photoUrl,
          userName: item.owner.username,
          numberLikes: item.likeCount,
        );
      },
    );
  }
}