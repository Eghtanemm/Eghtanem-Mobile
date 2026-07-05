import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefHelper {
  SharedPrefHelper._();

  static SharedPreferences? _preferences;

  static Future<SharedPreferences> get _instance async {
    return _preferences ??= await SharedPreferences.getInstance();
  }

  static Future<void> removeData(String key) async {
    final sharedPreferences = await _instance;
    await sharedPreferences.remove(key);
  }

  static Future<void> clearAllData() async {
    final sharedPreferences = await _instance;
    await sharedPreferences.clear();
  }

  static Future<void> setData(String key, Object value) async {
    final sharedPreferences = await _instance;
    if (value is String) {
      await sharedPreferences.setString(key, value);
    } else if (value is int) {
      await sharedPreferences.setInt(key, value);
    } else if (value is bool) {
      await sharedPreferences.setBool(key, value);
    } else if (value is double) {
      await sharedPreferences.setDouble(key, value);
    } else {
      throw ArgumentError.value(value, 'value', 'Unsupported preference type');
    }
  }

  static Future<bool> getBool(String key) async {
    final sharedPreferences = await _instance;
    return sharedPreferences.getBool(key) ?? false;
  }

  static Future<double> getDouble(String key) async {
    final sharedPreferences = await _instance;
    return sharedPreferences.getDouble(key) ?? 0.0;
  }

  static Future<int> getInt(String key) async {
    final sharedPreferences = await _instance;
    return sharedPreferences.getInt(key) ?? 0;
  }

  static Future<String> getString(String key) async {
    final sharedPreferences = await _instance;
    return sharedPreferences.getString(key) ?? '';
  }
}
