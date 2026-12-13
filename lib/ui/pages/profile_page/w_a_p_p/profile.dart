// import 'package:flutter/material.dart';
// import 'package:gladify/l10n/generated/app_localizations.dart';
// import 'package:url_launcher/url_launcher.dart';
// import '../../../widgets/widget_lain/line_space.dart';
// import '../../../widgets/widget_lain/widget_profile.dart';
// import '../../../widgets/text/app_text_style.dart';
// import '../../../widgets/button/btn_inkwell.dart';

// Widget buildProfile(
//   BuildContext context,
//   String photoProfile,
//   String userName,
//   String followersCount,
//   String followingCount,
//   String bio,
//   List<dynamic> links,
//   VoidCallback onFollowersTap,
//   VoidCallback onFollowingTap,
// ) {
//   return Center(
//     child: Column(
//       children: [
//         WidgetProfile(
//           imageUrl: photoProfile,
//         ),
//         const SizedBox(height: 5),
//         Text(
//           userName,
//           style: AppTextStyle.text17bold,
//         ),
//         const SizedBox(height: 5),
//         Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             BtnInkwell(
//               onTap: onFollowersTap,
//               child: Row(
//                 children: [
//                   Text(
//                     followersCount,
//                     style: AppTextStyle.text16bold,
//                   ),
//                   LineSpace(),
//                   Text(
//                     AppLocalizations.of(context)!.followers,
//                     style: AppTextStyle.text12gray,
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(width: 20),
//             BtnInkwell(
//               onTap: onFollowingTap,
//               child: Row(
//                 children: [
//                   Text(
//                     followingCount,
//                     style: AppTextStyle.text16bold,
//                   ),
//                   LineSpace(),
//                   Text(
//                     AppLocalizations.of(context)!.following,
//                     style: AppTextStyle.text12gray,
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 10),
//         Text(bio, style: AppTextStyle.text15),
//         const SizedBox(height: 10),
//         ...links.map<Widget>((item) {
//         final link = item.toString();
//         if (link.isEmpty) {
//           return const SizedBox.shrink();
//         }
//         return BtnInkwell(
//           onTap: () => openLink(link),
//           child: SizedBox(
//             width: 180,
//             child: Text(
//               link,
//               style: AppTextStyle.text15blue,
//               overflow: TextOverflow.ellipsis,
//               textAlign: TextAlign.center,
//               softWrap: false,
//               maxLines: 1
//             )
//           )
//         );
//       }),
//       ],
//     ),
//   );
// }

// Future<void> openLink(String link) async {
//   final Uri uri = Uri.parse(link);

//   if (!await launchUrl(
//     uri,
//     mode: LaunchMode.externalApplication,
//   )) {
//     throw Exception('Unable to open $link');
//   }
// }






import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../widgets/widget_lain/line_space.dart';
import '../../../widgets/widget_lain/widget_profile.dart';
import '../../../widgets/widget_lain/verfy.dart';
import '../../../widgets/text/app_text_style.dart';
import '../../../widgets/button/btn_inkwell.dart';

Widget buildProfile(
  BuildContext context,
  String photoProfile,
  String userName,
  String followersCount,
  String followingCount,
  String bio,
  List<dynamic> links,
  VoidCallback onFollowersTap,
  VoidCallback onFollowingTap, {
  bool isVerified = false,
}) {
  final validLinks = links
      .map((item) => item.toString().trim())
      .where((link) => link.isNotEmpty)
      .toList();
  final hasBio = bio.trim().isNotEmpty;
  final hasLinks = validLinks.isNotEmpty;

  return Center(
    child: Column(
      children: [
        WidgetProfile(
          imageUrl: photoProfile,
        ),
        const SizedBox(height: 5),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              userName,
              style: AppTextStyle.text17bold,
            ),
            if (isVerified) ...[
              const SizedBox(width: 5),
              const Positioned(
                right: 0,
                bottom: 0,
                child: Verfy(icon: Icons.verified_rounded, size: 15),
              ),
            ]
          ],
        ),
        const SizedBox(height: 5),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            BtnInkwell(
              onTap: onFollowersTap,
              child: Row(
                children: [
                  Text(
                    followersCount,
                    style: AppTextStyle.text16bold,
                  ),
                  LineSpace(),
                  Text(
                    AppLocalizations.of(context)!.followers,
                    style: AppTextStyle.text12gray,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            BtnInkwell(
              onTap: onFollowingTap,
              child: Row(
                children: [
                  Text(
                    followingCount,
                    style: AppTextStyle.text16bold,
                  ),
                  LineSpace(),
                  Text(
                    AppLocalizations.of(context)!.following,
                    style: AppTextStyle.text12gray,
                  ),
                ],
              ),
            ),
          ],
        ),
        if (hasBio) ...[
          const SizedBox(height: 10),
          Text(
            bio.trim(),
            style: AppTextStyle.text15,
          ),
        ],
        if (hasLinks) ...[
          const SizedBox(height: 10),
          ...validLinks.map<Widget>(
            (link) => BtnInkwell(
              onTap: () => openLink(link),
              child: SizedBox(
                width: 180,
                child: Text(
                  link,
                  style: AppTextStyle.text15blue,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  softWrap: false,
                  maxLines: 1,
                ),
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

Future<void> openLink(String link) async {
  final Uri uri = Uri.parse(link);

  if (!await launchUrl(
    uri,
    mode: LaunchMode.externalApplication,
  )) {
    throw Exception('Unable to open $link');
  }
}