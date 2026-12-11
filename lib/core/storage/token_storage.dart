import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  static const _key = 'englishCoachToken';
  static const _role = 'englishCoachRole';

  Future<String?> read() => _storage.read(key: _key);

  Future<String?> readRole() => _storage.read(key: _role);

  Future<void> write(String token) => _storage.write(key: _key, value: token);

  Future<void> writeRole(String role) => _storage.write(key: _role, value: role);

  Future<void> clear() async {
    await _storage.delete(key: _key);
    await _storage.delete(key: _role);
  }
}
