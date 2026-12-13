import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'password_page.dart';
import '../../widgets/box_input/textfield.dart';
import '../../widgets/button/btn_primary.dart';
import '../../widgets/text/app_text_style.dart';
import '../../../routes.dart';

class EmailPage extends StatefulWidget {
  final bool isRegister;

  const EmailPage({Key? key, required this.isRegister}) : super(key: key);

  static Route route(RouteSettings settings) {
    final args = settings.arguments as bool;
    return MaterialPageRoute(
      builder: (_) => EmailPage(isRegister: args),
      settings: settings,
    );
  }

  @override
  _EmailPageState createState() => _EmailPageState();
}


class _EmailPageState extends State<EmailPage> {
  TextEditingController emailLoginController = TextEditingController();
  TextEditingController emailRegisterController = TextEditingController();
  bool _isRegisterEmailValid = false;

  @override
  void initState() {
    super.initState();
    _loadEmail();
  }

  Future<void> _login() async {
    final email = emailLoginController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Email wajib diisi"),
        ),
      );
      return;
    }
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._]+@[a-zA-Z0-9]+(\.[a-zA-Z0-9]+)+$',
    );
    if (!emailRegex.hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Format email tidak valid"),
        ),
      );
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("email", email);
    Navigator.pushNamed(
      context,
      AppRoutes.passwordPage,
      arguments: PasswordPageType.login,
    );
  }

  Future<void> _register() async {
    final email = emailRegisterController.text.trim();
    if (!_isRegisterEmailValid) {
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("email", email);
    Navigator.pushNamed(
      context,
      AppRoutes.passwordPage,
      arguments: PasswordPageType.register,
    );
  }

  Future<void> _loadEmail() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString("email") ?? "";
    setState(() {
      emailLoginController.text = email;
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Container(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            widget.isRegister 
              ? _buildEmailRegister() 
              : _buildEmailLogin()
          ],
        )
      ),
    );
  }

  Widget _buildEmailLogin(){
    return Column(
      children: [
        Text(
          AppLocalizations.of(context)!.enteryourEmail,
          style: AppTextStyle.text22,
        ),
        SizedBox(height: 20),
        CustomTextField(
          controller: emailLoginController,
          hintText: AppLocalizations.of(context)!.email,
          isEmail: true,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return "Email wajib diisi";
            }
            final emailRegex = RegExp(
              r'^[a-zA-Z0-9._]+@[a-zA-Z0-9]+(\.[a-zA-Z0-9]+)+$',
            );
            if (!emailRegex.hasMatch(value.trim())) {
              return "Format email tidak valid";
            }
            return null;
          },
        ),
        SizedBox(height: 20),
        BtnPrimary(
          text: AppLocalizations.of(context)!.textcontinue,
          onPressed: _login
        )
      ],
    );
  }

  Widget _buildEmailRegister() {
    return Column(
      children: [
        Text(
          AppLocalizations.of(context)!.emailList,
          style: AppTextStyle.text22,
        ),

        const SizedBox(height: 20),

        CustomTextField(
          controller: emailRegisterController,
          hintText: AppLocalizations.of(context)!.email,
          isEmail: true,
          onChanged: (value) {
            final email = value.trim();
            final emailRegex = RegExp(
              r'^[a-zA-Z0-9._]+@[a-zA-Z0-9]+(\.[a-zA-Z0-9]+)+$',
            );
            setState(() {
              _isRegisterEmailValid =
                  email.isNotEmpty && emailRegex.hasMatch(email);
            });
          },
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return "Email wajib diisi";
            }
            final emailRegex = RegExp(
              r'^[a-zA-Z0-9._]+@[a-zA-Z0-9]+(\.[a-zA-Z0-9]+)+$',
            );
            if (!emailRegex.hasMatch(value.trim())) {
              return "Format email tidak valid";
            }
            return null;
          },
        ),
        const SizedBox(height: 20),
        BtnPrimary(
          text: AppLocalizations.of(context)!.textcontinue,
          onPressed: _register,
        ),
      ],
    );
  }
}