import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../../widgets/widget_lain/page_custom.dart';
import '../../../widgets/text/app_text_style.dart';
import '../../../../routes.dart';

class AccountCenterPage extends StatefulWidget {
  @override
  _AccountCenterState createState() => _AccountCenterState();
}

class _AccountCenterState extends State<AccountCenterPage> {
  String appName = '';

  void initState() {
    super.initState();
    _getAppInfo();
  }

  Future<void> _getAppInfo() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    setState(() {
      appName = packageInfo.appName;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PageCustom(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('images/white_logo.png', scale: 10),
            SizedBox(width: 5),
            Text('$appName', style: AppTextStyle.text17bold),
            SizedBox(width: 70)
          ],
        )
      ),
      child: Column(
        children: [
          Text(
            AppLocalizations.of(context)!.ctdes,
            style: AppTextStyle.text15,
            textAlign: TextAlign.center
          ),
          SizedBox(height: 20),
          _buildBtnData(
            () => Navigator.pushNamed(context, AppRoutes.yourAccountPage), 
            Icons.person_outlined,
            AppLocalizations.of(context)!.ycInfo,
            AppLocalizations.of(context)!.ePNum
          ),
          _buildBtnData(
            () => Navigator.pushNamed(context, AppRoutes.changeEmailPage), 
            Icons.mail_outlined,
            AppLocalizations.of(context)!.chemail,
            AppLocalizations.of(context)!.olemneem
          ),
          _buildBtnData(
            () => Navigator.pushNamed(context, AppRoutes.changePasswordPage),
            Icons.lock_outlined,
            AppLocalizations.of(context)!.chpass,
            AppLocalizations.of(context)!.olPnpcp
          )
        ],
      ),
    );
  }

  Widget _buildBtnData(
    VoidCallback onPressed, 
    IconData icon,
    String labelBTN, 
    String desLab
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: 20),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: Colors.black.withOpacity(0.5)
        ),
        onPressed: onPressed, 
        child: Row(
          children: [
            Icon(icon, color: Colors.white),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(labelBTN, style: AppTextStyle.text15bold),
                Text(desLab, style: AppTextStyle.text12bold)
              ],
            ),
            Spacer(),
            Icon(Icons.arrow_right, size: 24, color: Colors.white)
          ],
        )
      )
    );
  }
}