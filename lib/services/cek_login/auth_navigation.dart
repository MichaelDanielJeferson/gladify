import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../routes.dart';

class AuthNavigation {
  static Future<bool> checkLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    return token != null && token.isNotEmpty;
  }
  static Future<void> handleNavigation(
    BuildContext context,
    String route, {
    Object? arguments,
  }) async {
    final login = await checkLogin();
    if (!context.mounted) return;
    if (login) {
      Navigator.pushNamed(
        context,
        route,
        arguments: arguments,
      );
    } else {
      Navigator.pushNamed(
        context,
        AppRoutes.landingPage,
      );
    }
  }
  static Future<bool> requireLogin(
    BuildContext context,
  ) async {
    final login = await checkLogin();
    if (!context.mounted) return false;
    if (!login) {
      Navigator.pushNamed(
        context,
        AppRoutes.landingPage,
      );
      return false;
    }
    return true;
  }
}