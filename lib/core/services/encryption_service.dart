import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/app_constants.dart';

class EncryptionService {
  EncryptionService._();
  static final EncryptionService instance = EncryptionService._();

  final _secureStorage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );

  late encrypt.Key _encryptionKey;
  late encrypt.IV _iv;
  late encrypt.Encrypter _encrypter;
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    String? storedKey = await _secureStorage.read(
      key: AppConstants.keyEncryptionKey,
    );

    if (storedKey == null) {
      // Generate new encryption key
      final key = _generateSecureKey(32);
      await _secureStorage.write(
        key: AppConstants.keyEncryptionKey,
        value: base64Encode(key),
      );
      storedKey = base64Encode(key);
    }

    final keyBytes = base64Decode(storedKey);
    _encryptionKey = encrypt.Key(Uint8List.fromList(keyBytes));
    _iv = encrypt.IV.fromLength(16);
    _encrypter = encrypt.Encrypter(encrypt.AES(_encryptionKey));

    _isInitialized = true;
  }

  Uint8List _generateSecureKey(int length) {
    final random = Random.secure();
    return Uint8List.fromList(
      List.generate(length, (_) => random.nextInt(256)),
    );
  }

  /// Encrypts a string and returns base64 encoded result
  String encryptText(String plainText) {
    if (!_isInitialized) {
      throw Exception('EncryptionService not initialized');
    }
    
    if (plainText.isEmpty) return '';
    
    final encrypted = _encrypter.encrypt(plainText, iv: _iv);
    return encrypted.base64;
  }

  /// Decrypts a base64 encoded string
  String decryptText(String encryptedText) {
    if (!_isInitialized) {
      throw Exception('EncryptionService not initialized');
    }
    
    if (encryptedText.isEmpty) return '';
    
    try {
      final encrypted = encrypt.Encrypted.fromBase64(encryptedText);
      return _encrypter.decrypt(encrypted, iv: _iv);
    } catch (e) {
      // Return original text if decryption fails (might be unencrypted)
      return encryptedText;
    }
  }

  /// Encrypts binary data and returns base64 encoded result
  String encryptBytes(Uint8List data) {
    if (!_isInitialized) {
      throw Exception('EncryptionService not initialized');
    }
    
    if (data.isEmpty) return '';
    
    final encrypted = _encrypter.encryptBytes(data, iv: _iv);
    return encrypted.base64;
  }

  /// Decrypts base64 encoded string to binary data
  Uint8List decryptBytes(String encryptedData) {
    if (!_isInitialized) {
      throw Exception('EncryptionService not initialized');
    }
    
    if (encryptedData.isEmpty) return Uint8List(0);
    
    try {
      final encrypted = encrypt.Encrypted.fromBase64(encryptedData);
      return Uint8List.fromList(_encrypter.decryptBytes(encrypted, iv: _iv));
    } catch (e) {
      return Uint8List(0);
    }
  }

  /// Hash a PIN for secure storage comparison
  String hashPin(String pin) {
    final bytes = utf8.encode(pin);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Verify PIN against stored hash
  bool verifyPin(String pin, String storedHash) {
    return hashPin(pin) == storedHash;
  }

  /// Generate a random salt
  String generateSalt() {
    return base64Encode(_generateSecureKey(16));
  }

  /// Hash with salt for extra security
  String hashWithSalt(String data, String salt) {
    final saltedData = data + salt;
    final bytes = utf8.encode(saltedData);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Re-encrypt all data with a new key (for key rotation)
  Future<void> rotateEncryptionKey() async {
    // Store old key temporarily
    final oldKey = _encryptionKey;
    final oldEncrypter = _encrypter;

    // Generate new key
    final newKeyBytes = _generateSecureKey(32);
    await _secureStorage.write(
      key: AppConstants.keyEncryptionKey,
      value: base64Encode(newKeyBytes),
    );

    // Update instance variables
    _encryptionKey = encrypt.Key(Uint8List.fromList(newKeyBytes));
    _encrypter = encrypt.Encrypter(encrypt.AES(_encryptionKey));

    // Note: The actual re-encryption of data should be handled
    // by the repository/data layer that stores the encrypted data
  }

  /// Securely wipe all encryption data (for account deletion)
  Future<void> wipeEncryptionData() async {
    await _secureStorage.delete(key: AppConstants.keyEncryptionKey);
    _isInitialized = false;
  }
}
