import 'package:flutter/foundation.dart';
import '../core/secure_api_client.dart';

/// Auth Controller - Matches EXACT backend at app/domains/identity/api.py
enum AuthState { initial, loading, authenticated, unauthenticated, error }

class BackendAuthController extends ChangeNotifier {
  final SecureApiClient _api = SecureApiClient();
  
  AuthState _state = AuthState.initial;
  BackendUser? _user;
  String? _errorMessage;

  AuthState get state => _state;
  BackendUser? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _state == AuthState.authenticated;

  Future<void> initialize() async {
    await _api.loadTokens();
    if (_api.isAuthenticated) {
      await fetchCurrentUser();
    } else {
      _setState(AuthState.unauthenticated);
    }
  }

  /// POST /auth/register - Backend expects: phone, password, (optional: email, full_name)
  Future<bool> register({
    required String phone,
    required String password,
    String? email,
    String? fullName,
  }) async {
    _setState(AuthState.loading);

    final response = await _api.post('/auth/register', body: {
      'phone': phone,
      'password': password,
      if (email != null) 'email': email,
      if (fullName != null) 'full_name': fullName,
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

  /// POST /auth/login - Backend expects: phone, password
  /// Returns: {access_token, refresh_token, token_type, user}
  Future<bool> login({required String phone, required String password}) async {
    _setState(AuthState.loading);

    final response = await _api.post('/auth/login', body: {
      'phone': phone,
      'password': password,
    });

    if (response.success) {
      await _api.saveTokens(
        response.data['access_token'],
        response.data['refresh_token'],
      );
      _user = BackendUser.fromJson(response.data['user']);
      _errorMessage = null;
      _setState(AuthState.authenticated);
      return true;
    } else {
      _errorMessage = response.error;
      _setState(AuthState.error);
      return false;
    }
  }

  /// POST /auth/logout
  Future<void> logout() async {
    await _api.post('/auth/logout');
    await _api.clearTokens();
    _user = null;
    _setState(AuthState.unauthenticated);
  }

  /// GET /auth/me
  Future<void> fetchCurrentUser() async {
    final response = await _api.get('/auth/me');
    
    if (response.success) {
      _user = BackendUser.fromJson(response.data);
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

/// User model matching backend identity/models.py
class BackendUser {
  final int id;
  final String phone;
  final String? email;
  final String? fullName;
  final bool isActive;
  final bool adminApproved;
  final bool mfaEnabled;
  final DateTime createdAt;

  BackendUser({
    required this.id,
    required this.phone,
    this.email,
    this.fullName,
    required this.isActive,
    required this.adminApproved,
    required this.mfaEnabled,
    required this.createdAt,
  });

  factory BackendUser.fromJson(Map<String, dynamic> json) {
    return BackendUser(
      id: json['id'],
      phone: json['phone'],
      email: json['email'],
      fullName: json['full_name'],
      isActive: json['is_active'] ?? true,
      adminApproved: json['admin_approved'] ?? false,
      mfaEnabled: json['mfa_enabled'] ?? false,
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}