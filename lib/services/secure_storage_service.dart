import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Stores small private values ENCRYPTED in the iOS Keychain or
/// Android KeyStore, instead of plain text like SharedPreferences.
class SecureStorageService {
  const SecureStorageService();

  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _nicknameKey = 'nickname';

  Future<String?> loadNickname() => _storage.read(key: _nicknameKey);

  Future<void> saveNickname(String nickname) {
    return _storage.write(key: _nicknameKey, value: nickname);
  }
}
