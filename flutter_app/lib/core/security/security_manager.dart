import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/logger.dart';

/// Security manager for data encryption and secure operations
class SecurityManager {
  static final SecurityManager _instance = SecurityManager._internal();
  factory SecurityManager() => _instance;
  SecurityManager._internal();

  SharedPreferences? _prefs;
  String? _encryptionKey;
  bool _isInitialized = false;

  // Security configuration
  static const String _keyPrefix = 'secure_';
  static const String _encryptionKeyKey = 'encryption_key';
  static const int _keyLength = 32; // 256-bit key
  static const int _ivLength = 16; // 128-bit IV

  /// Initialize security manager
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      Logger.info('Initializing security manager');
      
      _prefs = await SharedPreferences.getInstance();
      await _initializeEncryptionKey();
      
      _isInitialized = true;
      Logger.info('Security manager initialized');
    } catch (e) {
      Logger.error('Failed to initialize security manager', error: e);
      rethrow;
    }
  }

  /// Initialize or retrieve encryption key
  Future<void> _initializeEncryptionKey() async {
    if (_prefs == null) return;

    // Try to get existing key
    final existingKey = _prefs!.getString(_encryptionKeyKey);
    
    if (existingKey != null) {
      _encryptionKey = existingKey;
      Logger.debug('Retrieved existing encryption key');
    } else {
      // Generate new key
      _encryptionKey = _generateSecureKey();
      await _prefs!.setString(_encryptionKeyKey, _encryptionKey!);
      Logger.debug('Generated new encryption key');
    }
  }

  /// Generate a secure random key
  String _generateSecureKey() {
    final random = Random.secure();
    final bytes = Uint8List(_keyLength);
    
    for (int i = 0; i < _keyLength; i++) {
      bytes[i] = random.nextInt(256);
    }
    
    return base64Encode(bytes);
  }

  /// Encrypt sensitive data
  Future<String> encryptData(String data) async {
    try {
      if (!_isInitialized || _encryptionKey == null) {
        throw SecurityException('Security manager not initialized');
      }

      // Generate random IV
      final random = Random.secure();
      final iv = Uint8List(_ivLength);
      for (int i = 0; i < _ivLength; i++) {
        iv[i] = random.nextInt(256);
      }

      // Convert data to bytes
      final dataBytes = utf8.encode(data);
      final keyBytes = base64Decode(_encryptionKey!);

      // Simple XOR encryption (in production, use AES)
      final encrypted = _xorEncrypt(dataBytes, keyBytes, iv);

      // Combine IV and encrypted data
      final combined = Uint8List(iv.length + encrypted.length);
      combined.setRange(0, iv.length, iv);
      combined.setRange(iv.length, combined.length, encrypted);

      return base64Encode(combined);
    } catch (e) {
      Logger.error('Data encryption failed', error: e);
      throw SecurityException('Failed to encrypt data: ${e.toString()}');
    }
  }

  /// Decrypt sensitive data
  Future<String> decryptData(String encryptedData) async {
    try {
      if (!_isInitialized || _encryptionKey == null) {
        throw SecurityException('Security manager not initialized');
      }

      final combined = base64Decode(encryptedData);
      
      if (combined.length < _ivLength) {
        throw SecurityException('Invalid encrypted data format');
      }

      // Extract IV and encrypted data
      final iv = combined.sublist(0, _ivLength);
      final encrypted = combined.sublist(_ivLength);
      final keyBytes = base64Decode(_encryptionKey!);

      // Decrypt data
      final decrypted = _xorDecrypt(encrypted, keyBytes, iv);

      return utf8.decode(decrypted);
    } catch (e) {
      Logger.error('Data decryption failed', error: e);
      throw SecurityException('Failed to decrypt data: ${e.toString()}');
    }
  }

  /// Simple XOR encryption (replace with AES in production)
  Uint8List _xorEncrypt(Uint8List data, Uint8List key, Uint8List iv) {
    final encrypted = Uint8List(data.length);
    
    for (int i = 0; i < data.length; i++) {
      final keyByte = key[i % key.length];
      final ivByte = iv[i % iv.length];
      encrypted[i] = data[i] ^ keyByte ^ ivByte;
    }
    
    return encrypted;
  }

  /// Simple XOR decryption (replace with AES in production)
  Uint8List _xorDecrypt(Uint8List encrypted, Uint8List key, Uint8List iv) {
    final decrypted = Uint8List(encrypted.length);
    
    for (int i = 0; i < encrypted.length; i++) {
      final keyByte = key[i % key.length];
      final ivByte = iv[i % iv.length];
      decrypted[i] = encrypted[i] ^ keyByte ^ ivByte;
    }
    
    return decrypted;
  }

  /// Store encrypted data
  Future<void> storeSecureData(String key, String data) async {
    try {
      if (_prefs == null) {
        throw SecurityException('SharedPreferences not initialized');
      }

      final encryptedData = await encryptData(data);
      await _prefs!.setString('$_keyPrefix$key', encryptedData);
      
      Logger.debug('Stored encrypted data for key: $key');
    } catch (e) {
      Logger.error('Failed to store secure data', error: e);
      throw SecurityException('Failed to store secure data: ${e.toString()}');
    }
  }

  /// Retrieve encrypted data
  Future<String?> getSecureData(String key) async {
    try {
      if (_prefs == null) {
        throw SecurityException('SharedPreferences not initialized');
      }

      final encryptedData = _prefs!.getString('$_keyPrefix$key');
      if (encryptedData == null) {
        return null;
      }

      final decryptedData = await decryptData(encryptedData);
      Logger.debug('Retrieved encrypted data for key: $key');
      
      return decryptedData;
    } catch (e) {
      Logger.error('Failed to get secure data', error: e);
      return null;
    }
  }

  /// Remove encrypted data
  Future<void> removeSecureData(String key) async {
    try {
      if (_prefs == null) return;

      await _prefs!.remove('$_keyPrefix$key');
      Logger.debug('Removed encrypted data for key: $key');
    } catch (e) {
      Logger.error('Failed to remove secure data', error: e);
    }
  }

  /// Hash sensitive data (one-way)
  String hashData(String data, {String? salt}) {
    try {
      final saltBytes = salt != null ? utf8.encode(salt) : _generateSalt();
      final dataBytes = utf8.encode(data);
      final combined = Uint8List(dataBytes.length + saltBytes.length);
      
      combined.setRange(0, dataBytes.length, dataBytes);
      combined.setRange(dataBytes.length, combined.length, saltBytes);

      final digest = sha256.convert(combined);
      return digest.toString();
    } catch (e) {
      Logger.error('Data hashing failed', error: e);
      throw SecurityException('Failed to hash data: ${e.toString()}');
    }
  }

  /// Generate random salt
  Uint8List _generateSalt() {
    final random = Random.secure();
    final salt = Uint8List(16);
    
    for (int i = 0; i < 16; i++) {
      salt[i] = random.nextInt(256);
    }
    
    return salt;
  }

  /// Validate data integrity
  bool validateDataIntegrity(String data, String expectedHash, {String? salt}) {
    try {
      final actualHash = hashData(data, salt: salt);
      return actualHash == expectedHash;
    } catch (e) {
      Logger.error('Data integrity validation failed', error: e);
      return false;
    }
  }

  /// Generate secure session token
  String generateSessionToken() {
    try {
      final random = Random.secure();
      final bytes = Uint8List(32);
      
      for (int i = 0; i < 32; i++) {
        bytes[i] = random.nextInt(256);
      }
      
      final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final tokenData = base64Encode(bytes) + timestamp;
      
      return hashData(tokenData);
    } catch (e) {
      Logger.error('Session token generation failed', error: e);
      throw SecurityException('Failed to generate session token: ${e.toString()}');
    }
  }

  /// Validate API key format
  bool isValidApiKey(String apiKey) {
    try {
      // Basic API key validation
      if (apiKey.isEmpty || apiKey.length < 20) {
        return false;
      }

      // Check for valid base64 characters
      final base64Pattern = RegExp(r'^[A-Za-z0-9+/]*={0,2}$');
      return base64Pattern.hasMatch(apiKey);
    } catch (e) {
      Logger.error('API key validation failed', error: e);
      return false;
    }
  }

  /// Sanitize user input
  String sanitizeInput(String input) {
    try {
      // Remove potentially dangerous characters
      String sanitized = input
          .replaceAll(RegExp(r'[<>"\']'), '')
          .replaceAll(RegExp(r'[&]'), '&amp;')
          .trim();

      // Limit length
      if (sanitized.length > 1000) {
        sanitized = sanitized.substring(0, 1000);
      }

      return sanitized;
    } catch (e) {
      Logger.error('Input sanitization failed', error: e);
      return '';
    }
  }

  /// Clear all secure data
  Future<void> clearAllSecureData() async {
    try {
      if (_prefs == null) return;

      final keys = _prefs!.getKeys()
          .where((key) => key.startsWith(_keyPrefix))
          .toList();

      for (final key in keys) {
        await _prefs!.remove(key);
      }

      Logger.info('Cleared all secure data');
    } catch (e) {
      Logger.error('Failed to clear secure data', error: e);
    }
  }

  /// Get security status
  SecurityStatus getSecurityStatus() {
    return SecurityStatus(
      isInitialized: _isInitialized,
      hasEncryptionKey: _encryptionKey != null,
      secureDataCount: _getSecureDataCount(),
    );
  }

  /// Get count of stored secure data items
  int _getSecureDataCount() {
    if (_prefs == null) return 0;
    
    return _prefs!.getKeys()
        .where((key) => key.startsWith(_keyPrefix))
        .length;
  }

  /// Dispose security manager
  void dispose() {
    Logger.info('Disposing security manager');
    
    _encryptionKey = null;
    _isInitialized = false;
  }
}

/// Security exception
class SecurityException implements Exception {
  final String message;
  
  const SecurityException(this.message);
  
  @override
  String toString() => 'SecurityException: $message';
}

/// Security status information
class SecurityStatus {
  final bool isInitialized;
  final bool hasEncryptionKey;
  final int secureDataCount;

  const SecurityStatus({
    required this.isInitialized,
    required this.hasEncryptionKey,
    required this.secureDataCount,
  });

  @override
  String toString() {
    return 'SecurityStatus(initialized: $isInitialized, hasKey: $hasEncryptionKey, dataCount: $secureDataCount)';
  }
}