import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'verifikasi_page.dart';
import '../../widgets/box_input/textfield.dart';
import '../../widgets/button/btn_primary.dart';
import '../../widgets/text/app_text_style.dart';
import '../../../routes.dart';
import '../../../services/user_config/login_logout_service.dart';
import '../../../services/verfication/verify_service.dart';
import '../../../services/user_config/sessions_service.dart';
import '../../../services/verfication/change_password_service.dart';

enum PasswordPageType {
  login,
  register,
  forgotPassword,
}

class PasswordPage extends StatefulWidget {
  final PasswordPageType type;

  const PasswordPage({
    Key? key,
    required this.type,
  }) : super(key: key);

  @override
  State<PasswordPage> createState() => _PasswordPageState();
}


class _PasswordPageState extends State<PasswordPage>{
  TextEditingController passwordloginController = TextEditingController();
  TextEditingController passwordRegisterController = TextEditingController();
  TextEditingController forgetPasswordController = TextEditingController();
  bool _isRegisterPasswordValid = false;
  String? _loginError;
  int count = 0;

  Future<void> _login() async {
    try {
      final password = passwordloginController.text.trim();
      if (password.isEmpty) {
        if (!mounted) return;
        setState(() {
          _loginError = 'Password wajib diisi';
        });
        return;
      }
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString('email');
      if (email == null || email.trim().isEmpty) {
        if (!mounted) return;
        setState(() {
          _loginError = 'Email atau Password salah';
        });
        return;
      }
      print('========================================');
      print('LOGIN');
      print('========================================');
      print('Email: $email');
      final loginService = LoginService();
      final result = await loginService.login(
        email: email.trim(),
        password: password,
      );
      print('LOGIN RESPONSE: $result');
      if (result['status'] != 'success') {
        if (!mounted) return;
        setState(() {
          _loginError = result['message']?.toString() ?? 'Email atau Password salah';
        });
        return;
      }
      final data = result['data'];
      if (data is! Map<String, dynamic>) {
        if (!mounted) return;
        setState(() {
          _loginError = 'Data login tidak valid';
        });
        return;
      }
      final accessToken = data['accessToken']?.toString();
      final refreshToken = data['refreshToken']?.toString();
      print('Access token exists: ' '${accessToken != null && accessToken.trim().isNotEmpty}');
      print('Refresh token exists: ' '${refreshToken != null && refreshToken.trim().isNotEmpty}');
      if (accessToken == null || accessToken.trim().isEmpty) {
        if (!mounted) return;
        setState(() {
          _loginError = 'Access token tidak ditemukan';
        });
        return;
      }
      if (refreshToken == null || refreshToken.trim().isEmpty) {
        if (!mounted) return;
        setState(() {
          _loginError = 'Refresh token tidak ditemukan';
        });
        return;
      }
      await loginService.saveTokens(
        accessToken: accessToken.trim(),
        refreshToken: refreshToken.trim(),
      );
      print('Access token berhasil disimpan');
      print('Refresh token berhasil disimpan');
      final user = data['user'];
      if (user is Map<String, dynamic>) {
        final userId = user['id']?.toString() ?? '';
        final userEmail = user['email']?.toString() ?? '';
        final username = user['username']?.toString() ?? '';
        await prefs.setString('user_id', userId);
        await prefs.setString('user_email', userEmail);
        await prefs.setString('username', username);
        print('========================================');
        print('USER DATA SAVED');
        print('========================================');
        print('User ID: $userId');
        print('Email: $userEmail');
        print('Username: $username');
        print('========================================');
      }
      print('========================================');
      print('GET CURRENT SESSION');
      print('========================================');
      final sessionService = SessionService();
      await sessionService.initializeSession();
      print('Current session berhasil didapatkan');
      final savedSessionId = prefs.getString('sessionId');
      if (savedSessionId == null || savedSessionId.trim().isEmpty) {
        if (!mounted) return;
        setState(() {
          _loginError = 'Session ID tidak ditemukan';
        });
        return;
      }
      print('Session ID: $savedSessionId');
      final savedAccessToken = prefs.getString('token');
      final savedRefreshToken = prefs.getString('refreshToken');
      print('========================================');
      print('LOGIN SUCCESS');
      print('================================');
      print('Saved access token: ' '${savedAccessToken != null && savedAccessToken.isNotEmpty}');
      print('Saved refresh token: ' '${savedRefreshToken != null && savedRefreshToken.isNotEmpty}');
      print('Saved session ID: ' '${savedSessionId.isNotEmpty}');
      print('========================================');
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.mainPage,
        (route) => false,
      );
    } catch (e, stackTrace) {
      print('========================================');
      print('LOGIN PAGE ERROR');
      print('========================================');
      print('Error: $e');
      print('Stack Trace: $stackTrace');
      print('========================================');
      if (!mounted) return;
      setState(() {
        _loginError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _register() async {
    final password = passwordRegisterController.text.trim();
    if (!_isRegisterPasswordValid) {
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final saved = await prefs.setString('password', password);
    print('================================');
    print('SAVE REGISTER PASSWORD');
    print('================================');
    print('Password length: ${password.length}');
    print('Save result: $saved');
    print('Saved password exists: ${prefs.containsKey('password')}');
    print('Saved password: ${prefs.getString('password')}');
    print('================================');
    Navigator.pushNamed(
      context,
      AppRoutes.personalDataPage,
    );
  }

  Future<void> _forgetPassword() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString('email');
      if (email == null || email.trim().isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Email tidak ditemukan. Silakan login kembali.',
            ),
          ),
        );
        return;
      }
      print('========================================');
      print('REQUEST FORGET PASSWORD');
      print('========================================');
      print('Saved email: ${email.trim()}');
      print('========================================');
      final forgetPasswordService = ForgetPassword();
      final result = await forgetPasswordService.requestForgetPassword();
      print('========================================');
      print('FORGET PASSWORD RESULT');
      print('========================================');
      print('Result: $result');
      print('========================================');
      if (!mounted) return;
      if (result['status'] == 'success') {
        final message = result['message']?.toString() ?? 'Kode verifikasi berhasil dikirim';
        final devOtp = result['dev_otp']?.toString();
        print('========================================');
        print('FORGET PASSWORD BERHASIL');
        print('========================================');
        print('Message: $message');
        print('DEV OTP: $devOtp');
        print('========================================');
        if (devOtp != null && devOtp.trim().isNotEmpty) {
          await prefs.setString(
            'dev_otp',
            devOtp.trim(),
          );
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
          ),
        );
        Navigator.pushNamed(
          context,
          AppRoutes.verifikasiPage,
          arguments: VerificationType.forgotPassword,   // ✅
        );
        return;
      }
      final errorMessage = result['message']?.toString() ?? 'Gagal mengirim kode verifikasi';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
        ),
      );
    } catch (e, stackTrace) {
      print('========================================');
      print('FORGET PASSWORD PAGE ERROR');
      print('========================================');
      print('Error: $e');
      print('StackTrace: $stackTrace');
      print('========================================');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Terjadi kesalahan saat meminta kode verifikasi',
          ),
        ),
      );
    }
  }

  Future<void> _resetPassword() async {
    try {
      final newPassword = forgetPasswordController.text.trim();
      if (newPassword.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Password baru wajib diisi'),
          ),
        );
        return;
      }
      if (newPassword.length < 8) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Password minimal 8 karakter'),
          ),
        );
        return;
      }
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString('email');
      final deviceId = prefs.getString('deviceId');
      if (email == null || email.trim().isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Email tidak ditemukan'),
          ),
        );
        return;
      }
      if (deviceId == null || deviceId.trim().isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Device ID tidak ditemukan'),
          ),
        );
        return;
      }
      print('========================================');
      print('RESET PASSWORD REQUEST');
      print('========================================');
      print('Email: ${email.trim()}');
      print('Device ID: ${deviceId.trim()}');
      print('New password length: ${newPassword.length}');
      print('========================================');
      final resetPasswordService = ResetPasswordService();
      final result = await resetPasswordService.resetPassword(
        email: email.trim(),
        deviceId: deviceId.trim(),
        newPassword: newPassword,
      );
      print('========================================');
      print('RESET PASSWORD RESULT');
      print('========================================');
      print('Result: $result');
      print('========================================');
      if (!mounted) return;
      if (result['status'] == 'success') {
        await prefs.remove('token');
        await prefs.remove('refreshToken');
        await prefs.remove('user_id');
        await prefs.remove('user_email');
        await prefs.remove('username');
        await prefs.remove('sessionId');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['message']?.toString() ?? 'Password berhasil diubah. Silakan login kembali.',
            ),
          ),
        );
        Navigator.popUntil(context, (route) {
          return count++ == 3;
        });
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message']?.toString() ?? 'Gagal mengubah password',
          ),
        ),
      );
    } catch (e, stackTrace) {
      print('========================================');
      print('RESET PASSWORD PAGE ERROR');
      print('========================================');
      print('Error: $e');
      print('StackTrace: $stackTrace');
      print('========================================');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Terjadi kesalahan saat mengubah password'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            if (widget.type == PasswordPageType.login)
              _buildPasswordLogin()
            else if (widget.type == PasswordPageType.register)
              _buildPasswordRegister()
            else
              _buildForgetPassword(),
          ],
        ),
      ),
    );
  }

  Widget _buildPasswordLogin() {
    return Column(
      children: [
        Text(
          AppLocalizations.of(context)!.enteryourpassword,
          style: AppTextStyle.text22,
        ),
        const SizedBox(height: 20),
        CustomTextField(
          controller: passwordloginController,
          isPassword: true,
          hintText: AppLocalizations.of(context)!.password,
          onChanged: (value) {
            if (_loginError != null) {
              setState(() {
                _loginError = null;
              });
            }
          },
        ),
        if (_loginError != null) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.center,
            child: Text(
              _loginError!,
              style: const TextStyle(color: Colors.red, fontSize: 13),
            ),
          ),
        ],
        const SizedBox(height: 20),
        BtnPrimary(
          text: AppLocalizations.of(context)!.textcontinue,
          onPressed: _login,
        ),
        const SizedBox(height: 20),
        BtnPrimary(
          text: AppLocalizations.of(context)!.forgetpassword,
          backgroundColor: Colors.black,
          onPressed: _forgetPassword,
        ),
      ],
    );
  }

  Widget _buildPasswordRegister() {
    return Column(
      children: [
        Text(
          AppLocalizations.of(context)!.crteNwPass,
          style: AppTextStyle.text22,
        ),
        const SizedBox(height: 20),
        CustomTextField(
          controller: passwordRegisterController,
          isPassword: true,
          hintText: AppLocalizations.of(context)!.password,
          onChanged: (value) {
            setState(() {
              _isRegisterPasswordValid = value.length >= 8;
            });
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return "Password wajib diisi";
            }
            if (value.length < 8) {
              return "Password minimal 8 karakter";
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

  Widget _buildForgetPassword(){
    return Column(
      children: [
        Text(
          AppLocalizations.of(context)!.crteNwPass,
          style: AppTextStyle.text22,
        ),
        SizedBox(height: 20),
        CustomTextField(
          controller: forgetPasswordController,
          isPassword: true,
          hintText: AppLocalizations.of(context)!.password,
        ),
        SizedBox(height: 20),
        BtnPrimary(
          text: AppLocalizations.of(context)!.textcontinue,
          onPressed: () => _resetPassword()
        ),
      ],
    );
  }
}