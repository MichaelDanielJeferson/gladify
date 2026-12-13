import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import '../../widgets/button/btn_icon.dart';
import '../../widgets/text/app_text_style.dart';
import '../../widgets/box/content_grid.dart';
import '../../widgets/button/btn_elevated.dart';

class GladifyCoinPage extends StatefulWidget{
  final VoidCallback? onPressed;

  const GladifyCoinPage({
    super.key,
    this.onPressed
  });

  @override
  _GladifyCoinState createState() => _GladifyCoinState();
}

class _GladifyCoinState extends State<GladifyCoinPage>{
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            BtnIcon(
              onPressed: widget.onPressed!,
              icon: Icons.arrow_back
            ),
            Text('Koin Anda', style: AppTextStyle.text17bold)
          ],
        )
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Image.asset('images/coin.png', scale: 5.4),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('500', style: TextStyle(fontSize: 40),),
                    Text('Gladify coin', style: AppTextStyle.text14bold),
                    SizedBox(height: 10)
                  ],
                )
              ],
            )
          ),
          Container(
            color: const Color.fromARGB(255, 84, 84, 84),
            width: double.infinity,
            height: 1,
            margin: EdgeInsets.symmetric(vertical: 10, horizontal: 20)
          ),
          SizedBox(height: 10),
          _buildGold()
        ],
      )
    );
  }

  Widget _buildGold() {
    return Expanded(
      child: ContentGrid(
        itemCount: 6,
        childAspectRatio: 1.2,
        itemBuilder: (context, index) {
          return BtnElevated(
            padding: EdgeInsets.all(10),
            onPressed: () {}, 
            child: Column(
              children: [
                Row(
                  children: [
                    Image.asset('images/coin.png', scale: 15),
                  ],
                ),
                Text('${(index + 1) * 5}', style: TextStyle(fontSize: 40, color: Colors.white)),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(AppLocalizations.of(context)!.idr, style: AppTextStyle.text15bold),
                    Text(' ${(index + 1) * 10000}', style: AppTextStyle.text15bold)
                  ],
                )
              ],
            )
          );
        },
      )
    );
  }
}