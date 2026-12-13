import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import 'w_a_c_p/member_action_modal.dart';
import '../../widgets/button/btn_icon.dart';
import '../../widgets/widget_lain/widget_profile.dart';
import '../../widgets/box/elegant_container.dart';
import '../../widgets/button/btn_mini.dart';
import '../../widgets/text/app_text_style.dart';
import '../../widgets/button/btn_primary.dart';
import '../../widgets/widget_lain/circularimagepicker.dart';
import '../../widgets/box_input/textfield.dart';
import '../../widgets/box_input/input_description.dart';
import 'dart:io';

class SettingsBusinessPage extends StatefulWidget {
  final String image;
  final String title;
  final String businessDescription;
  final List<Map<String, dynamic>> members;

  const SettingsBusinessPage({
    super.key,
    required this.image,
    required this.title,
    required this.businessDescription,
    required this.members,
  });

  @override
  State<SettingsBusinessPage> createState() => _SettingsBusinessState();
}

class _SettingsBusinessState extends State<SettingsBusinessPage>{
  TextEditingController nameController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  bool isJoinGroup = false;
  bool isEdit = false;
  String? profileImageUrl;

  @override
  void initState() {
    super.initState();
    profileImageUrl = widget.image;
    nameController.text = widget.title;
    descriptionController.text = widget.businessDescription;
  }

  Future<void> uploadProfileImage(File file) async {
    print("Uploading: ${file.path}");
    String newImageUrl = "https://example.com/new-uploaded-image.jpg";
    setState(() {
      profileImageUrl = newImageUrl;
    });
  }

  void _showMemberActionModal(int index) {
    final member = widget.members[index];
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF181818),
      builder: (context) {
        return MemberActionModal(
          member: member,
          onMakeAdmin: () {
            setState(() {
              widget.members[index]['role'] = 'Admin';
            });
            Navigator.pop(context);
          },
          onRemove: () {
            setState(() {
              widget.members.removeAt(index);
            });
            Navigator.pop(context);
          },
        );
      },
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.sett, style: AppTextStyle.text17bold),
        actions: [
          if (!isEdit)
            BtnIcon(
              onPressed: () {
                setState(() {
                  isEdit = !isEdit;
                });
              },
              icon: Icons.edit_outlined
            ),
          const SizedBox(width: 15)
        ],
      ),
      body: SingleChildScrollView(
        child: Container(
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              if (!isEdit) ...[
                WidgetProfile(
                  imageUrl: widget.image,
                  size: 120,
                ),
                _buildWidget(widget.title),
                _buildWidget(widget.businessDescription),
              ],
              if (isEdit) ...[
                CustomImagePicker(
                  width: 120,
                  initialImage: profileImageUrl,
                  onImageSelected: (file) {
                    if(file != null){
                      uploadProfileImage(file);
                    }
                  },
                ),
                const SizedBox(height: 20),
                CustomTextField(
                  hintText: AppLocalizations.of(context)!.groupName,
                  controller: nameController,
                ),
                const SizedBox(height: 20),
                InputDescription(
                  hintText: AppLocalizations.of(context)!.groupDes,
                  controller: descriptionController
                ),
                const SizedBox(height: 20),
                BtnPrimary(
                  text: AppLocalizations.of(context)!.save,
                  onPressed: () {
                    setState(() {
                      isEdit = false;
                    });
                  }
                )
              ],
              const SizedBox(height: 20),
              ElegantContainer(
                children: [
                  Row(
                    children: [
                      Text(AppLocalizations.of(context)!.clojobu, style: AppTextStyle.text15),
                      Spacer(),
                      BtnIcon(
                        onPressed: () {
                        setState(() {
                          isJoinGroup = !isJoinGroup;
                        });
                        },
                        padding: EdgeInsets.symmetric(vertical: 0, horizontal: 7),
                        icon: isJoinGroup ? Icons.toggle_on : Icons.toggle_off_outlined,
                        size: 35
                      )
                    ],
                  )
                ]
              ),
              const SizedBox(height: 20),
              _buildTeamBox(),
              const SizedBox(height: 20),
              BtnPrimary(
                text: AppLocalizations.of(context)!.leaveGroup,
                backgroundColor: Color(0xFF181818),
                onPressed: () {}
              )
            ],
          ),
        )
      )
    );
  }

  Widget _buildTeamBox() {
    return ElegantContainer(
      children: [
        ListView.builder(
          shrinkWrap: true,
          itemCount: widget.members.length,
          itemBuilder: (context, index) {
            final member = widget.members[index];
            return Row(
              children: [
                WidgetProfile(
                  imageUrl: member['imguser'] ?? '',
                  size: 37,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    member['nameuser'] ?? '',
                    style: AppTextStyle.text15bold,
                    overflow: TextOverflow.ellipsis
                  )
                ),
                if (member['role'] == 'Admin')
                  Container(
                    alignment: Alignment.center,
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                    child: Text(member['role'] ?? '', style: AppTextStyle.text15bold),
                  )
                else
                  BtnMini(
                    text: member['role'] ?? AppLocalizations.of(context)!.member,
                    onPressed: () => _showMemberActionModal(index),
                    color: Colors.white,
                    minimumSize: Size(0, 0),
                    borderRadius: BorderRadius.circular(10),
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    textStyle: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                  )
              ],
            );
          }
        )
      ]
    );
  }

  Widget _buildWidget(String text) {
    return Column(
      children: [
        const SizedBox(height: 20),
        ElegantContainer(
          children: [
            SizedBox(
              width: double.infinity,
              child:  Text(
                text,
                style: AppTextStyle.text15
              )
            )
          ]
        )
      ],
    );
  }
}