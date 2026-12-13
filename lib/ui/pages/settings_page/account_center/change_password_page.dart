import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import '../../../widgets/widget_lain/page_custom.dart';
import '../../../widgets/box_input/input_label.dart';
import '../../../widgets/button/btn_primary.dart';
import '../../../widgets/button/btn_inkwell.dart';
import '../../../widgets/text/app_text_style.dart';
import '../../../../services/verfication/change_password_service.dart';

class ChangePasswordPage extends StatefulWidget {
  @override
  _ChangePasswordState createState() => _ChangePasswordState();
}

class _ChangePasswordState extends State<ChangePasswordPage> {
  final TextEditingController oldPassController = TextEditingController();
  final TextEditingController newPassController = TextEditingController();
  final ChangePasswordService _changePasswordService = ChangePasswordService();

  @override
  void initState() {
    super.initState();
    oldPassController.addListener(_onTextChanged);
    newPassController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    setState(() {});
  }

  bool get _isFormFilled => oldPassController.text.trim().isNotEmpty && newPassController.text.trim().isNotEmpty;

  @override
  void dispose() {
    oldPassController.removeListener(_onTextChanged);
    newPassController.removeListener(_onTextChanged);
    oldPassController.dispose();
    newPassController.dispose();
    super.dispose();
  }

  Future<void> _onChangePasswordPressed() async {
    int step = 0;
    String? errorMessage;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            Future<void> handleConfirm() async {
              setDialogState(() => step = 1);
              try {
                await _changePasswordService.changePassword(
                  currentPassword: oldPassController.text,
                  newPassword: newPassController.text,
                );
                setDialogState(() => step = 2);
                await Future.delayed(const Duration(seconds: 2));
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
              } catch (e) {
                errorMessage = e.toString().replaceFirst('Exception: ', '');
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
              }
            }
            void handleCancel() {
              Navigator.of(dialogContext).pop();
            }

            return AlertDialog(
              backgroundColor: Color(0xFF181818),
              content: SizedBox(
                width: double.maxFinite,
                height: 60,
                child: Center(
                  child: step == 0
                      ? Text(
                          AppLocalizations.of(context)!.aysywcyp,
                          style: AppTextStyle.text17bold,
                          textAlign: TextAlign.center,
                        )
                      : step == 1
                          ? const SizedBox(
                              height: 32,
                              width: 32,
                              child: CircularProgressIndicator(strokeWidth: 3),
                            )
                          : Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  AppLocalizations.of(context)!.succ,
                                  style: AppTextStyle.text17bold,
                                ),
                                SizedBox(height: 12),
                                Icon(Icons.check_circle, color: Colors.green, size: 48),
                              ],
                            ),
                ),
              ),
              actions: step == 0
                  ? [
                      Row(
                        children: [
                          Expanded(
                            child: BtnInkwell(
                              onTap: handleCancel,
                              child: Text(
                                AppLocalizations.of(context)!.cancel,
                                style: AppTextStyle.text15,
                                textAlign: TextAlign.center
                              ),
                            )
                          ),
                          Expanded(
                            child: BtnInkwell(
                              onTap: handleConfirm,
                              child: Text(
                                AppLocalizations.of(context)!.yesis,
                                style: AppTextStyle.text15,
                                textAlign: TextAlign.center
                              ),
                            )
                          )
                        ],
                      )
                    ]
                  : null,
            );
          },
        );
      },
    );
    if (!mounted) return;
    if (errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage!)),
      );
    } else if (step == 2) {
      oldPassController.clear();
      newPassController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageCustom(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          AppLocalizations.of(context)!.chpass,
          style: AppTextStyle.text17bold,
        ),
      ),
      child: Column(
        children: [
          InputLabel(
            label: AppLocalizations.of(context)!.enOlPass,
            hintText: AppLocalizations.of(context)!.oldPass,
            controller: oldPassController,
            isPassword: true,
          ),
          InputLabel(
            label: AppLocalizations.of(context)!.cnNewpass,
            hintText: AppLocalizations.of(context)!.newPass,
            controller: newPassController,
            isPassword: true,
          ),
          const SizedBox(height: 10),
          if (_isFormFilled)
            BtnPrimary(
              backgroundColor: Colors.pinkAccent.withOpacity(0.5),
              text: AppLocalizations.of(context)!.chpass,
              onPressed: _onChangePasswordPressed,
            ),
        ],
      ),
    );
  }
}