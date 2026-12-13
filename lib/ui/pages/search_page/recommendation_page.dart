// import 'package:flutter/material.dart';
// import 'package:gladify/l10n/generated/app_localizations.dart';
// import '../../widgets/box_input/search_box.dart';
// import '../../widgets/button/btn_icon.dart';
// import '../../widgets/button/btn_title_hashtag.dart';
// import '../../widgets/text/app_text_style.dart';
// import '../../widgets/widget_lain/format_number.dart';
// import '../../widgets/button/btn_inkwell.dart';
// import '../profile_page/profile_page.dart';
// import '../../../routes.dart';

// class RecommendationPage extends StatefulWidget {
//   @override
//   _RecommState createState() => _RecommState();
// }

// class _RecommState extends State<RecommendationPage> {
//   final FocusNode _searchFocusNode = FocusNode();
//   final TextEditingController _searchController = TextEditingController();
//   final List<Map<String, dynamic>> _tags = [
//     {"taggar": "#flutter", "count": 40000},
//     {"taggar": "#dart", "count": 35000},
//     {"taggar": "#mobiledev", "count": 30000},
//     {"taggar": "#uiux", "count": 25000},
//     {"taggar": "#coding", "count": 20000},
//     {"taggar": "#technology", "count": 15000},
//     {"taggar": "#startup", "count": 10000},
//     {"taggar": "#design", "count": 5000},
//   ];

//   final List<Map<String, dynamic>> _accounts = [
//     {
//       "profile": "https://i.pravatar.cc/150?img=1",
//       "name": "John Doe",
//       "bio": "Pengusaha"
//     },
//     {
//       "profile": "https://i.pravatar.cc/150?img=2",
//       "name": "Jane Smith",
//       "bio": "have fun bersama"
//     },
//     {
//       "profile": "https://i.pravatar.cc/150?img=3",
//       "name": "Flutter Developer",
//       "bio": "pembasket sombong"
//     },
//     {
//       "profile": "https://i.pravatar.cc/150?img=4",
//       "name": "Dart Master",
//       "bio": "Dokter sombong"
//     },
//     {
//       "profile": "https://i.pravatar.cc/150?img=5",
//       "name": "UI/UX Designer",
//       "bio": "#Floger"
//     },
//     {
//       "profile": "https://i.pravatar.cc/150?img=6",
//       "name": "Coding Ninja",
//       "bio": "CEO | Founder Gladify"
//     },
//     {
//       "profile": "https://i.pravatar.cc/150?img=7",
//       "name": "Tech Guru",
//       "bio": "Jombol"
//     },
//     {
//       "profile": "https://i.pravatar.cc/150?img=8",
//       "name": "Startup Founder",
//       "bio": "Fhasion Man"
//     },
//   ];

//   String _query = "";

//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _searchFocusNode.requestFocus();
//     });
//     _searchController.addListener(_onSearchChanged);
//   }

//   void _onSearchChanged() {
//     setState(() {
//       _query = _searchController.text.trim();
//     });
//   }

//   @override
//   void dispose() {
//     _searchController.removeListener(_onSearchChanged);
//     _searchFocusNode.dispose();
//     _searchController.dispose();
//     super.dispose();
//   }

//   List<Map<String, dynamic>> get _filteredAccounts {
//     if (_query.isEmpty) return [];
//     final q = _query.toLowerCase();
//     return _accounts.where((account) {
//       final name = (account["name"] ?? "").toString().toLowerCase();
//       final username = (account["username"] ?? "").toString().toLowerCase();
//       return name.contains(q) || username.contains(q);
//     }).toList();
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
//                 SearchBox(
//                   controller: _searchController,
//                   focusNode: _searchFocusNode,
//                   hintText: AppLocalizations.of(context)!.src,
//                 ),
//                 const SizedBox(width: 20),
//               ],
//             ),
//             Expanded(
//               child: _query.isEmpty
//                   ? _buildListRecommended()
//                   : _buildAccount(),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildListRecommended() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 20),
//       child: ListView.builder(
//         padding: const EdgeInsets.symmetric(vertical: 8),
//         itemCount: _tags.length + 1,
//         itemBuilder: (context, index) {
//           if (index == 0) {
//             return Padding(
//               padding: const EdgeInsets.only(bottom: 12, left: 12),
//               child: Text(
//                 'Terpopuler',
//                 style: AppTextStyle.text12bold,
//               ),
//             );
//           }
//           final tag = _tags[index - 1];

//           return BtnTitleHashtag(
//             onPressed: () => Navigator.pushNamed(
//               context,
//               AppRoutes.popularVideoPage,
//               arguments: tag["taggar"],
//             ),
//             margin: EdgeInsetsDirectional.only(bottom: 12),
//             child: Row(
//               children: [
//                 Text(tag["taggar"], style: AppTextStyle.text15bold),
//                 Spacer(),
//                 Text(
//                   formatNumber(tag["count"] ?? 0),
//                   style: AppTextStyle.text15gray,
//                 ),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }

//   Widget _buildAccount() {
//     final accounts = _filteredAccounts;
//     if (accounts.isEmpty) {
//       return Center(
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 20),
//           child: Text(
//             'Akun "$_query" tidak ditemukan',
//             style: AppTextStyle.text15gray,
//             textAlign: TextAlign.center,
//           ),
//         ),
//       );
//     }

//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 20),
//       child: ListView.builder(
//         padding: const EdgeInsets.symmetric(vertical: 8),
//         itemCount: accounts.length,
//         itemBuilder: (context, index) {
//           final account = accounts[index];

//           return BtnInkwell(
//             onTap: () => Navigator.pushNamed(context, AppRoutes.profilePage, arguments: ProfileSource.search),
//             child: Padding(
//               padding: const EdgeInsets.symmetric(
//                 vertical: 10,
//                 horizontal: 12,
//               ),
//               child: Row(
//                 children: [
//                   CircleAvatar(
//                     radius: 24,
//                     backgroundImage: NetworkImage(account["profile"]),
//                     backgroundColor: Colors.grey.shade300,
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           account["name"] ?? "",
//                           style: AppTextStyle.text15bold,
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                         const SizedBox(height: 2),
//                         Text(
//                           account["bio"] ?? "",
//                           style: AppTextStyle.text15gray,
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }







import 'dart:async'; // unawaited
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import '../../widgets/box_input/search_box.dart';
import '../../widgets/button/btn_icon.dart';
import '../../widgets/button/btn_title_hashtag.dart';
import '../../widgets/text/app_text_style.dart';
import '../../widgets/widget_lain/format_number.dart';
import '../../widgets/button/btn_inkwell.dart';
import '../profile_page/profile_page.dart';
import '../../../routes.dart';
import '../../../state/popular_tags_provider.dart';
import '../../../state/popular_video_provider.dart';
import '../../../state/search_contact_provider.dart';
import '../../widgets/widget_lain/widget_profile.dart';
import '../../../services/user/user_by_id_service.dart';

class RecommendationPage extends StatefulWidget {
  const RecommendationPage({super.key});

  @override
  _RecommState createState() => _RecommState();
}

class _RecommState extends State<RecommendationPage> {
  final FocusNode _searchFocusNode = FocusNode();
  final TextEditingController _searchController = TextEditingController();

  final UserByIdService _userByIdService = UserByIdService();
  final Set<String> _openingUserIds = <String>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocusNode.requestFocus();
      final popular = context.read<PopularTagsProvider>();
      if (!popular.hasLoaded && !popular.isLoading) {
        popular.load();
      }
    });
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    context
        .read<ContactSearchProvider>()
        .onQueryChanged(_searchController.text);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchFocusNode.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// Flow buka visitor profile:
  /// 1) UserByIdService.getUserById → ensureValidSession + GET /users/{id}
  /// 2) Push ProfilePage mode visitor dengan VisitorProfileData lengkap
  Future<void> _openVisitorProfile(String userId) async {
    final cleanId = userId.trim();
    if (cleanId.isEmpty) return;
    if (_openingUserIds.contains(cleanId)) return;

    setState(() => _openingUserIds.add(cleanId));

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      final user = await _userByIdService.getUserById(cleanId);
      if (!mounted) return;

      navigator.pushNamed(
        AppRoutes.profilePage,
        arguments: ProfilePageArgs(
          source: ProfileSource.search,
          visitorData: VisitorProfileData(
            userId: user.id,
            username: user.username,
            photoUrl: user.photoUrl,
            followerCount: user.followerCount.toString(),
            followingCount: user.followingCount.toString(),
            bio: user.bio,
            links: user.links,
            isFollowed: false,
          ),
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _openingUserIds.remove(cleanId));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final search = context.watch<ContactSearchProvider>();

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
                SearchBox(
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  hintText: AppLocalizations.of(context)!.src,
                ),
                const SizedBox(width: 20),
              ],
            ),
            Expanded(
              child: search.hasQuery
                  ? _buildAccount(search)
                  : _buildListRecommended(),
            ),
          ],
        ),
      ),
    );
  }

  // ── Tagar populer (default state) ──────────────────────────────
  Widget _buildListRecommended() {
    final popular = context.watch<PopularTagsProvider>();
    final tags = popular.tags;
    if (tags.isEmpty && popular.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (tags.isEmpty && popular.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Gagal memuat taggar populer',
                  style: AppTextStyle.text15bold, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(popular.error!,
                  style: AppTextStyle.text15gray, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () =>
                    context.read<PopularTagsProvider>().refresh(),
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }
    if (tags.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Belum ada taggar populer',
                  style: AppTextStyle.text15gray, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () =>
                    context.read<PopularTagsProvider>().refresh(),
                child: const Text('Muat ulang'),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: tags.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12, left: 12),
              child: Text('Terpopuler', style: AppTextStyle.text12bold),
            );
          }
          final tag = tags[index - 1];
          return BtnTitleHashtag(
            onPressed: () => _openPopularVideo('#${tag.tag}'),
            margin: const EdgeInsetsDirectional.only(bottom: 12),
            child: Row(
              children: [
                Text('#${tag.tag}', style: AppTextStyle.text15bold),
                const Spacer(),
                Text(formatNumber(tag.usageCount),
                    style: AppTextStyle.text15gray),
                Text(' Video', style: AppTextStyle.text15gray),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Trigger fetch di background, lalu navigasi instan.
  void _openPopularVideo(String tag) {
    final provider = context.read<PopularVideoProvider>();
    // unawaited: tidak menunggu, UI langsung pindah.
    unawaited(
      provider.loadFirst(tag, force: true).catchError((_) {}),
    );
    Navigator.pushNamed(
      context,
      AppRoutes.popularVideoPage,
      arguments: tag,
    );
  }

  // ── Hasil pencarian kontak ─────────────────────────────────────
  Widget _buildAccount(ContactSearchProvider search) {
    if (search.isLoading && search.results.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (search.status == ContactSearchStatus.error) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Gagal mencari kontak',
                  style: AppTextStyle.text15bold, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(search.error,
                  style: AppTextStyle.text15gray, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.read<ContactSearchProvider>().retry(),
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (search.results.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Akun "${search.query}" tidak ditemukan',
            style: AppTextStyle.text15gray,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: search.results.length,
        itemBuilder: (context, index) {
          final account = search.results[index];
          final isOpening = _openingUserIds.contains(account.id.trim());

          return BtnInkwell(
            onTap: isOpening ? () {} : () => _openVisitorProfile(account.id),
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              child: Row(
                children: [
                  WidgetProfile(
                    imageUrl: account.photoUrl ?? '',
                    size: 37,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          account.username,
                          style: AppTextStyle.text15bold,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (account.bio != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            account.bio ?? '',
                            style: AppTextStyle.text15gray,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (isOpening) ...[
                    const SizedBox(width: 8),
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}