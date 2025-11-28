import 'package:flutter/foundation.dart';
import 'enterprise_api_service.dart';

/// Enterprise Authentication Controller for Aurum Matrimony Platform
/// Features: Multi-factor auth, biometric login, session management,
/// security monitoring, compliance tracking
enum EnterpriseAuthState { 
  initial, 
  loading, 
  authenticated, 
  unauthenticated, 
  mfaRequired,
  biometricRequired,
  suspended,
  error 
}

enum AuthMethod { password, biometric, otp, socialLogin }

class EnterpriseAuthController extends ChangeNotifier {
  final EnterpriseApiService _api = EnterpriseApiService();
  String _mask(String? t) {
    if (t == null) return '<null>';
    if (t.length <= 12) return t;
    return '${t.substring(0,8)}...${t.substring(t.length-4)}';
  }
  
  // State management
  EnterpriseAuthState _state = EnterpriseAuthState.initial;
  EnterpriseUser? _user;
  String? _errorMessage;
  String? _errorCode;
  DateTime? _lastActivity;
  List<EnterpriseAuthSession> _activeSessions = [];
  
  // Security features
  int _failedAttempts = 0;
  DateTime? _lockoutUntil;
  bool _biometricEnabled = false;
  bool _mfaEnabled = false;
  
  // Getters
  EnterpriseAuthState get state => _state;
  EnterpriseUser? get user => _user;
  String? get errorMessage => _errorMessage;
  String? get errorCode => _errorCode;
  bool get isAuthenticated => _state == EnterpriseAuthState.authenticated;
  bool get isLocked => _lockoutUntil != null && DateTime.now().isBefore(_lockoutUntil!);
  bool get biometricEnabled => _biometricEnabled;
  bool get mfaEnabled => _mfaEnabled;
  List<EnterpriseAuthSession> get activeSessions => _activeSessions;

  /// Initialize authentication system
  Future<void> initialize() async {
    await _api.loadTokens();
    await _loadSecuritySettings();
    
    if (_api.isAuthenticated) {
      await _validateSession();
    } else {
      _setState(EnterpriseAuthState.unauthenticated);
    }
  }

  /// Enterprise login with multiple authentication methods
  Future<bool> login({
    required String email,
    required String password,
    AuthMethod method = AuthMethod.password,
    String? otpCode,
    String? deviceId,
  }) async {
    if (isLocked) {
      _setError('Account temporarily locked. Try again later.', 'ACCOUNT_LOCKED');
      return false;
    }

    _setState(EnterpriseAuthState.loading);
    _clearError();

    try {
      final loginData = {
        'email': email,
        'password': password,
        'auth_method': method.name,
        'device_id': deviceId ?? await _getDeviceId(),
        'client_info': await _getClientInfo(),
      };

      if (otpCode != null) {
        loginData['otp_code'] = otpCode;
      }

      final response = await _api.post('/identity/login', body: loginData);

      if (response.success) {
        final data = response.data;
        
        // Check if MFA is required
        if (data['mfa_required'] == true) {
          _setState(EnterpriseAuthState.mfaRequired);
          return false;
        }

        // Save tokens and user data
        await _api.saveTokens(
          data['access_token'],
          data['refresh_token'],
          expiresIn: data['expires_in'],
        );

        // Debug: print masked tokens (safe for logs)
        try {
          print('[EnterpriseAuth] Saved tokens access=${_mask(data['access_token'])} refresh=${_mask(data['refresh_token'])}');
        } catch (_) {}

        _user = EnterpriseUser.fromJson(data['user']);
        _failedAttempts = 0;
        _lockoutUntil = null;
        _lastActivity = DateTime.now();
        
        // Load user security settings
        await _loadUserSecuritySettings();
        
        // Track login event
        await _trackSecurityEvent('LOGIN_SUCCESS', {
          'method': method.name,
          'device_id': deviceId,
        });

        _setState(EnterpriseAuthState.authenticated);
        return true;
      } else {
        _failedAttempts++;
        
        // Implement progressive lockout
        if (_failedAttempts >= 5) {
          _lockoutUntil = DateTime.now().add(Duration(minutes: 15));
          await _trackSecurityEvent('ACCOUNT_LOCKED', {
            'failed_attempts': _failedAttempts,
            'email': email,
          });
        }

        _setError(response.error ?? 'Login failed', response.code ?? 'LOGIN_FAILED');
        return false;
      }
    } catch (e) {
      _setError('Network error: ${e.toString()}', 'NETWORK_ERROR');
      return false;
    }
  }

  /// Multi-factor authentication verification
  Future<bool> verifyMFA(String code, {String? backupCode}) async {
    _setState(EnterpriseAuthState.loading);

    try {
      final response = await _api.post('/identity/verify-mfa', body: {
        'code': code,
        if (backupCode != null) 'backup_code': backupCode,
      });

      if (response.success) {
        final data = response.data;
        
        await _api.saveTokens(
          data['access_token'],
          data['refresh_token'],
          expiresIn: data['expires_in'],
        );

        _user = EnterpriseUser.fromJson(data['user']);
        _setState(EnterpriseAuthState.authenticated);
        
        await _trackSecurityEvent('MFA_SUCCESS');
        return true;
      } else {
        _setError(response.error ?? 'MFA verification failed', 'MFA_FAILED');
        return false;
      }
    } catch (e) {
      _setError('Network error: ${e.toString()}', 'NETWORK_ERROR');
      return false;
    }
  }

  /// Biometric authentication
  Future<bool> authenticateWithBiometric() async {
    if (!_biometricEnabled) return false;

    try {
      // This would integrate with local_auth package
      // final isAuthenticated = await _localAuth.authenticate(...);
      
      // For now, simulate biometric auth
      await Future.delayed(Duration(milliseconds: 500));
      
      if (_api.isAuthenticated) {
        await _trackSecurityEvent('BIOMETRIC_SUCCESS');
        return true;
      }
      
      return false;
    } catch (e) {
      await _trackSecurityEvent('BIOMETRIC_FAILED');
      return false;
    }
  }

  /// Register new user with enhanced security
  Future<bool> register({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    String? referralCode,
  }) async {
    _setState(EnterpriseAuthState.loading);
    _clearError();

    try {
      final response = await _api.post('/identity/register', body: {
        'email': email,
        'password': password,
        'full_name': fullName,
        'phone': phone,
        'device_id': await _getDeviceId(),
        'client_info': await _getClientInfo(),
        if (referralCode != null) 'referral_code': referralCode,
      });

      if (response.success) {
        await _trackSecurityEvent('REGISTRATION_SUCCESS', {'email': email});
        _setState(EnterpriseAuthState.unauthenticated);
        return true;
      } else {
        _setError(response.error ?? 'Registration failed', response.code ?? 'REGISTRATION_FAILED');
        return false;
      }
    } catch (e) {
      _setError('Network error: ${e.toString()}', 'NETWORK_ERROR');
      return false;
    }
  }

  /// Secure logout with session cleanup
  Future<void> logout({bool allDevices = false}) async {
    try {
      await _api.post('/identity/logout', body: {
        'all_devices': allDevices,
      });
      
      await _trackSecurityEvent('LOGOUT', {'all_devices': allDevices});
    } catch (e) {
      // Continue with local logout even if API call fails
    }

    await _api.clearTokens();
    _user = null;
    _activeSessions.clear();
    _setState(EnterpriseAuthState.unauthenticated);
  }

  /// Validate current session
  Future<void> _validateSession() async {
    try {
      final response = await _api.get('/identity/me');
      
      if (response.success) {
        _user = EnterpriseUser.fromJson(response.data);
        _lastActivity = DateTime.now();
        _setState(EnterpriseAuthState.authenticated);
      } else {
        await _api.clearTokens();
        _setState(EnterpriseAuthState.unauthenticated);
      }
    } catch (e) {
      _setState(EnterpriseAuthState.unauthenticated);
    }
  }

  /// Enable/disable MFA
  Future<bool> toggleMFA(bool enable, {String? password}) async {
    try {
      final response = await _api.post('/identity/mfa/toggle', body: {
        'enable': enable,
        if (password != null) 'password': password,
      });

      if (response.success) {
        _mfaEnabled = enable;
        await _trackSecurityEvent(enable ? 'MFA_ENABLED' : 'MFA_DISABLED');
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Get active sessions
  Future<void> fetchActiveSessions() async {
    try {
      final response = await _api.get('/identity/sessions');
      
      if (response.success) {
        _activeSessions = (response.data['sessions'] as List)
          .map((e) => EnterpriseAuthSession.fromJson(e))
          .toList();
        notifyListeners();
      }
    } catch (e) {
      // Handle error silently
    }
  }

  /// Terminate specific session
  Future<bool> terminateSession(String sessionId) async {
    try {
      final response = await _api.delete('/identity/sessions/$sessionId');
      
      if (response.success) {
        _activeSessions.removeWhere((s) => s.id == sessionId);
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Change password with security validation
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final response = await _api.post('/identity/change-password', body: {
        'current_password': currentPassword,
        'new_password': newPassword,
      });

      if (response.success) {
        await _trackSecurityEvent('PASSWORD_CHANGED');
        return true;
      } else {
        _setError(response.error ?? 'Password change failed', response.code ?? 'PASSWORD_CHANGE_FAILED');
        return false;
      }
    } catch (e) {
      _setError('Network error: ${e.toString()}', 'NETWORK_ERROR');
      return false;
    }
  }

  /// Request password reset
  Future<bool> requestPasswordReset(String email) async {
    try {
      final response = await _api.post('/identity/forgot-password', body: {
        'email': email,
      });

      return response.success;
    } catch (e) {
      return false;
    }
  }

  /// Reset password with token
  Future<bool> resetPassword(String token, String newPassword) async {
    try {
      final response = await _api.post('/identity/reset-password', body: {
        'token': token,
        'new_password': newPassword,
      });

      if (response.success) {
        await _trackSecurityEvent('PASSWORD_RESET');
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Private methods
  void _setState(EnterpriseAuthState newState) {
    _state = newState;
    notifyListeners();
  }

  void _setError(String error, String code) {
    _errorMessage = error;
    _errorCode = code;
    _state = EnterpriseAuthState.error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    _errorCode = null;
  }

  Future<void> _loadSecuritySettings() async {
    // Load security settings from local storage
  }

  Future<void> _loadUserSecuritySettings() async {
    if (_user == null) return;
    
    try {
      final response = await _api.get('/identity/security-settings');
      
      if (response.success) {
        _mfaEnabled = response.data['mfa_enabled'] ?? false;
        _biometricEnabled = response.data['biometric_enabled'] ?? false;
        notifyListeners();
      }
    } catch (e) {
      // Handle error silently
    }
  }

  Future<String> _getDeviceId() async {
    // Generate or retrieve device ID
    return 'device_${DateTime.now().millisecondsSinceEpoch}';
  }

  Future<Map<String, dynamic>> _getClientInfo() async {
    return {
      'platform': 'flutter',
      'version': '1.0.0',
      'timestamp': DateTime.now().toIso8601String(),
    };
  }

  Future<void> _trackSecurityEvent(String event, [Map<String, dynamic>? data]) async {
    try {
      await _api.post('/identity/security-events', body: {
        'event': event,
        'timestamp': DateTime.now().toIso8601String(),
        'data': data ?? {},
      });
    } catch (e) {
      // Handle error silently - security events are important but shouldn't block user flow
    }
  }
}

/// Enterprise User model with enhanced profile data
class EnterpriseUser {
  final int id;
  final String email;
  final String fullName;
  final String? phone;
  final bool isVerified;
  final bool isPremium;
  final DateTime createdAt;
  final DateTime? lastLogin;
  final Map<String, dynamic> profile;
  final List<String> roles;
  final Map<String, bool> permissions;

  EnterpriseUser({
    required this.id,
    required this.email,
    required this.fullName,
    this.phone,
    required this.isVerified,
    required this.isPremium,
    required this.createdAt,
    this.lastLogin,
    this.profile = const {},
    this.roles = const [],
    this.permissions = const {},
  });

  factory EnterpriseUser.fromJson(Map<String, dynamic> json) {
    return EnterpriseUser(
      id: json['id'],
      email: json['email'],
      fullName: json['full_name'],
      phone: json['phone'],
      isVerified: json['is_verified'] ?? false,
      isPremium: json['is_premium'] ?? false,
      createdAt: DateTime.parse(json['created_at']),
      lastLogin: json['last_login'] != null ? DateTime.parse(json['last_login']) : null,
      profile: Map<String, dynamic>.from(json['profile'] ?? {}),
      roles: List<String>.from(json['roles'] ?? []),
      permissions: Map<String, bool>.from(json['permissions'] ?? {}),
    );
  }

  bool hasRole(String role) => roles.contains(role);
  bool hasPermission(String permission) => permissions[permission] ?? false;
}

/// Enterprise Auth Session model
class EnterpriseAuthSession {
  final String id;
  final String deviceId;
  final String deviceName;
  final String ipAddress;
  final String location;
  final DateTime createdAt;
  final DateTime lastActivity;
  final bool isCurrent;

  EnterpriseAuthSession({
    required this.id,
    required this.deviceId,
    required this.deviceName,
    required this.ipAddress,
    required this.location,
    required this.createdAt,
    required this.lastActivity,
    required this.isCurrent,
  });

  factory EnterpriseAuthSession.fromJson(Map<String, dynamic> json) {
    return EnterpriseAuthSession(
      id: json['id'],
      deviceId: json['device_id'],
      deviceName: json['device_name'],
      ipAddress: json['ip_address'],
      location: json['location'],
      createdAt: DateTime.parse(json['created_at']),
      lastActivity: DateTime.parse(json['last_activity']),
      isCurrent: json['is_current'] ?? false,
    );
  }
}