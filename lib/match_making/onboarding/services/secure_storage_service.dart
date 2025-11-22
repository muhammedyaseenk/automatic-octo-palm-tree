import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/profile_data.dart';

class SecureStorageService {
  static const String _profileKey = 'aurum_profile_encrypted';
  static const String _sessionKey = 'aurum_session';
  
  // Generate session-based encryption key
  static String _getEncryptionKey() {
    if (kIsWeb) {
      try {
        final sessionId = web.window.sessionStorage[_sessionKey] ?? 
                         DateTime.now().millisecondsSinceEpoch.toString();
        web.window.sessionStorage[_sessionKey] = sessionId;
        return sha256.convert(utf8.encode('aurum_$sessionId')).toString().substring(0, 32);
      } catch (e) {
        // Fallback if sessionStorage fails
        final sessionId = DateTime.now().millisecondsSinceEpoch.toString();
        return sha256.convert(utf8.encode('aurum_$sessionId')).toString().substring(0, 32);
      }
    } else {
      // For mobile, use a simpler approach
      final sessionId = DateTime.now().millisecondsSinceEpoch.toString();
      return sha256.convert(utf8.encode('aurum_$sessionId')).toString().substring(0, 32);
    }
  }

  // Simple XOR encryption for web security
  static String _encrypt(String data, String key) {
    final dataBytes = utf8.encode(data);
    final keyBytes = utf8.encode(key);
    final encrypted = <int>[];
    
    for (int i = 0; i < dataBytes.length; i++) {
      encrypted.add(dataBytes[i] ^ keyBytes[i % keyBytes.length]);
    }
    
    return base64.encode(encrypted);
  }

  static String _decrypt(String encryptedData, String key) {
    try {
      final encrypted = base64.decode(encryptedData);
      final keyBytes = utf8.encode(key);
      final decrypted = <int>[];
      
      for (int i = 0; i < encrypted.length; i++) {
        decrypted.add(encrypted[i] ^ keyBytes[i % keyBytes.length]);
      }
      
      return utf8.decode(decrypted);
    } catch (e) {
      return '';
    }
  }

  static Future<void> saveProfile(ProfileData profile) async {
    try {
      final jsonData = jsonEncode(profile.toJson());
      final encryptedData = _encrypt(jsonData, _getEncryptionKey());
      
      if (kIsWeb) {
        try {
          web.window.localStorage[_profileKey] = encryptedData;
        } catch (e) {
          throw Exception('Failed to save to web storage: $e');
        }
      } else {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_profileKey, encryptedData);
      }
    } catch (e) {
      throw Exception('Failed to save profile securely: $e');
    }
  }

  static Future<ProfileData?> loadProfile() async {
    try {
      String? encryptedData;
      
      if (kIsWeb) {
        try {
          encryptedData = web.window.localStorage[_profileKey];
        } catch (e) {
          return null;
        }
      } else {
        final prefs = await SharedPreferences.getInstance();
        encryptedData = prefs.getString(_profileKey);
      }
      
      if (encryptedData == null) return null;
      
      final decryptedData = _decrypt(encryptedData, _getEncryptionKey());
      if (decryptedData.isEmpty) return null;
      
      final jsonData = jsonDecode(decryptedData);
      return ProfileData.fromJson(jsonData);
    } catch (e) {
      // Clear corrupted data
      clearProfile();
      return null;
    }
  }

  static void clearProfile() async {
    if (kIsWeb) {
      try {
        web.window.localStorage.removeItem(_profileKey);
        web.window.sessionStorage.removeItem(_sessionKey);
      } catch (e) {
        // Ignore storage errors during cleanup
      }
    } else {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_profileKey);
    }
  }

  // Validate session integrity
  static bool isSessionValid() {
    if (kIsWeb) {
      try {
        return web.window.sessionStorage[_sessionKey] != null;
      } catch (e) {
        return false;
      }
    }
    return true; // For mobile, always valid
  }
}