// import 'package:flutter/material.dart';
// import 'package:gladify/l10n/generated/app_localizations.dart';
// import '../profile_page/profile_page.dart';
// import '../../widgets/text/app_text_style.dart';
// import '../../widgets/box/elegant_container.dart';
// import '../../widgets/widget_lain/widget_profile.dart';
// import '../../widgets/button/btn_mini.dart';
// import '../../widgets/button/btn_inkwell.dart';
// import '../../../routes.dart';

// class NotificationPage extends StatefulWidget{
//   @override
//   _NotificatioState createState() => _NotificatioState();
// }

// class _NotificatioState extends State<NotificationPage>{
//     final List<Map<String, dynamic>> notifications = [
//     {
//       "name": "Michael Daniel",
//       "image": "https://example.com/user1.jpg",
//       "status": "unfollow",
//     },
//     {
//       "name": "Jessica Olivia",
//       "image": "https://example.com/user2.jpg",
//       "status": "follow",
//     },
//     {
//       "name": "Kevin Saputra",
//       "image": "https://example.com/user3.jpg",
//       "status": "unfollow",
//     },
//     {
//       "name": "Amanda Putri",
//       "image": "https://example.com/user4.jpg",
//       "status": "follow",
//     },
//   ];
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         iconTheme: IconThemeData(color: Colors.white),
//         title: Text(
//           AppLocalizations.of(context)!.notif, 
//           style: AppTextStyle.text18bold
//         ),
//       ),
//       body: ListView.builder(
//         padding: const EdgeInsets.symmetric(horizontal: 20),
//         itemCount: notifications.length,
//         itemBuilder: (context, index) {
//           return _buildFollowBackCard(index);
//         },
//       ),
//     );
//   }

//   Widget _buildFollowBackCard(int index){
//     final data = notifications[index];
//     final bool isFollowed = data["status"] == AppLocalizations.of(context)!.follow;
//     return Container(
//       margin: EdgeInsets.only(bottom: 16),
//       child: ElegantContainer(
//         children: [
//           Row(
//             children: [
//               BtnInkwell(
//                 onTap: () => Navigator.pushNamed(context, AppRoutes.profilePage, arguments: ProfileSource.follow),
//                 child: WidgetProfile(imageUrl: data["image"], size: 40),
//               ),
//               SizedBox(width: 10),
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(data["name"], style: AppTextStyle.text15bold),
//                   Text(AppLocalizations.of(context)!.folyou, style: AppTextStyle.text15)
//                 ],
//               ),
//               Spacer(),
//               if (!isFollowed)
//                 BtnMini(
//                   text: AppLocalizations.of(context)!.folBack,
//                   textStyle: AppTextStyle.text12bold,
//                   minimumSize: const Size(0, 0),
//                   padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 7),
//                   onPressed: () {
//                     setState(() {
//                       notifications[index]["status"] = AppLocalizations.of(context)!.follow;
//                     });
//                   },
//                 )
//               else
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
//                   child: Text(
//                     AppLocalizations.of(context)!.following,
//                     style: AppTextStyle.text12bold.copyWith(color: Colors.grey),
//                   ),
//                 ),
//             ],
//           )
//         ]
//       )
//     );
//   }
// }






import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import '../profile_page/profile_page.dart';
import '../../widgets/text/app_text_style.dart';
import '../../widgets/box/elegant_container.dart';
import '../../widgets/widget_lain/widget_profile.dart';
import '../../widgets/button/btn_mini.dart';
import '../../widgets/button/btn_inkwell.dart';
import '../../../routes.dart';

class NotificationPage extends StatefulWidget {
  @override
  _NotificatioState createState() => _NotificatioState();
}

class _NotificatioState extends State<NotificationPage> {
  bool isMyAccountPrivate = true;

  final List<Map<String, dynamic>> notifications = [
    {
      "name": "Michael Daniel",
      "image": "https://example.com/user1.jpg",
      "status": "unfollow",
      "konfirmasi": null,
    },
    {
      "name": "Jessica Olivia",
      "image": "https://example.com/user2.jpg",
      "status": "follow",
      "konfirmasi": "confirmed",
    },
    {
      "name": "Kevin Saputra",
      "image": "https://example.com/user3.jpg",
      "status": "unfollow",
      "konfirmasi": null,
    },
    {
      "name": "Amanda Putri",
      "image": "https://example.com/user4.jpg",
      "status": "follow",
      "konfirmasi": "confirmed",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        title: Text(
          AppLocalizations.of(context)!.notif,
          style: AppTextStyle.text18bold,
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          return _buildFollowBackCard(index);
        },
      ),
    );
  }

  Widget _buildFollowBackCard(int index) {
    final data = notifications[index];
    final l10n = AppLocalizations.of(context)!;
    final bool isFollowed = data["status"] == l10n.follow;
    final bool isConfirmed = data["konfirmasi"] == "confirmed";
    final bool showKonfirmasi = isMyAccountPrivate && !isConfirmed;
    final bool showFolBack = (isConfirmed || !isMyAccountPrivate) && !isFollowed;

    return Container(
      margin: EdgeInsets.only(bottom: 16),
      child: ElegantContainer(
        children: [
          Row(
            children: [
              BtnInkwell(
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.profilePage,
                  arguments: ProfileSource.follow,
                ),
                child: WidgetProfile(imageUrl: data["image"], size: 40),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(data["name"], style: AppTextStyle.text15bold),
                    Text(l10n.folyou, style: AppTextStyle.text15),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (showKonfirmasi)
                BtnMini(
                  text: AppLocalizations.of(context)!.confirm,
                  textStyle: AppTextStyle.text12bold,
                  minimumSize: const Size(0, 0),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 7,
                  ),
                  onPressed: () {
                    setState(() {
                      notifications[index]["konfirmasi"] = "confirmed";
                    });
                  },
                )
              else if (showFolBack)
                BtnMini(
                  text: l10n.folBack,
                  textStyle: AppTextStyle.text12bold,
                  minimumSize: const Size(0, 0),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 7,
                  ),
                  onPressed: () {
                    setState(() {
                      notifications[index]["status"] = AppLocalizations.of(context)!.follow;
                    });
                  },
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  child: Text(
                    AppLocalizations.of(context)!.following,
                    style: AppTextStyle.text12bold.copyWith(
                      color: Colors.grey,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}