import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import '../../widgets/widget_lain/circularimagepicker.dart';
import '../../widgets/text/app_text_style.dart';
import '../../widgets/box_input/textfield.dart';
import '../../widgets/button/btn_primary.dart';
import '../../widgets/box_input/input_description.dart';
import 'dart:io';

class AddBusinessPage extends StatefulWidget{
  @override
  _AddBusinessState createState() => _AddBusinessState();
}

class _AddBusinessState extends State<AddBusinessPage>{
  TextEditingController _bussinessNameController = TextEditingController();
  TextEditingController _descriptionController = TextEditingController();
  String? profileImageUrl;

  void initState() {
    super.initState();
    profileImageUrl = "https://example.com/path-to-profile.jpg";
  }

  Future<void> uploadProfileImage(File file) async {
    print("Uploading: ${file.path}");
    String newImageUrl = "https://example.com/new-uploaded-image.jpg";
    setState(() {
      profileImageUrl = newImageUrl;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.crgr,
          style: AppTextStyle.text17bold
        ),
      ),
      body: Container(
        height: double.infinity,
        width: double.infinity,
        padding: EdgeInsetsDirectional.symmetric(horizontal: 20),
        child: Column(
          children: [
            CustomImagePicker(
              width: 120,
              onImageSelected: (file) {
                print(file?.path);
              },
            ),
            const SizedBox(height: 20),
            CustomTextField(
              hintText: AppLocalizations.of(context)!.busName,
              controller: _bussinessNameController,
            ),
            const SizedBox(height: 20),
            InputDescription(
              hintText: AppLocalizations.of(context)!.descrip,
              controller: _descriptionController,
            ),
            const SizedBox(height: 20),
            BtnPrimary(
              text: AppLocalizations.of(context)!.save,
              onPressed: () => Navigator.pop(context)
            )
          ],
        ),
      ),
    );
  }
}