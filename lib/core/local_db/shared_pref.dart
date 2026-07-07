import 'package:shared_preferences/shared_preferences.dart';

class SharedPref {
  Future<void> setBearerToken(String user) async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    await sharedPreferences.setString('bearerToken', user);
  }

  Future<String> getBearerToken() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    return sharedPreferences.getString('bearerToken') ?? '';
  }

  Future<void> setTheme(String value) async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    await pref.setString('theme', value);
  }

  Future<String?> getTheme() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.getString('theme');
  }

  Future<void> setScreenshotsFolderPath(String path) async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    await pref.setString('screenshotsFolderPath', path);
  }

  Future<String?> getScreenshotsFolderPath() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.getString('screenshotsFolderPath');
  }

  Future<bool> clearAll() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    return await pref.clear();
  }
}
