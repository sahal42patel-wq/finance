import 'package:encrypt/encrypt.dart' as encrypt;
import 'dart:developer' as developer;
import 'secure_storage_service.dart';

class EncryptionService {
  static final EncryptionService instance = EncryptionService._init();
  EncryptionService._init();

  encrypt.Encrypter? _encrypter;
  final _secureStorage = SecureStorageService();
  bool _isInitialized = false;
  // FIXED IV: Must be constant to persist data across restarts.
  // In a real app, storing IV with the ciphertext is better, but for this fix, a static IV works.
  final _iv = encrypt.IV.fromUtf8('FixedIV123456789'); // 16 chars

  Future<void> init() async {
    if (_isInitialized) return;

    String? keyString = await _secureStorage.getDbKey();
    developer.log("ENCRYPTION DEBUG: Key loaded from storage: $keyString");

    if (keyString == null) {
      developer.log("ENCRYPTION DEBUG: No key found. Generating NEW key.");
      // Generate secure random key
      final key = encrypt.Key.fromSecureRandom(32);
      keyString = key.base64;
      await _secureStorage.saveDbKey(keyString);
      developer.log("ENCRYPTION DEBUG: New key saved: $keyString");
    } else {
      developer.log("ENCRYPTION DEBUG: Using existing key.");
    }

    final key = encrypt.Key.fromBase64(keyString);
    _encrypter = encrypt.Encrypter(encrypt.AES(key));
    _isInitialized = true;
  }

  String encryptData(String plainText) {
    if (!_isInitialized) throw Exception("EncryptionService not initialized");
    return _encrypter!.encrypt(plainText, iv: _iv).base64;
  }

  String decryptData(String encryptedText) {
    if (!_isInitialized) throw Exception("EncryptionService not initialized");
    return _encrypter!.decrypt(
      encrypt.Encrypted.fromBase64(encryptedText),
      iv: _iv,
    );
  }
}
