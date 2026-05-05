import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';

class SecureStorage {
  const SecureStorage._();
  static const SecureStorage instance = SecureStorage._();

  static const _nativeStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _userIdKey = 'user_id';

  static Box? _box;

  static Future<void> initWeb() async {
    if (kIsWeb) {
      _box = await Hive.openBox('auth_storage');
    }
  }

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    if (kIsWeb) {
      await _box?.put(_accessTokenKey, accessToken);
      await _box?.put(_refreshTokenKey, refreshToken);
    } else {
      try {
        await Future.wait([
          _nativeStorage.write(key: _accessTokenKey, value: accessToken),
          _nativeStorage.write(key: _refreshTokenKey, value: refreshToken),
        ]);
      } catch (_) {}
    }
  }

  Future<String?> getAccessToken() async {
    if (kIsWeb) return _box?.get(_accessTokenKey) as String?;
    try {
      return await _nativeStorage.read(key: _accessTokenKey);
    } catch (_) {
      return null;
    }
  }

  Future<String?> getRefreshToken() async {
    if (kIsWeb) return _box?.get(_refreshTokenKey) as String?;
    try {
      return await _nativeStorage.read(key: _refreshTokenKey);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveUserId(String userId) async {
    if (kIsWeb) {
      await _box?.put(_userIdKey, userId);
    } else {
      try {
        await _nativeStorage.write(key: _userIdKey, value: userId);
      } catch (_) {}
    }
  }

  Future<String?> getUserId() async {
    if (kIsWeb) return _box?.get(_userIdKey) as String?;
    try {
      return await _nativeStorage.read(key: _userIdKey);
    } catch (_) {
      return null;
    }
  }

  Future<void> clear() async {
    if (kIsWeb) {
      await _box?.clear();
    } else {
      try {
        await _nativeStorage.deleteAll();
      } catch (_) {}
    }
  }
}
