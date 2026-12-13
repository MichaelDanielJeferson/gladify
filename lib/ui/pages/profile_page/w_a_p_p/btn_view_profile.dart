import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import '../../../widgets/button/btn_mini.dart';
import '../../../widgets/button/btn_icon.dart';
import '../../../widgets/text/app_text_style.dart';

class BtnViewProfile extends StatelessWidget{
  final VoidCallback onFollowTap;
  final VoidCallback onChatTap;
  final VoidCallback onShareTap;
  final bool isFollowing;

  const BtnViewProfile ({
    Key? key,
    required this.onFollowTap,
    required this.onChatTap,
    required this.onShareTap,
    required this.isFollowing
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(width: 30),
        Expanded(
          child: BtnMini(
            text: isFollowing 
              ? AppLocalizations.of(context)!.following 
              : AppLocalizations.of(context)!.follow,
            textStyle: AppTextStyle.text14bold,
            color: isFollowing 
              ? Color(0xFF181818) 
              : Colors.pinkAccent,
            onPressed: onFollowTap
          )
        ),
        SizedBox(width: 10),
        Expanded(
          child: BtnMini(
            text: AppLocalizations.of(context)!.chat,
            icon: FontAwesomeIcons.solidPaperPlane.data,
            textStyle: AppTextStyle.text14bold,
            color: Color(0xFF181818),
            onPressed: onChatTap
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
        SizedBox(width: 30)
      ],
    );
  }
}