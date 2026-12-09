import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static late SharedPreferences prefs;

  static Future<void> init() async {
    prefs = await SharedPreferences.getInstance();
  }

  static Future<bool> setString(String key, String value) => prefs.setString(key, value);
  static String? getString(String key) => prefs.getString(key);

  static Future<bool> setInt(String key, int value) => prefs.setInt(key, value);
  static int? getInt(String key) => prefs.getInt(key);

  static Future<bool> setBool(String key, bool value) => prefs.setBool(key, value);
  static bool? getBool(String key) => prefs.getBool(key);
}
