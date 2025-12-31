import 'package:shared_preferences/shared_preferences.dart';

class SharedprefStorage {
  SharedprefStorage._();

  static final SharedprefStorage instance = SharedprefStorage._();

  // Example: Save a string value
  Future<void> saveString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  // Example: Get a string value
  Future<String?> getString(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }
}
