import 'dart:io';
import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'verifikasi_page.dart';
import '../../widgets/widget_lain/circularimagepicker.dart';
import '../../widgets/text/app_text_style.dart';
import '../../widgets/box_input/textfield.dart';
import '../../widgets/button/btn_primary.dart';
import '../../widgets/button/btn_inkwell.dart';
import '../../../services/user_config/register_service.dart';
import '../../../routes.dart';

class PersonalDataPage extends StatefulWidget {
  const PersonalDataPage({super.key});

  @override
  State<PersonalDataPage> createState() => _PersonalDataState();
}

class _PersonalDataState extends State<PersonalDataPage> {
  final TextEditingController userName = TextEditingController();
  File? selectedProfileImage;
  String? email;
  String? password;
  bool isChecked = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    loadAccountData();
  }

  @override
  void dispose() {
    userName.dispose();
    super.dispose();
  }

  Future<void> loadAccountData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final savedEmail = prefs.getString('email');
      final savedPassword = prefs.getString('password');

      print('================================');
      print('LOAD ACCOUNT DATA');
      print('================================');
      print('Email: $savedEmail');
      print('Password exists: ${prefs.containsKey('password')}');
      print('Password: $savedPassword');
      print('================================');

      if (!mounted) return;

      setState(() {
        email = savedEmail;
        password = savedPassword;
      });
    } catch (e) {
      print('Gagal mengambil email/password: $e');
    }
  }

  Future<bool> savePersonalData() async {
    try {
      final String username = userName.text.trim();
      if (username.isEmpty) {
        print('Username kosong');
        return false;
      }
      if (selectedProfileImage == null) {
        print('Foto profile belum dipilih');
        return false;
      }
      if (email == null || email!.trim().isEmpty) {
        print('Email tidak tersedia');
        return false;
      }
      if (password == null || password!.isEmpty) {
        print('Password tidak tersedia');
        return false;
      }

      print('================================');
      print('PERSONAL DATA READY');
      print('================================');
      print('Email: ${email!.trim()}');
      print('Password tersedia: ${password!.isNotEmpty}');
      print('Username: $username');
      print('Photo: ${selectedProfileImage!.path}');
      print('================================');

      return true;
    } catch (e, stackTrace) {
      print('================================');
      print('SAVE PERSONAL DATA ERROR');
      print('================================');
      print('Error: $e');
      print('Stack trace: $stackTrace');
      print('================================');

      return false;
    }
  }

  Future<void> submitPersonalData() async {
    if (isLoading) {
      return;
    }
    final String username = userName.text.trim();
    if (username.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Username wajib diisi'),
        ),
      );

      return;
    }
    if (selectedProfileImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto profile wajib dipilih'),
        ),
      );

      return;
    }
    if (email == null || email!.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Email tidak tersedia'),
        ),
      );

      return;
    }
    if (password == null || password!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password tidak tersedia'),
        ),
      );

      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final bool saved = await savePersonalData();
      if (!saved) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal menyimpan data profile'),
          ),
        );

        return;
      }
      final RegisterService authService = RegisterService();
      final result = await authService.register(
        email: email!.trim(),
        password: password!,
        username: username,
        mbtiType: 'INTJ',
        photo: selectedProfileImage!,
      );

      print('================================');
      print('BEFORE REGISTER');
      print('================================');
      print('Email: $email');
      print('Password exists: ${password != null}');
      print('Password length: ${password?.length}');
      print('================================');

      print('================================');
      print('REGISTER RESULT');
      print('================================');
      print(result);
      print('================================');

      if (!mounted) return;
      final String? status = result['status']?.toString().toLowerCase();

      if (status == 'success') {
        print('REGISTRASI BERHASIL');

        final prefs = await SharedPreferences.getInstance();
        final data = result['data'];
        if (data is Map<String, dynamic>) {
          final userId = data['id'];
          if (userId != null) {
            await prefs.setString(
              'user_id',
              userId.toString(),
            );

            print('User ID disimpan: $userId');
          }
        }
        if (!mounted) return;
          Navigator.pushNamed(
            context,
            AppRoutes.verifikasiPage,
            arguments: VerificationType.register, // sebelumnya: true
          );
      }
      else {
        print('REGISTRASI GAGAL');
        final String? message = result['message']?.toString();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              message ?? 'Registrasi gagal',
            ),
          ),
        );
      }
    } catch (e, stackTrace) {
      print('================================');
      print('SUBMIT ERROR');
      print('================================');
      print('ERROR: $e');
      print('STACK TRACE: $stackTrace');
      print('================================');

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Terjadi kesalahan: $e',
          ),
        ),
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
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          alignment: Alignment.center,
          child: Column(
            children: [
              Text(
                AppLocalizations.of(context)!.eYPD,
                style: AppTextStyle.text22,
              ),
              const SizedBox(height: 20),
              CustomImagePicker(
                width: 120,
                onImageSelected: (file) {
                  if (file != null) {
                    setState(() {
                      selectedProfileImage = file;
                    });
                    print('Foto dipilih: ${file.path}');
                  }
                },
              ),
              const SizedBox(height: 20),
              CustomTextField(
                hintText: AppLocalizations.of(context)!.wyn,
                controller: userName,
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Checkbox(
                    value: isChecked,
                    activeColor: Colors.blue,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    onChanged: (bool? value) {
                      setState(() {
                        isChecked = value ?? false;
                      });
                    },
                  ),
                  Text(
                    AppLocalizations.of(context)!.iagree,
                    style: AppTextStyle.text15,
                  ),
                  SizedBox(width: 4),
                  BtnInkwell(
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.termCondition,
                      );
                    },
                    child: Text(
                      AppLocalizations.of(context)!.termCon,
                      style: const TextStyle(color: Colors.blue),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              isChecked
                  ? SizedBox(
                      width: double.infinity,
                      child: BtnPrimary(
                        text: isLoading
                            ? 'Loading...'
                            : AppLocalizations.of(context)!.submit,
                        onPressed: isLoading
                            ? () {}
                            : submitPersonalData,
                      ),
                    )
                  : Container(
                      width: double.infinity,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      decoration: BoxDecoration(
                        color: const Color(0xFF383838),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(AppLocalizations.of(context)!.submit),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}