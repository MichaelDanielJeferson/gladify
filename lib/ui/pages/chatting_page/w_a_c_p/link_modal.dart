import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import '../../../widgets/button/btn_primary.dart';
import '../../../widgets/text/app_text_style.dart';
import '../../../widgets/box_input/textfield.dart';


class LinkModal extends StatelessWidget {
  final List<String> links;
  final VoidCallback onAddLink;

  const LinkModal({
    super.key,
    required this.links,
    required this.onAddLink,
  });


  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF181818),
      insetPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 24,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxHeight: 290,
        ),
        child: Column(
          children: [
            Expanded(
              child: ListView.separated(
                itemCount: links.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final link = links[index];
                  return ListTile(
                    leading: Transform.rotate(
                      angle: 2.5,
                      child: const Icon(Icons.link),
                    ),
                    title: Text(
                      link,
                      style: AppTextStyle.text15blue,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.open_in_new),
                    onTap: () {
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
            BtnPrimary(
              text: AppLocalizations.of(context)!.addlink,
              backgroundColor: const Color(0xFF181818),
              onPressed: onAddLink,
            )
          ],
        ),
      ),
    );
  }
}


class AddLinkModal extends StatelessWidget {
  final TextEditingController controller;
  final String? Function(String?)? validator;

  const AddLinkModal({
    super.key,
    required this.controller,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF181818),
      insetPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 24,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomTextField(
              hintText: AppLocalizations.of(context)!.enterlink,
              controller: controller,
              validator: validator,
              isUrl: true,
            ),
            const SizedBox(height: 20),
            BtnPrimary(
              text: AppLocalizations.of(context)!.save,
              onPressed: () {
                Navigator.pop(context);
              },
            )
          ],
        ),
      ),
    );
  }
}