import 'package:flutter/foundation.dart';
import 'api_service.dart';

/*
FastAPI Backend Endpoints:

POST /auth/register
- Body: {email, password, full_name, phone}
- Returns: {user_id, message}

POST /auth/login
- Body: {email, password}
- Returns: {access_token, refresh_token, user}

POST /auth/refresh
- Body: {refresh_token}
- Returns: {access_token, refresh_token}

POST /auth/logout
- Headers: Authorization Bearer token
- Returns: {message}

POST /auth/forgot-password
- Body: {email}
- Returns: {message}

POST /auth/reset-password
- Body: {token, new_password}
- Returns: {message}

POST /auth/verify-email
- Body: {token}
- Returns: {message}

Security Implementation (Python):
- bcrypt password hashing
- JWT with 15min access, 7day refresh
- Rate limiting: 5 attempts per 15min
- Email verification required
- 2FA optional (TOTP)
*/

enum AuthState { initial, loading, authenticated, unauthenticated, error }

class AuthController extends ChangeNotifier {
  final ApiService _api = ApiService();
  
  AuthState _state = AuthState.initial;
  Map<String, dynamic>? _user;
  String? _errorMessage;

  AuthState get state => _state;
  Map<String, dynamic>? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _state == AuthState.authenticated;

  // Initialize - check if user is already logged in
  Future<void> initialize() async {
    await _api.loadTokens();
    // if (_api._accessToken != null) {
    if (_api.accessToken != null) {

      await fetchCurrentUser();
    } else {
      _setState(AuthState.unauthenticated);
    }
  }

  // Register new user
  Future<bool> register({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  }) async {
    _setState(AuthState.loading);

    final response = await _api.post('/auth/register', body: {
      'email': email,
      'password': password,
      'full_name': fullName,
      'phone': phone,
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

  // Login
  Future<bool> login({required String email, required String password}) async {
    _setState(AuthState.loading);

    final response = await _api.post('/auth/login', body: {
      'email': email,
      'password': password,
    });

    if (response.success) {
      await _api.saveTokens(
        response.data['access_token'],
        response.data['refresh_token'],
      );
      _user = response.data['user'];
      _errorMessage = null;
      _setState(AuthState.authenticated);
      return true;
    } else {
      _errorMessage = response.error;
      _setState(AuthState.error);
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    await _api.post('/auth/logout');
    await _api.clearTokens();
    _user = null;
    _setState(AuthState.unauthenticated);
  }

  // Fetch current user
  Future<void> fetchCurrentUser() async {
    final response = await _api.get('/auth/me');
    
    if (response.success) {
      _user = response.data;
      _setState(AuthState.authenticated);
    } else {
      await _api.clearTokens();
      _setState(AuthState.unauthenticated);
    }
  }

  // Forgot password
  Future<bool> forgotPassword(String email) async {
    final response = await _api.post('/auth/forgot-password', body: {'email': email});
    return response.success;
  }

  // Reset password
  Future<bool> resetPassword(String token, String newPassword) async {
    final response = await _api.post('/auth/reset-password', body: {
      'token': token,
      'new_password': newPassword,
    });
    return response.success;
  }

  // Verify email
  Future<bool> verifyEmail(String token) async {
    final response = await _api.post('/auth/verify-email', body: {'token': token});
    return response.success;
  }

  void _setState(AuthState newState) {
    _state = newState;
    notifyListeners();
  }
}
