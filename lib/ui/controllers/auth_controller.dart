import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/models/user_model.dart';

class AuthController {
  static const String _accessTokenKey = 'token';
  static const String _userModelKey = 'user-model';

  static String? accessToken;
  static UserModel? userModel;

  // Save both token and user data
  static Future<void> saveUserData(UserModel model, String token) async {
    final SharedPreferences sharedPreferences = await SharedPreferences.getInstance();

    await sharedPreferences.setString(_accessTokenKey, token);
    await sharedPreferences.setString(_userModelKey, jsonEncode(model.toJson()));

    accessToken = token;
    userModel = model;
  }


  static Future<void> getUserData() async {
    final SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    final String? token = sharedPreferences.getString(_accessTokenKey);
    final String? userData = sharedPreferences.getString(_userModelKey);

    if (token != null && userData != null) {
      accessToken = token;
      try {
        userModel = UserModel.fromJson(jsonDecode(userData));
      } catch (_) {
        // If parsing fails, clear corrupt user data but keep token
        await sharedPreferences.remove(_userModelKey);
        userModel = null;
      }
    }
  }


  static Future<bool> isUserAlreadyLoggedIn() async {
    final SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    return sharedPreferences.containsKey(_accessTokenKey);
  }


  static Future<bool> isUserAlreadyLoggedIs() => isUserAlreadyLoggedIn();


  static Future<void> clearUserData() async {
    final SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    await sharedPreferences.remove(_accessTokenKey);
    await sharedPreferences.remove(_userModelKey);
    accessToken = null;
    userModel = null;
  }
}
