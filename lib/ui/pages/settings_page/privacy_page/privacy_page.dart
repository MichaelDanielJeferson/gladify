import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import '../../../widgets/box/elegant_container.dart';
import '../../../widgets/button/btn_icon.dart';
import '../../../widgets/text/app_text_style.dart';

class PrivacyPage extends StatefulWidget{
  @override
  _PrivacyState createState() => _PrivacyState();
}

class _PrivacyState extends State<PrivacyPage>{
  bool isChatStatus = false;
  bool isPrivacyAccount = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.privacy, style: AppTextStyle.text17bold),
      ),
      body: Container(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            Text(
              AppLocalizations.of(context)!.skypp,
              style: AppTextStyle.text15
            ),
            SizedBox(height: 20),
            ElegantContainer(
              children: [
                Row(
                  children: [
                    Text(
                      AppLocalizations.of(context)!.chSt,
                      style: AppTextStyle.text15bold
                    ),
                    Spacer(),
                    BtnIcon(
                      onPressed: () {
                        setState(() {
                          isChatStatus = !isChatStatus;
                        });
                      }, 
                      icon: isChatStatus 
                          ? Icons.toggle_on 
                          : Icons.toggle_off_outlined,
                      size: 35,
                      padding: EdgeInsets.symmetric(vertical: 0, horizontal: 7),
                    )
                  ],
                ),
                SizedBox(height: 10),
                Text(
                  AppLocalizations.of(context)!.chStDess,
                  style: AppTextStyle.text15
                )
              ]
            ),
            SizedBox(height: 20),
            ElegantContainer(
              children: [
                Row(
                  children: [
                    Text(
                      AppLocalizations.of(context)!.priAcc,
                      style: AppTextStyle.text15bold
                    ),
                    Spacer(),
                    BtnIcon(
                      onPressed: () {
                        setState(() {
                          isPrivacyAccount = !isPrivacyAccount;
                        });
                      }, 
                      icon: isPrivacyAccount 
                          ? Icons.toggle_on 
                          : Icons.toggle_off_outlined,
                      size: 35,
                      padding: EdgeInsets.symmetric(vertical: 0, horizontal: 7),
                    )
                  ],
                ),
                SizedBox(height: 10),
                Text(
                  AppLocalizations.of(context)!.priAccDess,
                  style: AppTextStyle.text15
                )
              ]
            )
          ],
        ),
      )
    );
  }
}