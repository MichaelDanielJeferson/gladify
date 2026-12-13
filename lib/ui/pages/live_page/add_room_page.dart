import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import '../../widgets/text/app_text_style.dart';
import '../../widgets/button/btn_primary.dart';
import '../../widgets/box_input/input_description.dart';
import '../../../routes.dart';

class AddRoomPage extends StatefulWidget{
  @override
  _StateAddRoom createState() => _StateAddRoom();
}

class _StateAddRoom extends State<AddRoomPage>{
  TextEditingController titleController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.createtitle,
          style: AppTextStyle.text17bold
        ),
      ),
      body: Container(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Column(
          children: [
            InputDescription(
              hintText: AppLocalizations.of(context)!.livetitle,
              controller: titleController,
              maxLength: 50,
              minLines: 2,
              maxLines: 2,
              showCounter: true,
            ),
            SizedBox(height: 20),
            BtnPrimary(
              text: AppLocalizations.of(context)!.textcontinue,
              onPressed: () => Navigator.pushNamed(context, AppRoutes.myRoomPage)
            )
          ],
        ),
      )
    );
  }
}