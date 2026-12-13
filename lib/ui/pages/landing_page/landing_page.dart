import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import '../../widgets/text/app_text_style.dart';
import '../../widgets/button/btn_primary.dart';
import '../../../routes.dart';

class LandingPage extends StatelessWidget{
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            child: Image.asset('images/marketing.png'),
          ),
          Container(
            padding: EdgeInsets.only(top: 370, left: 20, right: 20),
            width: double.infinity,
            child: Column(
              children: [
                Text(
                  AppLocalizations.of(context)!.bypbrwg, 
                  style: AppTextStyle.textmarketing,
                  textAlign: TextAlign.center
                ),
                SizedBox(height: 40),
                BtnPrimary(
                  text: AppLocalizations.of(context)!.enternow, 
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppRoutes.emailPage,
                    arguments: false,
                  ),
                ),
                SizedBox(height: 20),
                BtnPrimary(
                  text: AppLocalizations.of(context)!.regis, 
                  backgroundColor: Color(0xFFF075AA).withOpacity(0.2),
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppRoutes.emailPage,
                    arguments: true,
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}