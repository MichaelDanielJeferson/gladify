// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'dart:ui';

// class LanguageProvider extends ChangeNotifier {
//   Locale _locale = Locale('en');

//   Locale get locale => _locale;

//   static const supportedLocales = [
//     Locale('en'),
//     Locale('id'),
//   ];

//   Future<void> loadLocale() async {
//     final prefs = await SharedPreferences.getInstance();
//     final String? langCode = prefs.getString('language');

//     if (langCode != null) {
//       _locale = Locale(langCode);
//     } else {
//       Locale? deviceLocale;
//       if (WidgetsBinding.instance.window.locale != null) { 
//         deviceLocale = WidgetsBinding.instance.window.locale;
//       }

//       if (deviceLocale != null) {
//         if (supportedLocales.contains(deviceLocale)) {
//           _locale = deviceLocale;
//         } else if (supportedLocales.any((locale) => locale.languageCode == deviceLocale!.languageCode)) {
//           _locale = Locale(deviceLocale.languageCode);
//         } else {
//           _locale = const Locale('en');
//         }
//         await prefs.setString('language', _locale.languageCode);
//       } else {
//         _locale = const Locale('en');
//       }
//     }
//     notifyListeners();
//   }

//   void setLocale(String langCode) async {
//     _locale = Locale(langCode);
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString('language', langCode);
//     notifyListeners();
//   }
// }




import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:ui' show PlatformDispatcher;

class LanguageProvider extends ChangeNotifier {
  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  static const supportedLocales = [
    Locale('en'),
    Locale('id'),
  ];

  /// Ambil locale device (tidak deprecated).
  Locale _getDeviceLocale() {
    final deviceLocale = PlatformDispatcher.instance.locale;
    if (supportedLocales.contains(deviceLocale)) {
      return deviceLocale;
    }
    for (final supported in supportedLocales) {
      if (supported.languageCode == deviceLocale.languageCode) {
        return supported;
      }
    }
    return const Locale('en');
  }

  Future<void> loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final String? langCode = prefs.getString('language');

    if (langCode != null) {
      _locale = Locale(langCode);
    } else {
      _locale = _getDeviceLocale();
      await prefs.setString('language', _locale.languageCode);
    }
    notifyListeners();
  }

  Future<void> setLocale(String langCode) async {
    if (_locale.languageCode == langCode) return;
    _locale = Locale(langCode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', langCode);
    notifyListeners();
  }

  /// Reset ke bahasa device. Hapus key prefs DAN update state memory.
  Future<void> resetToDeviceLocale() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('language');

    _locale = _getDeviceLocale();
    notifyListeners();
  }
}