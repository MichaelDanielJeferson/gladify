import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import '../profile_page/profile_page.dart';
import '../../widgets/button/btn_icon.dart';
import '../../widgets/widget_lain/widget_profile.dart';
import '../../widgets/box_input/search_box.dart';
import '../../widgets/button/btn_elevated.dart';
import '../../widgets/text/app_text_style.dart';
import '../../../routes.dart';

class SearchContactPage extends StatefulWidget{
  @override
  _SearchState createState() => _SearchState();
}

class _SearchState extends State<SearchContactPage> {

  final List<Map<String, dynamic>> users = [
    {
      "username": "Michael",
      "photo": "https://i.pravatar.cc/150?img=1",
    },
    {
      "username": "Daniel",
      "photo": "https://i.pravatar.cc/150?img=2",
    },
    {
      "username": "Jefferson",
      "photo": "https://i.pravatar.cc/150?img=3",
    },
    {
      "username": "Gladify",
      "photo": "https://i.pravatar.cc/150?img=4",
    },
    {
      "username": "John Doe",
      "photo": "https://i.pravatar.cc/150?img=5",
    },
    {
      "username": "Jane Smith",
      "photo": "https://i.pravatar.cc/150?img=6",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const SizedBox(height: 45),
          Row(
            children: [
              BtnIcon(
                padding: const EdgeInsets.all(10),
                onPressed: () => Navigator.pop(context),
                icon: Icons.arrow_back,
              ),
              SearchBox(
                hintText: AppLocalizations.of(context)!.typing,
              ),
              const SizedBox(width: 20),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: users.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _buildUser(users[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUser(Map<String, dynamic> user) {
    return BtnElevated(
      onPressed: () {},
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      borderRadius: BorderRadius.circular(10),
      child: Row(
        children: [
          WidgetProfile(
            imageUrl: user["photo"],
            size: 30,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              user["username"],
              style: AppTextStyle.text15,
            ),
          ),
          const Icon(Icons.search_outlined, color: Colors.white),
        ],
      ),
    );
  }
}