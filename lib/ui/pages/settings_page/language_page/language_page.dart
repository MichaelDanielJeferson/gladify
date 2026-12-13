import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';
import '../../../widgets/button/btn_radio.dart';
import '../../../widgets/text/app_text_style.dart';
import '../../../../state/language_provider.dart';

class LanguagePage extends StatefulWidget {
  @override
  _LanguageState createState() => _LanguageState();
}

class _LanguageState extends State<LanguagePage> {
  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final currentLocale = languageProvider.locale;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.langu,
          style: AppTextStyle.text17bold,
        ),
      ),
      body: Container(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            Text(
              AppLocalizations.of(context)!.syplfamce,
              style: AppTextStyle.text15,
            ),
            SizedBox(height: 20),
            BtnRadio(
              label: "English",
              isSelected: currentLocale?.languageCode == 'en',
              onPressed: () => languageProvider.setLocale('en'),
            ),
            BtnRadio(
              label: "Indonesia",
              isSelected: currentLocale?.languageCode == 'id',
              onPressed: () => languageProvider.setLocale('id'),
            )
          ],
        ),
      ),
    );
  }
}