// lib/match_making/core/credential_storage_service.dart
/**
 * Credential Storage Service
 * 
 * Securely stores user login credentials (phone + password) locally
 * Enables "Remember Me" functionality and auto-login
 * 
 * Security considerations:
 * - Uses flutter_secure_storage for encrypted local storage
 * - Credentials encrypted with device-level encryption
 * - Never sends credentials to any service except during login
 * - User consent required via Remember Me checkbox
 */

import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:crypto/crypto.dart';

class StoredCredentials {
  final String phone;
  final String password;
  final DateTime savedAt;
  final String? deviceId;
  final bool rememberMe;

  StoredCredentials({
    required this.phone,
    required this.password,
    required this.savedAt,
    this.deviceId,
    this.rememberMe = true,
  });

  Map<String, dynamic> toJson() => {
    'phone': phone,
    'password': password,
    'savedAt': savedAt.toIso8601String(),
    'deviceId': deviceId,
    'rememberMe': rememberMe,
  };

  factory StoredCredentials.fromJson(Map<String, dynamic> json) {
    return StoredCredentials(
      phone: json['phone'] as String,
      password: json['password'] as String,
      savedAt: DateTime.parse(json['savedAt'] as String),
      deviceId: json['deviceId'] as String?,
      rememberMe: json['rememberMe'] as bool? ?? true,
    );
  }
}

class CredentialStorageService {
  static const String _credentialKey = 'aurum_stored_credentials';
  static const String _rememberMeKey = 'aurum_remember_me_enabled';
  static const String _lastLoginKey = 'aurum_last_login_phone';
  static const String _loginHistoryKey = 'aurum_login_history';
  
  static final CredentialStorageService _instance =
      CredentialStorageService._internal();

  factory CredentialStorageService() => _instance;
  CredentialStorageService._internal();

  final _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
      keyCipherAlgorithm:
          KeyCipherAlgorithm.RSA_ECB_OAEPwithSHA_256andMGF1Padding,
      storageCipherAlgorithm: StorageCipherAlgorithm.AES_GCM_NoPadding,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  /// Save credentials with Remember Me option
  /// User must explicitly opt-in via checkbox
  Future<bool> saveCredentials({
    required String phone,
    required String password,
    required bool rememberMe,
    String? deviceId,
  }) async {
    try {
      if (!rememberMe) {
        // Don't store if user didn't check Remember Me
        await clearCredentials();
        return true;
      }

      final credentials = StoredCredentials(
        phone: phone,
        password: password,
        savedAt: DateTime.now(),
        deviceId: deviceId,
        rememberMe: rememberMe,
      );

      final credentialsJson = jsonEncode(credentials.toJson());
      
      // Store encrypted credentials
      await _storage.write(
        key: _credentialKey,
        value: credentialsJson,
      );

      // Store Remember Me preference
      await _storage.write(
        key: _rememberMeKey,
        value: rememberMe.toString(),
      );

      // Update last login phone
      await _storage.write(
        key: _lastLoginKey,
        value: phone,
      );

      // Add to login history
      await _addToLoginHistory(phone);

      return true;
    } catch (e) {
      print('Error saving credentials: $e');
      return false;
    }
  }

  /// Retrieve stored credentials if available and Remember Me is enabled
  Future<StoredCredentials?> getStoredCredentials() async {
    try {
      final credentialsJson =
          await _storage.read(key: _credentialKey);
      
      if (credentialsJson == null) {
        return null;
      }

      final rememberMeEnabled =
          await _storage.read(key: _rememberMeKey);
      
      if (rememberMeEnabled != 'true') {
        // Remember Me was disabled, clear stored credentials
        await clearCredentials();
        return null;
      }

      final jsonData = jsonDecode(credentialsJson);
      final credentials = StoredCredentials.fromJson(jsonData);

      // Validate credentials are still recent (not older than 90 days)
      final ageInDays = DateTime.now().difference(credentials.savedAt).inDays;
      if (ageInDays > 90) {
        // Clear old credentials
        await clearCredentials();
        return null;
      }

      return credentials;
    } catch (e) {
      print('Error retrieving credentials: $e');
      return null;
    }
  }

  /// Check if Remember Me is enabled
  Future<bool> isRememberMeEnabled() async {
    try {
      final value = await _storage.read(key: _rememberMeKey);
      return value == 'true';
    } catch (e) {
      return false;
    }
  }

  /// Get last login phone number
  Future<String?> getLastLoginPhone() async {
    try {
      return await _storage.read(key: _lastLoginKey);
    } catch (e) {
      return null;
    }
  }

  /// Get login history (list of previously used phone numbers)
  Future<List<String>> getLoginHistory() async {
    try {
      final historyJson = await _storage.read(key: _loginHistoryKey);
      if (historyJson == null) return [];

      final List<dynamic> history = jsonDecode(historyJson);
      return history.map((e) => e.toString()).toList();
    } catch (e) {
      return [];
    }
  }

  /// Add phone to login history
  Future<void> _addToLoginHistory(String phone) async {
    try {
      final history = await getLoginHistory();
      
      // Remove if already exists (to maintain most recent at top)
      history.removeWhere((h) => h == phone);
      
      // Add to beginning
      history.insert(0, phone);
      
      // Keep only last 5 logins
      if (history.length > 5) {
        history.removeRange(5, history.length);
      }

      await _storage.write(
        key: _loginHistoryKey,
        value: jsonEncode(history),
      );
    } catch (e) {
      print('Error updating login history: $e');
    }
  }

  /// Clear all stored credentials
  /// Called on logout or when user explicitly clears Remember Me
  Future<bool> clearCredentials() async {
    try {
      await Future.wait([
        _storage.delete(key: _credentialKey),
        _storage.delete(key: _rememberMeKey),
        // Note: Keep login history for convenience
      ]);
      return true;
    } catch (e) {
      print('Error clearing credentials: $e');
      return false;
    }
  }

  /// Clear all credentials and history
  /// Called on account deletion or manual user request
  Future<bool> clearAllData() async {
    try {
      await Future.wait([
        _storage.delete(key: _credentialKey),
        _storage.delete(key: _rememberMeKey),
        _storage.delete(key: _lastLoginKey),
        _storage.delete(key: _loginHistoryKey),
      ]);
      return true;
    } catch (e) {
      print('Error clearing all credential data: $e');
      return false;
    }
  }

  /// Calculate credential age (in days)
  Future<int?> getCredentialAgeDays() async {
    try {
      final credentials = await getStoredCredentials();
      if (credentials == null) return null;

      final ageDays = DateTime.now().difference(credentials.savedAt).inDays;
      return ageDays;
    } catch (e) {
      return null;
    }
  }

  /// Check if credentials need refresh (older than 30 days)
  /// Admin might want to force password reset for security
  Future<bool> areCredentialsStale() async {
    try {
      final ageDays = await getCredentialAgeDays();
      if (ageDays == null) return false;

      return ageDays > 30; // Warn user if credentials are older than 30 days
    } catch (e) {
      return false;
    }
  }

  /// Export credentials hash for verification
  /// Used to verify stored credentials match what's on backend
  Future<String?> getCredentialsHash() async {
    try {
      final credentials = await getStoredCredentials();
      if (credentials == null) return null;

      final combinedString = '${credentials.phone}:${credentials.password}';
      return sha256.convert(utf8.encode(combinedString)).toString();
    } catch (e) {
      return null;
    }
  }
}
