// lib/services/secure_storage.dart
import 'package:egtanem_application/core/constants/constant.dart';
import 'package:egtanem_application/core/utilities/shared_pref.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class RememberedCredentials {
  const RememberedCredentials({
    required this.email,
    required this.password,
  });

  final String email;
  final String password;
}

class SecureStorage {
  static const _storage = FlutterSecureStorage();
  static const _keyToken = 'auth_token';
  static const _keyRefreshToken = 'refresh_token';
  static const _keyRememberEmail = 'remember_email';
  static const _keyRememberPassword = 'remember_password';

  static Future<void> storeRefreshToken(String token) async {
    await _storage.write(key: _keyRefreshToken, value: token);
  }

  static Future<String?> getRefreshToken() async {
    return await _storage.read(key: _keyRefreshToken);
  }

  /// Clears the active session only. Remember-me credentials are kept so
  /// logout does not wipe saved login fields.
  static Future<void> clear() async {
    await SharedPrefHelper.removeData(Constants.accessTokenExpiresAt);
    await SharedPrefHelper.removeData(Constants.refreshTokenExpiresAt);
    await SharedPrefHelper.removeData(Constants.legacyAccessTokenExpiresAt);
    await SharedPrefHelper.removeData(Constants.legacyRefreshTokenExpiresAt);
    await SharedPrefHelper.removeData(Constants.shardName);
    await SharedPrefHelper.removeData(Constants.shardEmail);
    await SharedPrefHelper.removeData(Constants.userId);
    await _storage.delete(key: _keyToken);
    await _storage.delete(key: _keyRefreshToken);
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

  static Future<void> saveRememberedCredentials({
    required String email,
    required String password,
  }) async {
    await _storage.write(key: _keyRememberEmail, value: email);
    await _storage.write(key: _keyRememberPassword, value: password);
  }

  static Future<RememberedCredentials?> getRememberedCredentials() async {
    final email = await _storage.read(key: _keyRememberEmail);
    final password = await _storage.read(key: _keyRememberPassword);
    if (email == null ||
        email.isEmpty ||
        password == null ||
        password.isEmpty) {
      return null;
    }
    return RememberedCredentials(email: email, password: password);
  }

  static Future<void> clearRememberedCredentials() async {
    await _storage.delete(key: _keyRememberEmail);
    await _storage.delete(key: _keyRememberPassword);
  }
}
