// import 'package:flutter/material.dart';
// import '../../widgets/button/btn_icon.dart';
// import 'w_a_s_p/btn_search.dart';

// class PopularVideoPage extends StatefulWidget {
//   @override
//   _PopularState createState() => _PopularState();
// }

// class _PopularState extends State<PopularVideoPage> {
//   String _tag = '';

//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     final args = ModalRoute.of(context)?.settings.arguments;
//     if (args is String) {
//       _tag = args;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Padding(
//         padding: const EdgeInsets.only(top: 41.0),
//         child: Column(
//           children: [
//             Row(
//               children: [
//                 BtnIcon(
//                   padding: const EdgeInsets.all(10),
//                   onPressed: () => Navigator.pop(context),
//                   icon: Icons.arrow_back,
//                 ),
//                 const SizedBox(width: 5),
//                 BtnSearch(
//                   onPressed: () {
//                     // TODO: aksi saat tombol search ditekan
//                   },
//                   label: _tag,
//                 ),
//                 const SizedBox(width: 20),
//               ],
//             ),
//             Expanded(child: _buildVideoPopular())
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildVideoPopular() {
//     return Center(
//       child: Text('Data Video kosong, disini Kartu video'),
//     );
//   }
// }





import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import '../../widgets/box/content_grid.dart';
import '../../widgets/button/btn_icon.dart';
import '../../widgets/button/btn_provid.dart';
import 'w_a_s_p/btn_search.dart';
import '../../../routes.dart';
import '../../../state/popular_video_provider.dart';
import '../profile_page/profile_page.dart'; // ProfileSource

class PopularVideoPage extends StatefulWidget {
  const PopularVideoPage({super.key});

  @override
  State<PopularVideoPage> createState() => _PopularVideoPageState();
}

class _PopularVideoPageState extends State<PopularVideoPage> {
  String _tag = '';
  bool _argsResolved = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_argsResolved) return;

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is String && args.trim().isNotEmpty) {
      _tag = args.trim();
    }

    // Fallback: jika halaman dibuka tanpa trigger dari RecommendationPage
    // (mis. deep link), trigger load di sini TANPA force agar tidak menimpa
    // fetch yang sedang berjalan.
    if (_tag.isNotEmpty) {
      final provider = context.read<PopularVideoProvider>();
      if (provider.tag != _tag) {
        // ignore: discarded_futures
        provider.loadFirst(_tag);
      }
    }
    _argsResolved = true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.only(top: 41.0),
        child: Column(
          children: [
            Row(
              children: [
                BtnIcon(
                  padding: const EdgeInsets.all(10),
                  onPressed: () => Navigator.pop(context),
                  icon: Icons.arrow_back,
                ),
                const SizedBox(width: 5),
                BtnSearch(
                  onPressed: () => Navigator.pop(context),
                  label: _tag,
                ),
                const SizedBox(width: 20),
              ],
            ),
            Expanded(child: _buildVideoPopular()),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoPopular() {
    final provider = context.watch<PopularVideoProvider>();

    if (_tag.isEmpty) {
      return Center(
        child: Text(
          AppLocalizations.of(context)?.emptydata ?? 'Tidak ada data',
        ),
      );
    }

    if (provider.isLoading && provider.videos.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null && provider.videos.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Gagal memuat video',
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(provider.error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () =>
                    context.read<PopularVideoProvider>().refresh(),
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (provider.videos.isEmpty) {
      return Center(
        child: Text(
          AppLocalizations.of(context)?.emptydata ?? 'Tidak ada data',
        ),
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notif) {
        if (notif.metrics.pixels >= notif.metrics.maxScrollExtent - 300) {
          final p = context.read<PopularVideoProvider>();
          if (p.hasMore && !p.isLoading) {
            // ignore: discarded_futures
            p.loadMore();
          }
        }
        return false;
      },
      child: RefreshIndicator(
        onRefresh: () => context.read<PopularVideoProvider>().refresh(),
        child: ContentGrid(
          childAspectRatio: 0.435,
          itemCount: provider.videos.length,
          itemBuilder: (context, index) {
            final item = provider.videos[index];
            final owner = item['owner'];
            final ownerMap = owner is Map ? owner : const {};

            return BtnProvid(
              onTap: () {
                // Kirim SELURUH list video (bukan hanya satu) agar VideoPage
                // bisa swipe ke video lain dalam daftar yang sama.
                // Sertakan juga source & fromPage agar VideoPage tahu
                // konteksnya.
                Navigator.pushNamed(
                  context,
                  AppRoutes.videoPage,
                  arguments: {
                    'videos':
                        List<Map<String, dynamic>>.from(provider.videos),
                    'initialIndex': index,
                    'source': ProfileSource.search,
                    'fromPage': 'popularVideo',
                  },
                );
              },
              videoLayout: VideoLayoutType.feed,
              thumbnailUrl: item['thumbnailUrl']?.toString() ?? '',
              aspectRatio: (item['aspectRatio'] is num)
                  ? (item['aspectRatio'] as num).toDouble()
                  : null,
              videoDess: item['description']?.toString() ?? '',
              profilUrl: ownerMap['photoUrl']?.toString() ?? '',
              userName: ownerMap['username']?.toString() ?? '',
              numberLikes: (item['likeCount'] is num)
                  ? (item['likeCount'] as num).toInt()
                  : 0,
            );
          },
        ),
      ),
    );
  }
}