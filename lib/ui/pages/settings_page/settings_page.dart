import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart'; 
import '../../widgets/button/btn_elvsha.dart';
import '../../widgets/button/btn_inkwell.dart';
import '../../widgets/text/app_text_style.dart';
import '../../../state/language_provider.dart';
import '../../../services/user_config/login_logout_service.dart';
import '../../../routes.dart';

class SettingsPage extends StatefulWidget{
  @override
  _SettingState createState() => _SettingState();
}

class _SettingState extends State<SettingsPage>{

  Future<void> _openTelegramGroup() async {
    final Uri url = Uri.parse('https://chat.whatsapp.com/JtYRMp2nCBU8UMAp6WofZY?s=sh&p=a&ilr=0');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw 'Tidak bisa membuka Telegram';
    }
  }

    Future<void> _logout() async {
    try {
      final logoutService = LogoutService();
      final result = await logoutService.logout();
      final status = result['status']?.toString().toLowerCase();

      if (!mounted) return;

      if (status == 'success') {
        // Ambil provider SEBELUM navigasi (context masih valid)
        final languageProvider =
            Provider.of<LanguageProvider>(context, listen: false);

        // Reset bahasa ke device default
        await languageProvider.resetToDeviceLocale();

        if (!mounted) return;

        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.mainPage,
          (route) => false,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message']?.toString() ?? 'Logout gagal'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout gagal: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.sett,
          style: AppTextStyle.text17bold
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            BtnElvsha(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.accountCenterPage),
              icon: Icons.person_2_outlined,
              btnName: AppLocalizations.of(context)!.perInfPass,
              iconArrow: Icons.keyboard_arrow_right
            ),
            _buildLine(),
            _buildLabel(AppLocalizations.of(context)!.services),
            BtnElvsha(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.privacyPage),
              icon: Icons.visibility_off_outlined,
              btnName: AppLocalizations.of(context)!.privacy,
              iconArrow: Icons.keyboard_arrow_right
            ),
            BtnElvsha(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.languagePage),
              icon: Icons.translate_outlined,
              btnName: AppLocalizations.of(context)!.langu,
              iconArrow: Icons.keyboard_arrow_right
            ),
            BtnElvsha(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.blockPage),
              icon: Icons.block_outlined,
              btnName: AppLocalizations.of(context)!.block,
              iconArrow: Icons.keyboard_arrow_right
            ),
            BtnElvsha(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.helperPage),
              icon: Icons.help_outline,
              btnName: AppLocalizations.of(context)!.helper,
              iconArrow: Icons.keyboard_arrow_right
            ),
            BtnElvsha(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.aboutPage),
              icon: Icons.info_outlined,
              btnName: AppLocalizations.of(context)!.about,
              iconArrow: Icons.keyboard_arrow_right
            ),
            _buildLine(),
            _buildLabel(AppLocalizations.of(context)!.ourCom),
            Padding(
              padding: EdgeInsetsDirectional.symmetric(horizontal: 20, vertical: 20),
              child: BtnInkwell(
                onTap: () => _openTelegramGroup(),
                child: Row(
                  children: [
                    Icon(FontAwesomeIcons.whatsapp.data, color: Colors.green),
                    const SizedBox(width: 10),
                    Text(AppLocalizations.of(context)!.jNow, style: AppTextStyle.text15)
                  ],
                )
              )
            ),
            _buildLine(),
            BtnElvsha(
              onPressed: _logout,
              icon: Icons.logout_outlined,
              btnName: AppLocalizations.of(context)!.logout,
              iconArrow: Icons.keyboard_arrow_right
            ),
            
          ],
        )
      )
    );
  }

  Widget _buildLabel(String label) {
    return Container(
      width: 345,
      padding: EdgeInsets.only(top: 15),
      child: Text(label, style: AppTextStyle.text12bold),
    );
  }

  Widget _buildLine() {
    return Container(
      height: 0.5,
      width: 345,
      color: Colors.grey,
      margin: EdgeInsets.symmetric(vertical: 5),
    );
  }
}