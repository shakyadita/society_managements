import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Secure, persistent storage for the logged-in session (JWT + minimal profile).
class AuthStorage {
  AuthStorage._();

  static const _storage = FlutterSecureStorage();

  static const _tokenKey = 'auth_token';
  static const _roleKey = 'auth_role';
  static const _nameKey = 'auth_name';
  static const _idKey = 'auth_id';

  static Future<void> saveSession({
    required String token,
    required String role,
    String? name,
    dynamic id,
  }) async {
    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(key: _roleKey, value: role);
    if (name != null) await _storage.write(key: _nameKey, value: name);
    if (id != null) await _storage.write(key: _idKey, value: '$id');
  }

  static Future<String?> readToken() => _storage.read(key: _tokenKey);

  static Future<Map<String, String?>> readSession() async {
    return {
      'token': await _storage.read(key: _tokenKey),
      'role': await _storage.read(key: _roleKey),
      'name': await _storage.read(key: _nameKey),
      'id': await _storage.read(key: _idKey),
    };
  }

  static Future<void> clear() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _roleKey);
    await _storage.delete(key: _nameKey);
    await _storage.delete(key: _idKey);
  }
}
