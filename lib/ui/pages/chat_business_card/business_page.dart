import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import 'w_a_c_b_c/business_card.dart';
import '../paid_features_page/gladify_coin_page.dart';
import '../../widgets/button/btn_looping.dart';
import '../../widgets/button/btn_icon.dart';
import '../../widgets/text/app_text_style.dart';
import '../../widgets/button/btn_elevated.dart';
import '../../../routes.dart';

class BusinessPage extends StatefulWidget{
  @override
  _BusinessState createState() => _BusinessState();
}

class _BusinessState extends State<BusinessPage>{
  final PageController _verticalController = PageController();
  int? expandedIndexMyBus;
  int? expandedIndexAlseBus;
  int? selectingIndex;
  int _selectedIndex = 0;
  late List<Map<String, dynamic>> businesses;

  void _onItemTap(int index) {
    setState(() {
      _selectedIndex = index;
    });
    _verticalController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  void initState() {
    super.initState();
    businesses = [
      {
        "imgbusiness": "https://i.pravatar.cc/150?img=1",
        "namebusiness": "Fashion Street",
        "unread": 2,
        "description": "Fashion Custom adalah brand fashion custom yang menghadirkan kebebasan berekspresi melalui desain unik dan personal.",
        "lastMessage": "Menurut gua gitu sih",
        "users": [
          {
            "imguser": "https://i.pravatar.cc/150?img=10",
            "nameuser": "Michael Daniel",
            "isChecked": false,
          },
          {
            "imguser": "https://i.pravatar.cc/150?img=11",
            "nameuser": "John Doe",
            "isChecked": false,
          },
        ],
        "members": [
          {
            "imguser": "https://i.pravatar.cc/150?img=20",
            "nameuser": "Owner Fashion Street",
            "role": "Admin",
          },
          {
            "imguser": "https://i.pravatar.cc/150?img=21",
            "nameuser": "Dimas Pratama",
            "role": "Member",
          },
          {
            "imguser": "https://i.pravatar.cc/150?img=22",
            "nameuser": "Rina Putri",
            "role": "Member",
          },
        ],
        "isJoining": false,
      },

      {
        "imgbusiness": "https://i.pravatar.cc/150?img=2",
        "namebusiness": "Detector berbasis web",
        "unread": 5,
        "description": "Detector berbasis web adalah bisnis yang bergerak dibidang IT untuk membantu perusahaan mendeteksi malware.",
        "lastMessage": "Gua mah setuju aja sih",
        "users": [
          {
            "imguser": "https://i.pravatar.cc/150?img=30",
            "nameuser": "Andi Wijaya",
            "isChecked": false,
          },
        ],
        "members": [
          {
            "imguser": "https://i.pravatar.cc/150?img=31",
            "nameuser": "CEO Detector",
            "role": "Admin",
          },
          {
            "imguser": "https://i.pravatar.cc/150?img=32",
            "nameuser": "Budi Santoso",
            "role": "Member",
          },
          {
            "imguser": "https://i.pravatar.cc/150?img=33",
            "nameuser": "Fajar",
            "role": "Member",
          },
        ],
        "isJoining": false,
      },

      {
        "imgbusiness": "https://i.pravatar.cc/150?img=3",
        "namebusiness": "Fresh Jus",
        "unread": 1,
        "description": "Fresh Jus adalah brand minumal jus buah yang dikemas sedemikian unik untuk layak konsumsi bagi anak usia dini atau remaja sekolah teruma kaum gez dan alpa",
        "lastMessage": "Boleh juga",
        "users": [
          {
            "imguser": "https://i.pravatar.cc/150?img=16",
            "nameuser": "Gibran Gilang",
            "isChecked": false,
          },
          {
            "imguser": "https://i.pravatar.cc/150?img=17",
            "nameuser": "Jaka Sentoso",
            "isChecked": false,
          },
        ],
        "members": [
          {
            "imguser": "https://i.pravatar.cc/150?img=20",
            "nameuser": "Owner Fashion Street",
            "role": "Admin",
          },
          {
            "imguser": "https://i.pravatar.cc/150?img=21",
            "nameuser": "Dimas Pratama",
            "role": "Member",
          },
          {
            "imguser": "https://i.pravatar.cc/150?img=22",
            "nameuser": "Rina Putri",
            "role": "Member",
          },
        ],
        "isJoining": false,
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _selectedIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (_selectedIndex == 1) {
          _onItemTap(0);
        }
      },
      child: PageView(
        controller: _verticalController,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          Scaffold(
            appBar: AppBar(
              iconTheme: IconThemeData(color: Colors.white),
              title: Text(AppLocalizations.of(context)!.groBus, style: AppTextStyle.text18bold),
              actions: [
                BtnElevated(
                  onPressed: () => _onItemTap(1),
                  padding: EdgeInsets.symmetric(horizontal: 0, vertical: 0),
                  child: Row(
                    children: [
                      Image.asset('images/coin.png', scale: 18),
                      Text('500', style: AppTextStyle.text14bold)
                    ],
                  )
                ),
                const SizedBox(width: 10),
                BtnIcon(
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.addBusinessPage),
                  icon: Icons.add
                ),
                const SizedBox(width: 10)
              ],
            ),
            body: BtnLooping(
              btnTxt: true,
              topBarHeight: 35,
              texts: [
                AppLocalizations.of(context)!.yourBus,
                AppLocalizations.of(context)!.searchBus
              ],
              pages: [
                _buildMyBusinessGroup(),
                _buildBusinessGroup(),
              ],
            )
          ),
          GladifyCoinPage(
            onPressed: () => _onItemTap(0),
          )
        ],
      )
    );
  }

  Widget _buildMyBusinessGroup() {
    return Column(
      children: [
        const SizedBox(height: 5),
        Expanded(
          child: ListView.builder(
            itemCount: businesses.length,
            itemBuilder: (context, index) {
              final business = businesses[index];
              return BusinessCard(
                businessPhoto: business["imgbusiness"],
                businessName: business["namebusiness"],
                busDes: business["description"],
                lastMessageGroup: business["lastMessage"],
                unreadMessages: business["unread"],
                isOpen: selectingIndex == index,
                requestUsers: List<Map<String, dynamic>>.from(business["users"]),
                userPhoto: "imguser",
                userName: "nameuser",
                isExpanded: expandedIndexMyBus == index, 
                onDetailBtn: () {
                  setState(() {
                    if (expandedIndexMyBus == index) {
                      expandedIndexMyBus = null;
                    } else {
                      expandedIndexMyBus = index;
                    }
                  });
                },
                isSelecting: selectingIndex == index,
                onSelectingBtn: () {
                  setState(() {
                    selectingIndex = selectingIndex == index ? null : index;
                  });
                },
                onAccept: () {
                  print('terima');
                },
                onTapGroup: () => Navigator.pushNamed(
                  context,
                  AppRoutes.chattingPage,
                  arguments: {
                    "isGroup": true,
                    "title": business["namebusiness"],
                    "subtitle": "Group Business",
                    "image": business["imgbusiness"],
                    "description": business["description"],
                    "members": List<Map<String, dynamic>>.from(
                      business["members"],
                    ),
                  },
                )
              );
            },
          )
        )
      ],
    );
  }

  Widget _buildBusinessGroup() {
    return Column(
      children: [
        const SizedBox(height: 5),
        Expanded(
          child: ListView.builder(
            itemCount: businesses.length,
            itemBuilder: (context, index) {
              final business = businesses[index];
              return BusinessCard(
                businessPhoto: business["imgbusiness"],
                businessName: business["namebusiness"],
                busDes: business["description"],
                btn: true,
                isExpanded: expandedIndexAlseBus == index, 
                onDetailBtn: () {
                  setState(() {
                    if (expandedIndexAlseBus == index) {
                      expandedIndexAlseBus = null;
                    } else {
                      expandedIndexAlseBus = index;
                    }
                  });
                },
                isRequestingJoin: business["isJoining"],
                onJoin: () {
                  setState(() {
                    business["isJoining"] = !business["isJoining"];
                  });
                },
              );
            },
          )
        )
      ],
    );
  }
}