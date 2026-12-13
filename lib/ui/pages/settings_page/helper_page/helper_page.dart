import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../widgets/button/btn_elvsha.dart';
import '../../../widgets/button/btn_inkwell.dart';
import '../../../widgets/text/app_text_style.dart';
import '../../../widgets/widget_lain/animation.dart';

class HelperPage extends StatefulWidget{
  @override
  _HelperState createState() => _HelperState();
}

class _HelperState extends State<HelperPage>
    with TickerProviderStateMixin{
  int? activeIndex;

  void toggle(int index) {
    setState(() {
      if (activeIndex == index) {
        activeIndex = null;
      } else {
        activeIndex = index;
      }
    });
  }

  Future<void> openWhatsApp() async {
    const phone = "6285780067144";
    const message = "Halo Gladify, saya ingin memberikan saran/kritik.";
    final Uri url = Uri.parse(
      "https://wa.me/$phone?text=${Uri.encodeComponent(message)}"
    );
    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.helper,
          style: AppTextStyle.text17bold
        )
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            BtnElvsha(
              onPressed: () => toggle(0),
              btnName: AppLocalizations.of(context)!.splgn,
              iconArrow: activeIndex == 0
                  ? Icons.keyboard_arrow_up 
                  : Icons.keyboard_arrow_down
            ),
            animatedItem(
              isOpen: activeIndex == 0,
              child: _buildStap(AppLocalizations.of(context)!.splgnDess, null)
            ),
            BtnElvsha(
              onPressed: () => toggle(1),
              btnName: AppLocalizations.of(context)!.forgetpassword,
              iconArrow: activeIndex == 1
                  ? Icons.keyboard_arrow_up
                  : Icons.keyboard_arrow_down
            ),
            animatedItem(
              isOpen: activeIndex == 1,
              child: _buildStap(AppLocalizations.of(context)!.fgPassDess, null)
            ),
            BtnElvsha(
              onPressed: () => toggle(2),
              btnName: AppLocalizations.of(context)!.upCont,
              iconArrow: activeIndex == 2
                  ? Icons.keyboard_arrow_up
                  : Icons.keyboard_arrow_down
            ),
            animatedItem(
              isOpen: activeIndex == 2,
              child: _buildStap(AppLocalizations.of(context)!.upContDess, null)
            ),
            BtnElvsha(
              onPressed: () => toggle(3),
              btnName: AppLocalizations.of(context)!.trans,
              iconArrow: activeIndex == 3
                  ? Icons.keyboard_arrow_up
                  : Icons.keyboard_arrow_down
            ),
            animatedItem(
              isOpen: activeIndex == 3,
              child: _buildStap('Belum ada, masih proses pengembangan', null)
            ),
            BtnElvsha(
              onPressed: () => toggle(4),
              btnName: AppLocalizations.of(context)!.contact,
              iconArrow: activeIndex == 4
                  ? Icons.keyboard_arrow_up
                  : Icons.keyboard_arrow_down
            ),
            animatedItem(
              isOpen: activeIndex == 4,
              child: _buildStap(
                AppLocalizations.of(context)!.contDess,
                () => openWhatsApp()
              )
            )
          ],
        )
      )
    );
  }

  Widget _buildStap(String text, VoidCallback? onPressed) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      color: Color(0xFF181818).withOpacity(0.5),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppLocalizations.of(context)!.steps, style: AppTextStyle.text15),
          const SizedBox(height: 10),
          Text(text, style: AppTextStyle.text15),
          if (onPressed != null) ...[
            const SizedBox(height: 20),
            BtnInkwell(
              onTap: onPressed,
              child: Row(
                children: [
                  Icon(FontAwesomeIcons.whatsapp.data, color: Colors.green),
                  const SizedBox(width: 10),
                  Text(AppLocalizations.of(context)!.conus, style: AppTextStyle.text15)
                ],
              )
            )
          ]
        ],
      )
    );
  }
}