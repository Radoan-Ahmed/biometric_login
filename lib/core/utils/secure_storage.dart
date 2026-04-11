import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  static const _kUserId       = 'user_id';
  static const _kAccessToken  = 'access_token';
  static const _kRefreshToken = 'refresh_token';
  static const _kIsRegistered = 'is_biometric_registered';
  static const _kUserPhone    = 'user_phone';
  static const _kUserEmail    = 'user_email';
  static const _kUserName     = 'user_name';

  // ── Write ─────────────────────────────────
  static Future<void> saveUserId(String id) =>
      _storage.write(key: _kUserId, value: id);

  static Future<void> saveAccessToken(String t) =>
      _storage.write(key: _kAccessToken, value: t);

  static Future<void> saveRefreshToken(String t) =>
      _storage.write(key: _kRefreshToken, value: t);

  static Future<void> saveRegistrationStatus(bool registered) =>
      _storage.write(key: _kIsRegistered, value: registered.toString());

  static Future<void> saveUserInfo({String? phone, String? email, String? name}) async {
    if (phone != null) await _storage.write(key: _kUserPhone, value: phone);
    if (email != null) await _storage.write(key: _kUserEmail, value: email);
    if (name  != null) await _storage.write(key: _kUserName,  value: name);
  }

  // ── Read ──────────────────────────────────
  static Future<String?> getUserId()       => _storage.read(key: _kUserId);
  static Future<String?> getAccessToken()  => _storage.read(key: _kAccessToken);
  static Future<String?> getRefreshToken() => _storage.read(key: _kRefreshToken);
  static Future<String?> getUserPhone()    => _storage.read(key: _kUserPhone);
  static Future<String?> getUserEmail()    => _storage.read(key: _kUserEmail);
  static Future<String?> getUserName()     => _storage.read(key: _kUserName);

  static Future<bool> isRegistered() async {
    final val = await _storage.read(key: _kIsRegistered);
    return val == 'true';
  }

  // ── Clear ─────────────────────────────────
  static Future<void> clearAll() => _storage.deleteAll();
}
