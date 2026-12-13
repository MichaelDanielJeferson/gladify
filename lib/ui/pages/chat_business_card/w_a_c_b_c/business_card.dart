import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import '../../../widgets/button/btn_mini.dart';
import '../../../widgets/widget_lain/widget_profile.dart';
import '../../../widgets/button/btn_elevated.dart';
import '../../../widgets/text/app_text_style.dart';
import '../../../widgets/widget_lain/animation.dart';
import '../../../../routes.dart';

class BusinessCard extends StatefulWidget {
  final List<Map<String, dynamic>> requestUsers;
  final int unreadMessages;
  final String businessPhoto;
  final String businessName;
  final String busDes;
  final String? lastMessageGroup;
  final String userPhoto;
  final String userName;
  final VoidCallback? onTapGroup;
  final VoidCallback? onAccept;
  final VoidCallback? onJoin;
  final bool btn;
  final bool isRequestingJoin;
  final bool isExpanded;
  final VoidCallback? onDetailBtn;
  final bool isSelecting;
  final VoidCallback? onSelectingBtn;
  final bool? isOpen;

  const BusinessCard({
    Key? key,

    /// WAJIB
    required this.businessPhoto,
    required this.businessName,
    required this.busDes,
    
    /// OPSIONAL
    this.isOpen,
    this.onTapGroup,
    this.btn = false,
    this.onAccept,
    this.onJoin,
    this.isRequestingJoin = false,
    this.requestUsers = const [],
    this.unreadMessages = 0,
    this.lastMessageGroup,
    this.userPhoto = "imgUser",
    this.userName = "nameUser",
    this.isExpanded = false,
    this.onDetailBtn,
    this.isSelecting = false,
    this.onSelectingBtn
  }) : super(key: key);

  @override
  _BusinessCardState createState() => _BusinessCardState();
}

class _BusinessCardState extends State<BusinessCard> {
  bool _isExpanded = false;

  bool get hasSelectedUser {
    return widget.requestUsers.any(
      (user) => user["isChecked"] == true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 4.0),
      child: BtnElevated(
        borderRadius: BorderRadius.circular(12),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        onPressed: widget.onTapGroup ?? () {},
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                WidgetProfile(
                  imageUrl: widget.businessPhoto,
                  size: 30,
                ),
                const SizedBox(width: 10),
                Text(
                  widget.businessName,
                  style: AppTextStyle.text17bold,
                )
              ],
            ),
            const SizedBox(height: 5),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    widget.busDes,
                    style: AppTextStyle.text14,
                    maxLines: widget.isExpanded ? null : 2,
                    overflow: widget.isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
                  ),
                ),
                BtnMini(
                  text: widget.isExpanded 
                    ? AppLocalizations.of(context)!.close 
                    : AppLocalizations.of(context)!.details,
                  textStyle: AppTextStyle.text12bold,
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                  color: Colors.white.withOpacity(0.3),
                  onPressed: widget.onDetailBtn ?? () {}
                ),
              ],
            ),
            if (widget.lastMessageGroup != null ||
                widget.requestUsers.isNotEmpty) ...[
              if (_isExpanded) const SizedBox(height: 10),
              if (widget.lastMessageGroup != null)
                Row(
                  children: [
                    Expanded(
                      child: Text(widget.lastMessageGroup!, style: AppTextStyle.text14gray),
                    ),
                    if (widget.unreadMessages > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 1, horizontal: 5.3),
                        decoration: BoxDecoration(
                          color: Colors.redAccent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(widget.unreadMessages.toString(), style: AppTextStyle.text12bold),
                      ),
                  ],
                ),
              if (widget.requestUsers.isNotEmpty)
                const SizedBox(height: 10),
              Row(
                children: [
                  Text(AppLocalizations.of(context)!.reqjoin, style: AppTextStyle.text14bold),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildRequestAvatars(),
                  ),
                  BtnMini(
                    text: widget.isSelecting
                        ? AppLocalizations.of(context)!.close
                        : AppLocalizations.of(context)!.selection,
                    textStyle: AppTextStyle.text12bold,
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                    color: Colors.white.withOpacity(0.3),
                    onPressed: widget.onSelectingBtn ?? () {}
                  )
                ],
              ),
              animatedItem(
                isOpen: widget.isOpen!,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF181818),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 150),
                    child: SingleChildScrollView(
                      child: Column(
                        children: List.generate(
                          widget.requestUsers.length,
                          (index) {
                            var user = widget.requestUsers[index];
                            return Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Row(
                                children: [
                                  WidgetProfile(
                                    imageUrl: user[widget.userPhoto],
                                    size: 50,
                                  ),
                                  const SizedBox(width: 10),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(user[widget.userName], style: AppTextStyle.text14bold),
                                      const SizedBox(height: 5),
                                      BtnMini(
                                        text: AppLocalizations.of(context)!.portPers,
                                        textStyle: AppTextStyle.text12bold,
                                        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        color: Colors.white.withOpacity(0.3),
                                        minimumSize: const Size(0, 0),
                                        onPressed: () => Navigator.pushNamed(
                                          context,
                                          AppRoutes.selfIntroPage,
                                        ),
                                      )
                                    ],
                                  ),
                                  const Spacer(),
                                  Checkbox(
                                    value: user["isChecked"],
                                    fillColor: MaterialStateProperty.resolveWith<Color>((states) {
                                        if (states.contains(MaterialState.selected)) {
                                          return Colors.black;
                                        }
                                        return Colors.transparent;
                                      },
                                    ),
                                    checkColor: Colors.white,
                                    side: MaterialStateBorderSide.resolveWith((states) {
                                      return const BorderSide(color: Colors.white, width: 1.5);
                                    }),
                                    onChanged: (bool? value) {
                                      setState(() {
                                        widget.requestUsers[index]["isChecked"] = value!;
                                      });
                                    },
                                  )
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  )
                ),
              ),
              if (widget.isSelecting)
                const SizedBox(height: 20),
              if (widget.isSelecting)
                BtnMini(
                  text: AppLocalizations.of(context)!.accept,
                  color: hasSelectedUser
                      ? Colors.pinkAccent
                      : Colors.white.withOpacity(0.3),
                  textStyle: AppTextStyle.text12bold.copyWith(
                    color: hasSelectedUser
                        ? Colors.white
                        : Colors.white54,
                  ),
                  onPressed: widget.onAccept ?? () {},
                ),
            ],
            if (widget.btn) ...[
              const SizedBox(height: 10),
              BtnMini(
                text: widget.isRequestingJoin
                    ? AppLocalizations.of(context)!.curepe
                    : AppLocalizations.of(context)!.reqjoin,
                color: widget.isRequestingJoin
                    ? Colors.transparent
                    : Colors.pinkAccent,
                textStyle: AppTextStyle.text12bold,
                onPressed: widget.onJoin ?? () {}
              )
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildRequestAvatars() {
    int maxVisible = 3;
    List visibleUsers = widget.requestUsers.take(maxVisible).toList();
    int remaining = widget.requestUsers.length - maxVisible;
    return Row(
      children: [
        ...visibleUsers.map((user) {
          return Padding(
            padding: const EdgeInsets.only(right: 5),
            child: WidgetProfile(
              imageUrl: user[widget.userPhoto],
              size: 20,
            ),
          );
        }).toList(),
        if (remaining > 0)
          Container(
            width: 20,
            height: 20,
            alignment: Alignment.center,
            child: Text('+$remaining', style: AppTextStyle.text12bold),
          ),
      ],
    );
  }
}