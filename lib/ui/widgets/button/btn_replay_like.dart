import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import '../text/app_text_style.dart';

class BtnReplayLike extends StatelessWidget {
  final VoidCallback onReplyButton;
  final VoidCallback onLikeButton;
  final VoidCallback onLeastPressed;
  final bool isLiked;
  final int likeCount;
  final IconData icon;

  const BtnReplayLike({
    Key? key,
    required this.onReplyButton,
    required this.onLikeButton,
    required this.onLeastPressed,
    required this.isLiked,
    required this.likeCount,
    required this.icon
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        TextButton(
          onPressed: onLeastPressed,
          child: Row(
            children: [
              Text(AppLocalizations.of(context)!.lirep, style: AppTextStyle.text12),
              Icon(icon, color: Colors.white)
            ],
          )
        ),
        Spacer(),
        _buildElevatedButton(
          onPressed: onReplyButton,
          icon: FontAwesomeIcons.share.data,
          color: Colors.white,
          text: AppLocalizations.of(context)!.reply,
        ),
        SizedBox(width: 5),
        _buildElevatedButton(
          onPressed: onLikeButton,
          icon: FontAwesomeIcons.solidHeart.data,
          color: isLiked ? Colors.red : Colors.white,
          text: likeCount.toString(),
        ),
      ],
    );
  }

  Widget _buildElevatedButton({required VoidCallback onPressed, required IconData icon, required Color color, required String text}) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.zero,
        backgroundColor: Colors.transparent,
        shadowColor: Colors.transparent,
        splashFactory: NoSplash.splashFactory,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 4),
          Text(text, style: AppTextStyle.text12),
        ],
      ),
    );
  }
}