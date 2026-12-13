import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import '../profile_page/profile_page.dart';
import '../../widgets/widget_lain/widget_profile.dart';
import '../../widgets/button/btn_looping.dart';
import '../../widgets/button/btn_port.dart';
import '../../widgets/button/btn_inkwell.dart';
import '../../widgets/text/app_text_style.dart';
import '../../../routes.dart';

class SelfIntroPage extends StatefulWidget{
  @override
  _SelfIntroState createState() => _SelfIntroState();
}

class _SelfIntroState extends State<SelfIntroPage>{
  final List<Map<String, dynamic>> portfolioData = [
    {
      'image': 'images/image1.png',
      'title': 'Sales',
      'views': '167',
      'description':
          'Karya saya dari kinerja saat masih bekerja di PT. Dirga. Pernah juga mendapat penghargaan sebagai karyawan terbaik.',
    },
    {
      'image': 'images/image2.png',
      'title': 'Marketing',
      'views': '245',
      'description':
          'Berhasil meningkatkan engagement dan penjualan produk dalam 3 bulan.',
    },
    {
      'image': 'images/image3.png',
      'title': 'Designer',
      'views': '98',
      'description':
          'Membuat desain branding modern untuk berbagai kebutuhan bisnis.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Expanded(
          child: BtnInkwell(
            onTap: () => Navigator.pushNamed(context, AppRoutes.profilePage, arguments: ProfileSource.home),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                WidgetProfile(
                  imageUrl: "https://i.pravatar.cc/150?img=1",
                  size: 30,
                ),
                SizedBox(width: 10),
                Text('Michael Daniel Jeferson', style: AppTextStyle.text17bold),
                SizedBox(width: 55)
              ],
            )
          )
        )
      ),
      body: BtnLooping(
        btnTxt: true,
        topBarHeight: 35,
        texts: [
          AppLocalizations.of(context)!.port,
          AppLocalizations.of(context)!.pers
        ],
        pages: [
          _buildPortfolio(),
          _buildPersonality()
        ]
      )
    );
  }

  Widget _buildPortfolio() {
    return BtnPort(
      items: portfolioData,
      onPortTap: (index) {
        Navigator.pushNamed(
          context,
          AppRoutes.portfolioPage,
          arguments: portfolioData[index]
        );
      },
    );
  }

  Widget _buildPersonality() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Column(
        children: [
          Text('Hasil Analisis AI'),
          Text('MBTI: Anda adalah ENTJ – pemimpin strategis, tegas, dan result-oriented.'),
          Text('DISC: Kombinasi Dominance (D) + Conscientiousness (C) – Tegas, logis, dan fokus pada efisiensi.'),
          Text('Pola Pikir: Growth Mindset, tetapi dengan ekspektasi tinggi terhadap diri sendiri dan orang lain.'),
          Text('Cara Berpikir: Open-Minded, tetapi hanya pada hal yang memiliki logika dan manfaat jelas.'),
          Text('Karakter: Kuat, ambisius, visioner, tetapi bisa terlalu kritis dan kurang sabar terhadap ketidakefisienan.'),
        ],
      )
    );
  }
}