import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import '../../../widgets/button/btn_mini.dart';
import '../../../widgets/button/btn_icon.dart';
import '../../../widgets/text/app_text_style.dart';

class BtnProfile extends StatelessWidget{
  final VoidCallback onLinkbioTap;
  final VoidCallback onShareTap;

  const BtnProfile ({
    Key? key,
    required this.onLinkbioTap,
    required this.onShareTap
  }) :super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(width: 30),
        Expanded(
          child: BtnMini(
            text: AppLocalizations.of(context)!.linkBio, 
            textStyle: AppTextStyle.text14bold,
            color: Color(0xFF181818),
            onPressed: onLinkbioTap
          )
        ),
        SizedBox(width: 10),
        BtnIcon(
          padding: EdgeInsets.symmetric(vertical: 13, horizontal: 13),
          borderRadius: BorderRadius.circular(30),
          backgroundColor: Color(0xFF181818),
          icon: FontAwesomeIcons.share.data,
          size: 15,
          onPressed: onShareTap
        ),
        SizedBox(width: 30),
      ],
    );
  }
}