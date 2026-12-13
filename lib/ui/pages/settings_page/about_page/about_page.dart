import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:readmore/readmore.dart';
import '../../../widgets/button/btn_elvsha.dart';
import '../../../widgets/button/btn_inkwell.dart';
import '../../../widgets/text/app_text_style.dart';
import '../../../widgets/widget_lain/animation.dart';
import '../../../../routes.dart';

class AboutPage extends StatefulWidget{
  @override
  _AboutState createState() => _AboutState();
}

class _AboutState extends State<AboutPage>{
  String appName = '';
  String version = '';
  int? activeIndex;

  void initState() {
    super.initState();
    _getAppInfo();
  }

  void toggle(int index) {
    setState(() {
      if (activeIndex == index) {
        activeIndex = null;
      } else {
        activeIndex = index;
      }
    });
  }

  Future<void> _openTelegramGroup() async {
    final Uri url = Uri.parse('https://chat.whatsapp.com/JtYRMp2nCBU8UMAp6WofZY?s=sh&p=a&ilr=0');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw 'Cant open WhatsApp';
    }
  }

  Future<void> _getAppInfo() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    setState(() {
      appName = packageInfo.appName;
      version = packageInfo.version;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.about,
          style: AppTextStyle.text17bold
        ),
      ),
      body: SingleChildScrollView(
        child: Container(
          width: double.infinity,
          margin: EdgeInsets.only(top: 20),
          child: Column(
            children: [
              const SizedBox(height: 20),
              Image.asset('images/logo.png', scale: 2.5),
              const SizedBox(height: 10),
              Text('$appName', style: AppTextStyle.text17bold),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: ReadMoreText(
                  AppLocalizations.of(context)!.gladiDess,
                  trimMode: TrimMode.Line,
                  trimLines: 4,
                  trimCollapsedText: AppLocalizations.of(context)!.remo,
                  trimExpandedText: AppLocalizations.of(context)!.hide,
                  delimiter: '...',
                  style: AppTextStyle.text15,
                  moreStyle: AppTextStyle.text15.copyWith(
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                  ),
                  lessStyle: AppTextStyle.text15.copyWith(
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              BtnElvsha(
                onPressed: () => toggle(0),
                icon: Icons.flag_outlined,
                btnName: AppLocalizations.of(context)!.visMis,
                iconArrow: activeIndex == 0
                    ? Icons.keyboard_arrow_up 
                    : Icons.keyboard_arrow_down
              ),
              animatedItem(
                isOpen: activeIndex == 0,
                child: Column(
                  children: [
                    _buildDess(
                      title: AppLocalizations.of(context)!.vis,
                      AppLocalizations.of(context)!.visDess,
                    ),
                    SizedBox(height: 10),
                    _buildDess(
                      title: AppLocalizations.of(context)!.miss,
                      AppLocalizations.of(context)!.missDess
                    )
                  ]
                )
              ),
              BtnElvsha(
                onPressed: () => toggle(1),
                icon: Icons.star_border_outlined,
                btnName: AppLocalizations.of(context)!.keyFeat,
                iconArrow: activeIndex == 1
                    ? Icons.keyboard_arrow_up 
                    : Icons.keyboard_arrow_down
              ),
              animatedItem(
                isOpen: activeIndex == 1,
                child: Column(
                  children: [
                    _buildDess(
                      title: AppLocalizations.of(context)!.hoPa,
                      AppLocalizations.of(context)!.hoPaDess,
                    ),
                    SizedBox(height: 10),
                    _buildDess(
                      title: AppLocalizations.of(context)!.chPa,
                      AppLocalizations.of(context)!.chPaDess,
                    ),
                    SizedBox(height: 10),
                    _buildDess(
                      title: AppLocalizations.of(context)!.coPa,
                      AppLocalizations.of(context)!.coPaDess,
                    ),
                    SizedBox(height: 10),
                    _buildDess(
                      title: AppLocalizations.of(context)!.sePa,
                      AppLocalizations.of(context)!.sePaDess,
                    ),
                    SizedBox(height: 10),
                    _buildDess(
                      title: AppLocalizations.of(context)!.prPa,
                      AppLocalizations.of(context)!.prPaDess,
                    ),
                  ]
                )
              ),
              BtnElvsha(
                onPressed: () => toggle(2),
                icon: Icons.security_outlined,
                btnName: AppLocalizations.of(context)!.dSec,
                iconArrow: activeIndex == 2
                    ? Icons.keyboard_arrow_up 
                    : Icons.keyboard_arrow_down
              ),
              animatedItem(
                isOpen: activeIndex == 2,
                child: _buildDess(
                  AppLocalizations.of(context)!.dSecDess,
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.termCondition),
                )
              ),
              BtnElvsha(
                onPressed: () => toggle(3),
                icon: Icons.groups_outlined,
                btnName: AppLocalizations.of(context)!.comm,
                iconArrow: activeIndex == 3
                    ? Icons.keyboard_arrow_up 
                    : Icons.keyboard_arrow_down
              ),
              animatedItem(
                isOpen: activeIndex == 3,
                child: _buildDess(
                  AppLocalizations.of(context)!.commDess,
                  onJoinTap: () => _openTelegramGroup(),
                )
              ),
              BtnElvsha(
                onPressed: () => toggle(4),
                icon: Icons.developer_mode_outlined,
                btnName: AppLocalizations.of(context)!.abDe,
                iconArrow: activeIndex == 4
                    ? Icons.keyboard_arrow_up 
                    : Icons.keyboard_arrow_down
              ),
              animatedItem(
                isOpen: activeIndex == 4,
                child: _buildDess(
                  AppLocalizations.of(context)!.abDeDess
                )
              ),
              BtnElvsha(
                onPressed: () => toggle(5),
                icon: Icons.new_releases_outlined,
                btnName: AppLocalizations.of(context)!.ver,
                iconArrow: activeIndex == 5
                    ? Icons.keyboard_arrow_up 
                    : Icons.keyboard_arrow_down
              ),
              animatedItem(
                isOpen: activeIndex == 5,
                child: _buildDess(
                  'Gladify v$version'
                )
              ),
            ],
          )
        ),
      )
    );
  }

  Widget _buildDess(String text, {String? title, VoidCallback? onPressed, VoidCallback? onJoinTap}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      color: Color(0xFF181818).withOpacity(0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Text(
              title,
              style: AppTextStyle.text15
            ),
            const SizedBox(height: 5),
          ],
          Text(
            text,
            style: AppTextStyle.text15
          ),
          if (onPressed != null) ...[
            const SizedBox(height: 10),
            BtnInkwell(
              onTap: onPressed,
              child: Text('Syarat dan Ketentuan', style: AppTextStyle.text15blue)
            )
          ],
          if (onJoinTap != null) ...[
            const SizedBox(height: 20),
            BtnInkwell(
              onTap: onJoinTap,
              child: Row(
                children: [
                  Icon(FontAwesomeIcons.whatsapp.data, color: Colors.green),
                  const SizedBox(width: 10),
                  Text('Klik untuk bergabung', style: AppTextStyle.text15)
                ],
              )
            )
          ]
        ],
      ),
    );
  }
}