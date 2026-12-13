import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import '../../../widgets/widget_lain/widget_profile.dart';
import '../../../widgets/text/app_text_style.dart';
import '../../../widgets/button/btn_primary.dart';

class MemberActionModal extends StatelessWidget {
  final Map<String, dynamic> member;
  final VoidCallback onMakeAdmin;
  final VoidCallback onRemove;

  const MemberActionModal({
    super.key,
    required this.member,
    required this.onMakeAdmin,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              WidgetProfile(
                imageUrl: member['imguser'] ?? '',
                size: 30,
              ),
              const SizedBox(width: 10),
              Text(
                member['nameuser'] ?? '',
                style: AppTextStyle.text15bold,
              ),
            ],
          ),
          const SizedBox(height: 20),
          BtnPrimary(
            text: AppLocalizations.of(context)!.makeadmin,
            backgroundColor: Colors.white.withOpacity(0.1),
            onPressed: onMakeAdmin,
          ),
          const SizedBox(height: 10),
          BtnPrimary(
            text: 'Keluarkan',
            backgroundColor: Colors.white.withOpacity(0.1),
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}