// lib/services/secure_storage.dart
import 'package:egtanem_application/core/constants/constant.dart';
import 'package:egtanem_application/core/utilities/shared_pref.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  static const _storage = FlutterSecureStorage();
  static const _keyToken = 'auth_token';
  static const _keyRefreshToken = 'refresh_token';
  static Future<void> storeRefreshToken(String token) async {
    await _storage.write(key: _keyRefreshToken, value: token);
  }

  static Future<String?> getRefreshToken() async {
    return await _storage.read(key: _keyRefreshToken);
  }

  static Future<void> clear() async {
    await SharedPrefHelper.removeData(Constants.accessTokenExpiresAt);
    await SharedPrefHelper.removeData(Constants.refreshTokenExpiresAt);
    await SharedPrefHelper.removeData(Constants.legacyAccessTokenExpiresAt);
    await SharedPrefHelper.removeData(Constants.legacyRefreshTokenExpiresAt);
    await SharedPrefHelper.removeData(Constants.shardName);
    await SharedPrefHelper.removeData(Constants.shardEmail);
    await _storage.deleteAll();
  }

  static Future<void> storeAccessToken(String token) async {
    await _storage.write(key: _keyToken, value: token);
  }

  static Future<String?> getAccessToken() async {
    return await _storage.read(key: _keyToken);
  }

  static Future<void> deleteAccessToken() async {
    await _storage.delete(key: _keyToken);
  }
}
