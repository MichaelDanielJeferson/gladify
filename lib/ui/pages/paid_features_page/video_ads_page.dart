import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import 'w_s_p_f_p/box_package.dart';
import 'w_s_p_f_p/ai_description.dart';
import '../../widgets/button/btn_icon.dart';
import '../../widgets/text/app_text_style.dart';
import '../../widgets/button/btn_looping.dart';
import '../../widgets/button/btn_primary.dart';

class VideoAdsPage extends StatefulWidget{
  final VoidCallback? onPressed;
  final VoidCallback? onDailyTap;
  final VoidCallback? onWeeklyTap;

  const VideoAdsPage({
    super.key,
    this.onPressed,
    this.onDailyTap,
    this.onWeeklyTap
  });

  @override
  _VideoAdsState createState() => _VideoAdsState();
}

class _VideoAdsState extends State<VideoAdsPage>{
  final PageController _verticalController = PageController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: BtnIcon(
          onPressed: widget.onPressed!,
          icon: Icons.arrow_back
        )
      ),
      body: Container(
        height: double.infinity,
        width: double.infinity,
        child: Column(
          children: [
            Icon(Icons.campaign_outlined, size: 50, color: Colors.orangeAccent),
            Text(AppLocalizations.of(context)!.ads,style: AppTextStyle.text20),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                AppLocalizations.of(context)!.videoads,
                style: AppTextStyle.text17gray,
                textAlign: TextAlign.center
              )
            ),
            const SizedBox(height: 20),
            BtnLooping(
              btnTxt: true,
              topBarHeight: 35,
              texts: [
                AppLocalizations.of(context)!.daily,
                AppLocalizations.of(context)!.weekly
              ],
              pages: [
                _dailyPackage(),
                _weeklyPackage()
              ]
            )
          ],
        ),
      ),
    );
  }

  Widget _weeklyPackage() {
    return _boxPackageVideo(
      'Mingguan',
      'Rp. 100.000',
      'Video kamu akan terlihat oleh banyak orang dibelahan dunia manapun',
      'Sangat mudah untuk membangun personal branding kamu',
      'Tingkatkan Sekarang',
      20,
      widget.onWeeklyTap
    );
  }

  Widget _dailyPackage() {
    return _boxPackageVideo(
      'Harian',
      'Rp. 17.000',
      'Lebih banyak viewers',
      'Lebih banyak followers',
      'Tingkatkan Sekarang',
      50,
      widget.onDailyTap
    );
  }

  Widget _boxPackageVideo(
    String label,
    String prise,
    String fitur1,
    String fitur2,
    String text,
    double height,
    VoidCallback? onPressed
  ) {
    return BoxPackage(
      margin: EdgeInsets.only(top: 25, left: 20, right: 20, bottom: 232),
      children: [
        Text(label, style: AppTextStyle.text15bold),
        Text(prise, style: AppTextStyle.text25),
        const SizedBox(height: 20),
        AiDescription(icon: true, noSize: false, descriptions: fitur1),
        const SizedBox(height: 20),
        AiDescription(icon: true, noSize: false, descriptions: fitur2),
        SizedBox(height: height),
        BtnPrimary(text: text, onPressed: onPressed!)
      ]
    );
  }
}