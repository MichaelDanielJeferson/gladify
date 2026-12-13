import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import '../../landing_page/verifikasi_page.dart';
import '../../../widgets/widget_lain/page_custom.dart';
import '../../../widgets/box_input/input_label.dart';
import '../../../widgets/button/btn_primary.dart';
import '../../../widgets/text/app_text_style.dart';
import '../../../../services/verfication/change_email_service.dart';
import '../../../../routes.dart';

class ChangeEmailPage extends StatefulWidget {
  @override
  _ChangeEmailState createState() => _ChangeEmailState();
}

class _ChangeEmailState extends State<ChangeEmailPage> {
  TextEditingController oldEmailController = TextEditingController();
  TextEditingController newEmailController = TextEditingController();
  bool isLoading = false;

  @override
  void dispose() {
    oldEmailController.dispose();
    newEmailController.dispose();
    super.dispose();
  }

  Future<void> _submitChangeEmail() async {
    if (isLoading) return;

    final oldEmail = oldEmailController.text.trim();
    final newEmail = newEmailController.text.trim();

    if (oldEmail.isEmpty || newEmail.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email lama dan email baru wajib diisi')),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final service = ChangeEmailService();
      final result = await service.requestChangeEmail(
        oldEmail: oldEmail,
        newEmail: newEmail,
      );

      print('================================');
      print('CHANGE EMAIL REQUEST RESULT');
      print('================================');
      print(result);
      print('================================');

      if (!mounted) return;

      final status = result['status']?.toString().toLowerCase();
      if (status == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['message']?.toString() ?? 'Kode verifikasi telah dikirim',
            ),
          ),
        );
        Navigator.pushNamed(
          context,
          AppRoutes.verifikasiPage,
          arguments: VerificationType.changeEmail,
        );
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message']?.toString() ?? 'Gagal mengirim permintaan ganti email',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Terjadi kesalahan: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageCustom(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          AppLocalizations.of(context)!.chEmail,
          style: AppTextStyle.text17bold,
        ),
      ),
      child: Column(
        children: [
          InputLabel(
            label: AppLocalizations.of(context)!.olEmail,
            hintText: AppLocalizations.of(context)!.olEmailp,
            controller: oldEmailController,
          ),
          InputLabel(
            label: AppLocalizations.of(context)!.newEmail,
            hintText: AppLocalizations.of(context)!.newEmailp,
            controller: newEmailController,
          ),
          const SizedBox(height: 10),
          BtnPrimary(
            backgroundColor: Colors.pinkAccent.withOpacity(0.5),
            text: isLoading ? 'Loading...' : AppLocalizations.of(context)!.chemail,
            onPressed: isLoading ? () {} : _submitChangeEmail,
          ),
        ],
      ),
    );
  }
}