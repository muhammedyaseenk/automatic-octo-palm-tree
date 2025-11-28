import 'package:flutter/foundation.dart';
import 'secure_api_client.dart';

enum AuthState { initial, loading, authenticated, unauthenticated, error }

class AuthService extends ChangeNotifier {
  final SecureApiClient _api = SecureApiClient();
  
  AuthState _state = AuthState.initial;
  User? _user;
  String? _errorMessage;

  AuthState get state => _state;
  User? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _state == AuthState.authenticated;

  Future<void> init() async {
    await _api.init();
    if (_api.isAuthenticated) {
      await fetchCurrentUser();
    } else {
      _setState(AuthState.unauthenticated);
    }
  }

  Future<bool> register({
    required String phone,
    required String password,
    String? email,
    String? whatsapp,
  }) async {
    _setState(AuthState.loading);

    final response = await _api.post('/auth/register', body: {
      'phone': phone,
      'password': password,
      if (email != null) 'email': email,
      if (whatsapp != null) 'whatsapp': whatsapp,
    });

    if (response.success) {
      _errorMessage = null;
      _setState(AuthState.unauthenticated);
      return true;
    } else {
      _errorMessage = response.error;
      _setState(AuthState.error);
      return false;
    }
  }

  Future<bool> login({
    required String phone,
    required String password,
    String? mfaCode,
  }) async {
    _setState(AuthState.loading);

    final response = await _api.post('/auth/login', body: {
      'phone': phone,
      'password': password,
      if (mfaCode != null) 'mfa_code': mfaCode,
    });

    if (response.success) {
      await _api.saveTokens(
        response.data['access_token'],
        response.data['refresh_token'],
        response.data['expires_in'],
      );
      _user = User.fromJson(response.data);
      _errorMessage = null;
      _setState(AuthState.authenticated);
      return true;
    } else {
      _errorMessage = response.error;
      _setState(AuthState.error);
      return false;
    }
  }

  Future<void> logout() async {
    await _api.post('/auth/logout');
    await _api.clearTokens();
    _user = null;
    _setState(AuthState.unauthenticated);
  }

  Future<void> fetchCurrentUser() async {
    final response = await _api.get('/auth/me');
    
    if (response.success) {
      _user = User.fromJson(response.data);
      _setState(AuthState.authenticated);
    } else {
      await _api.clearTokens();
      _setState(AuthState.unauthenticated);
    }
  }

  void _setState(AuthState newState) {
    _state = newState;
    notifyListeners();
  }
}

class User {
  final int id;
  final String phone;
  final String? email;
  final String? whatsapp;
  final bool isActive;
  final bool isVerified;
  final bool adminApproved;
  final String role;
  final bool mfaEnabled;
  final DateTime createdAt;
  final DateTime? lastLogin;

  User({
    required this.id,
    required this.phone,
    this.email,
    this.whatsapp,
    required this.isActive,
    required this.isVerified,
    required this.adminApproved,
    required this.role,
    required this.mfaEnabled,
    required this.createdAt,
    this.lastLogin,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      phone: json['phone'],
      email: json['email'],
      whatsapp: json['whatsapp'],
      isActive: json['is_active'] ?? true,
      isVerified: json['is_verified'] ?? false,
      adminApproved: json['admin_approved'] ?? false,
      role: json['role'] ?? 'user',
      mfaEnabled: json['mfa_enabled'] ?? false,
      createdAt: DateTime.parse(json['created_at']),
      lastLogin: json['last_login'] != null ? DateTime.parse(json['last_login']) : null,
    );
  }
}