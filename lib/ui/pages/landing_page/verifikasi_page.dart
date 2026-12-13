import 'dart:async';
import 'package:flutter/material.dart';
import 'package:gladify/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'password_page.dart';
import '../../widgets/text/app_text_style.dart';
import '../../widgets/button/btn_primary.dart';
import '../../../routes.dart';
import '../../../services/verfication/verify_service.dart';
import '../../../services/user_config/login_logout_service.dart';
import '../../../services/verfication/change_email_service.dart';

enum VerificationType { register, forgotPassword, changeEmail }

class VerifikasiPage extends StatefulWidget {
  final VerificationType type;

  const VerifikasiPage({
    Key? key,
    required this.type,
  }) : super(key: key);

  @override
  _VerifikasiState createState() => _VerifikasiState();
}

class _VerifikasiState extends State<VerifikasiPage> {
  final List<TextEditingController> _controllers = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  int _remainingSeconds = 300;
  int get _minutes => _remainingSeconds ~/ 60;
  int get _seconds => _remainingSeconds % 60;
  String? _verificationError;
  bool _isLoading = false;
  Timer? _timer;
  int _popCount = 0;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  void _onChanged(String value, int index) {
    if (_verificationError != null) {
      setState(() {
        _verificationError = null;
      });
    }
    if (value.isNotEmpty && index < 5) {
      FocusScope.of(context).requestFocus(_focusNodes[index + 1]);
    } else if (value.isEmpty && index > 0) {
      FocusScope.of(context).requestFocus(_focusNodes[index - 1]);
    }
    if (!_isLoading) {
      final code = _controllers.map((controller) => controller.text).join();
      if (code.length == 6) {
        FocusScope.of(context).unfocus();
        switch (widget.type) {
          case VerificationType.register:
            _verifyNewAccount();
            break;
          case VerificationType.forgotPassword:
            _verifyForgetPassword();
            break;
          case VerificationType.changeEmail:
            _verifyChangeEmail();
            break;
        }
      }
    }
  }

  Future<void> _verifyNewAccount() async {
    if (_isLoading) return;
    final code = _controllers.map((controller) => controller.text).join();
    if (code.length != 6) return;
    try {
      setState(() {
        _isLoading = true;
        _verificationError = null;
      });
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString('email');
      final password = prefs.getString('password');
      print('==============================');
      print('VERIFICATION PAGE');
      print('==============================');
      print('Email exists: ${email != null}');
      print('Password exists: ${password != null}');
      print('Password length: ${password?.length}');
      print('==============================');
      print('================================');
      print('VERIFY - CHECK LOCAL DATA');
      print('================================');
      print('Email: $email');
      print('Email exists: ${prefs.containsKey('email')}');
      print('Password exists: ${prefs.containsKey('password')}');
      print('Password: $password');
      print('Password length: ${password?.length}');
      print('================================');
      if (email == null || email.trim().isEmpty) {
        if (!mounted) return;
        _clearVerificationCode('Email tidak ditemukan.');
        return;
      }
      print('================================');
      print('VERIFY NEW ACCOUNT');
      print('================================');
      print('Email: $email');
      print('Code: $code');
      print('================================');
      final VerifyService verifyService = VerifyService();
      final verifyResult = await verifyService.verifyEmail(
        email: email.trim(),
        code: code,
      );
      print('================================');
      print('VERIFY RESULT');
      print('================================');
      print(verifyResult);
      print('================================');
      if (!mounted) return;
      final verifyStatus = verifyResult['status']?.toString().toLowerCase();
      if (verifyStatus != 'success') {
        print('VERIFIKASI GAGAL');
        _clearVerificationCode('Code yang Anda masukkan salah');
        return;
      }
      print('================================');
      print('VERIFIKASI BERHASIL');
      print('MELAKUKAN AUTO LOGIN...');
      print('================================');
      if (password == null || password.isEmpty) {
        if (!mounted) return;
        setState(() {
          _verificationError = 'Verifikasi berhasil, tetapi data login tidak ditemukan. Silakan login secara manual.';
        });
        return;
      }
      final LoginService loginService = LoginService();
      final loginResult = await loginService.login(
        email: email.trim(),
        password: password,
      );
      print('================================');
      print('AUTO LOGIN RESULT');
      print('================================');
      print(loginResult);
      print('================================');
      if (!mounted) return;
      String? accessToken;
      String? refreshToken;
      final data = loginResult['data'];
      if (data is Map) {
        if (data['accessToken'] is String) {
          accessToken = data['accessToken'];
        }
        if (data['refreshToken'] is String) {
          refreshToken = data['refreshToken'];
        }
      }
      if (accessToken == null || accessToken!.isEmpty) {
        print('================================');
        print('AUTO LOGIN GAGAL');
        print('ACCESS TOKEN TIDAK DITEMUKAN');
        print('================================');
        if (!mounted) return;
        setState(() {
          _verificationError =
              'Verifikasi berhasil, tetapi login otomatis gagal. '
              'Silakan login secara manual.';
        });
        return;
      }
      await loginService.saveTokens(
        accessToken: accessToken!,
        refreshToken: refreshToken!,
      );
      await prefs.remove('password');
      print('================================');
      print('AUTO LOGIN BERHASIL');
      print('TOKEN TERSIMPAN');
      print('================================');
      if (!mounted) return;
      await _showVerificationModal();
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.mainPage,
        (route) => false,
      );
    } catch (e, stackTrace) {
      print('================================');
      print('VERIFY / AUTO LOGIN ERROR');
      print('================================');
      print('Error: $e');
      print('StackTrace: $stackTrace');
      print('================================');
      if (!mounted) return;
      setState(() {
        _verificationError = 'Terjadi kesalahan saat melakukan verifikasi.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _verifyForgetPassword() async {
    if (_isLoading) return;
    final code = _controllers.map((controller) => controller.text).join();
    if (code.length != 6) {
      setState(() {
        _verificationError = 'Masukkan 6 digit kode verifikasi.';
      });
      return;
    }
    try {
      setState(() {
        _isLoading = true;
        _verificationError = null;
      });
      final service = VerifyForgetPassword();
      final result = await service.verifyResetPassword(code: code);
      print('================================');
      print('VERIFY FORGOT PASSWORD RESULT');
      print('================================');
      print(result);
      print('================================');
      if (!mounted) return;
      final status = result['status']?.toString().toLowerCase().trim();
      if (status != 'success') {
        final message = result['message']?.toString().trim();
        _clearVerificationCode(
          message == null || message.isEmpty ? 'Kode verifikasi tidak valid.' : message,
        );
        return;
      }
      print('================================');
      print('VERIFY FORGOT PASSWORD SUCCESS');
      print('================================');
      await _showVerificationModal();
      if (!mounted) return;
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.passwordPage,
        arguments: PasswordPageType.forgotPassword,
      );
    } catch (e, stackTrace) {
      print('================================');
      print('VERIFY FORGOT PASSWORD ERROR');
      print('================================');
      print('Error: $e');
      print('StackTrace: $stackTrace');
      print('================================');
      if (!mounted) return;
      _clearVerificationCode('Terjadi kesalahan saat melakukan verifikasi.');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _verifyChangeEmail() async {
    if (_isLoading) return;
    final code = _controllers.map((controller) => controller.text).join();
    if (code.length != 6) {
      setState(() {
        _verificationError = 'Masukkan 6 digit kode verifikasi.';
      });
      return;
    }
    try {
      setState(() {
        _isLoading = true;
        _verificationError = null;
      });

      final service = ChangeEmailService();
      final result = await service.confirmChangeEmail(code: code);

      print('================================');
      print('CONFIRM CHANGE EMAIL RESULT');
      print('================================');
      print(result);
      print('================================');

      if (!mounted) return;

      final status = result['status']?.toString().toLowerCase().trim();
      if (status != 'success') {
        final message = result['message']?.toString().trim();
        _clearVerificationCode(
          message == null || message.isEmpty ? 'Kode verifikasi tidak valid.' : message,
        );
        return;
      }

      await _showVerificationModal();
      if (!mounted) return;

      // kembali 2 halaman sebelumnya: lewati VerifikasiPage & ChangeEmailPage
      _popCount = 0;
      Navigator.popUntil(context, (route) {
        return _popCount++ == 2;
      });
    } catch (e, stackTrace) {
      print('================================');
      print('VERIFY CHANGE EMAIL ERROR');
      print('================================');
      print('Error: $e');
      print('StackTrace: $stackTrace');
      print('================================');
      if (!mounted) return;
      _clearVerificationCode('Terjadi kesalahan saat melakukan verifikasi.');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _clearVerificationCode(String message) {
    if (!mounted) return;
    for (final controller in _controllers) {
      controller.clear();
    }
    setState(() {
      _verificationError = message;
    });
    Future.delayed(const Duration(milliseconds: 100), () {
      if (!mounted) return;
      FocusScope.of(context).requestFocus(
        _focusNodes[0],
      );
    });
  }

  Future<void> _resendVerificationCode() async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
      _verificationError = null;
    });
    try {
      final resendCode = ResendCode();
      final result = await resendCode.resendVerificationCode();
      if (!mounted) return;
      final status = result['status']?.toString().toLowerCase();
      if (status == 'success') {
        for (final controller in _controllers) {
          controller.clear();
        }
        setState(() {
          _remainingSeconds = 300;
          _verificationError = null;
        });
        _startCountdown();
        Future.delayed(
          const Duration(milliseconds: 100),
          () {
            if (!mounted) return;
            FocusScope.of(context).requestFocus(_focusNodes[0]);
          },
        );
      } else {
        setState(() {
          _verificationError = result['message']?.toString() ?? 'Gagal mengirim ulang kode verifikasi.';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _verificationError = 'Terjadi kesalahan saat meminta kode baru.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _showVerificationModal() async {
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.green.withOpacity(0.15),
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    size: 65,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Verifikasi Berhasil',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        );
      },
    );
    await Future.delayed(
      const Duration(seconds: 2),
    );
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget content;
    switch (widget.type) {
      case VerificationType.register:
        content = _buildVerificationNewAccount();
        break;
      case VerificationType.forgotPassword:
        content = _buildVerificationForgetPassword();
        break;
      case VerificationType.changeEmail:
        content = _buildVerificationChangeEmail();
        break;
    }

    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [content],
        ),
      ),
    );
  }

  Widget _buildVerificationNewAccount() {
    return Column(
      children: [
        Text(
          AppLocalizations.of(context)!.inputcode,
          style: AppTextStyle.text22,
        ),
        const SizedBox(height: 20),
        Text(
          AppLocalizations.of(context)!.whsavcvyeciiye,
          style: AppTextStyle.textconfirm,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 30),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(6, _buildCodeField),
        ),
        if (_verificationError != null) ...[
          const SizedBox(height: 10),
          Text(
            _verificationError!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.red, fontSize: 13),
          ),
        ],
        const SizedBox(height: 20),
        if (_remainingSeconds > 0) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('$_minutes m', style: AppTextStyle.text15),
              if (_seconds > 0)
                Text(', $_seconds s', style: AppTextStyle.text15),
            ],
          ),
        ],
        if (_isLoading) ...[
          const SizedBox(height: 20),
          const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ],
        if (_remainingSeconds == 0 && !_isLoading) ...[
          const SizedBox(height: 30),
          BtnPrimary(
            text: 'Minta ulang kode',
            onPressed: _resendVerificationCode,
          ),
        ],
      ],
    );
  }

  Widget _buildVerificationForgetPassword() {
    return Column(
      children: [
        Text(
          AppLocalizations.of(context)!.verifyNewPass,
          style: AppTextStyle.text22,
        ),
        const SizedBox(height: 20),
        Text(
          AppLocalizations.of(context)!.whsavcvyeciiye,
          style: AppTextStyle.textconfirm,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 30),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(6, _buildCodeField),
        ),
        if (_verificationError != null) ...[
          const SizedBox(height: 10),
          Text(
            _verificationError!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.red, fontSize: 13),
          ),
        ],
        if (_isLoading) ...[
          const SizedBox(height: 25),
          const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ],
        const SizedBox(height: 20),
        if (_remainingSeconds > 0) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('$_minutes m', style: AppTextStyle.text15),
              if (_seconds > 0)
                Text(', $_seconds s', style: AppTextStyle.text15),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildVerificationChangeEmail() {
    return Column(
      children: [
        Text(
          AppLocalizations.of(context)!.emVerif,
          style: AppTextStyle.text22,
        ),
        const SizedBox(height: 20),
        Text(
          AppLocalizations.of(context)!.whsavcvyeciiye,
          style: AppTextStyle.textconfirm,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 30),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(6, _buildCodeField),
        ),
        if (_verificationError != null) ...[
          const SizedBox(height: 10),
          Text(
            _verificationError!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.red, fontSize: 13),
          ),
        ],
        if (_isLoading) ...[
          const SizedBox(height: 25),
          const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ],
        const SizedBox(height: 20),
        if (_remainingSeconds > 0) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('$_minutes m', style: AppTextStyle.text15),
              if (_seconds > 0) Text(', $_seconds s', style: AppTextStyle.text15),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildCodeField(int index) {
    return Container(
      width: 40,
      decoration: BoxDecoration(
        color: const Color(0xFF383838),
        borderRadius: BorderRadius.circular(5),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 3),
      child: TextField(
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        textAlign: TextAlign.center,
        maxLength: 1,
        keyboardType: TextInputType.number,
        style: AppTextStyle.text22,
        decoration: InputDecoration(
          counterText: '',
          hintText: '0',
          hintStyle: TextStyle(color: Colors.grey[400]),
          border: InputBorder.none,
        ),
        onChanged: (value) => _onChanged(value, index),
      ),
    );
  }
}