import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import '../../../widgets/button/btn_icon.dart';
import '../../../widgets/text/app_text_style.dart';

class TagarBox extends StatelessWidget {
  final List<String> hashtags;
  final String subtitle;
  final VoidCallback onAdd;
  final Function(String) onDelete;
  final EdgeInsetsGeometry? margin;

  const TagarBox({
    Key? key,
    required this.hashtags,
    required this.subtitle,
    required this.onAdd,
    required this.onDelete,
    this.margin
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin ?? const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.only(left: 18, bottom: 10, top: 12, right: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: const Color(0xFF181818),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          hashtags.isEmpty
              ? Text(AppLocalizations.of(context)!.hashTags, style: AppTextStyle.text15gray)
              : Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: hashtags.map((tag) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(tag, style: AppTextStyle.text15),
                          SizedBox(width: 5),
                          BtnIcon(
                            onPressed: () => onDelete(tag), 
                            icon: Icons.close_rounded,
                            padding: EdgeInsets.all(1),
                            size: 15,
                          )
                        ],
                      ),
                    );
                  }).toList(),
                ),
          SizedBox(height: 10),
          Row(
            children: [
              Text(subtitle, style: AppTextStyle.text12gray),
              Spacer(),
              BtnIcon(
                onPressed: onAdd,
                icon: Icons.add_rounded,
                size: 25,
                padding: const EdgeInsets.all(8),
              )
            ],
          )
        ],
      ),
    );
  }
}