import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import '../../widgets/text/text_underlined.dart';
import '../../widgets/text/app_text_style.dart';

class TermCondition extends StatefulWidget{
  @override
  _TermConditionState createState() => _TermConditionState();
}

class _TermConditionState extends State<TermCondition>{
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextUnderlined(
                text: AppLocalizations.of(context)!.termCon,
                style: AppTextStyle.text22
              ),
              SizedBox(height: 15),
              Text(
                AppLocalizations.of(context)!.tadhbpersonal,
                style: AppTextStyle.text15,
              )
            ],
          ),
        )
      )
    );
  }
}