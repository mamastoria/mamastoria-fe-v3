import 'package:shared_preferences/shared_preferences.dart';

abstract class LocaleStorage {
  LocaleStorage._();

  static const _key = "locale";

  static Future<String?> getLocale() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key);
  }

  static Future<void> setLocale(String locale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, locale);
  }

  static Future clearLocale() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
