import 'package:flutter/foundation.dart';
import '../core/secure_api_client.dart';
import '../core/token_store.dart';

/*
FastAPI Backend Endpoints:

POST /auth/register
- Body: {phone, password, full_name, email}
- Returns: {user_id, message}

POST /auth/login
- Body: {phone, password}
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
  final SecureApiClient _api = SecureApiClient();

  AuthState _state = AuthState.initial;
  Map<String, dynamic>? _user;
  String? _errorMessage;

  AuthState get state => _state;
  Map<String, dynamic>? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _state == AuthState.authenticated;

  // Initialize - check if user is already logged in
  Future<void> initialize() async {
    print('[AuthController] initialize: starting auth state check');

    // Register session error callback (for 401/403 handling)
    TokenStore.instance.onSessionError = _handleSessionError;

    // TokenStore.initialize() and validateAndCleanup() are run in main.dart
    // Here we only inspect TokenStore to decide UI state.
    if (TokenStore.instance.isAuthenticated) {
      print('[AuthController] initialize: detected valid tokens, fetching user');
      await fetchCurrentUser();
    } else {
      print('[AuthController] initialize: no valid tokens found');
      _setState(AuthState.unauthenticated);
    }
  }

  /// Handle session error event (called by TokenStore when 401/403 occurs)
  void _handleSessionError(String reason) {
    print('[AuthController] _handleSessionError callback: $reason');
    _user = null;
    _errorMessage = reason;
    _setState(AuthState.unauthenticated);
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
    }, includeAuth: false);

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
  // Note: backend uses `phone` as the primary identifier (not email)
  Future<bool> login({required String phone, required String password}) async {
    _setState(AuthState.loading);

    // Prevent attaching any stale access token to the login request.
    // Keep refresh token if present, but clear in-memory access token so Authorization header is empty.
    TokenStore.instance.accessToken = null;

    // Normalize the identifier the user provided. The UI field is called `phone`
    // but users may enter an email address or a local 10-digit phone number.
    // - If the value looks like an email (contains '@') send it as `email`.
    // - Otherwise sanitize digits and, for 10-digit numbers, prepend `+91`.
    // This avoids sending raw local numbers (e.g. "8893816455") as the
    // `phone` field which the backend expects in international format.
    final idRaw = phone.trim();
    String? emailField;
    String? phoneField;

    if (idRaw.contains('@')) {
      emailField = idRaw.toLowerCase();
    } else {
      // Remove all non-digit characters
      final digits = idRaw.replaceAll(RegExp(r'\D'), '');
      if (idRaw.startsWith('+')) {
        phoneField = idRaw;
      } else if (digits.length == 10) {
        // Common case: local 10-digit number -> assume +91 country code
        phoneField = '+91' + digits;
      } else if (digits.isNotEmpty) {
        // Fallback: prefix with + if it's a mostly-numeric value
        phoneField = '+' + digits;
      } else {
        // If nothing sensible, keep raw value (will likely fail server-side)
        phoneField = idRaw;
      }
    }

    final body = <String, dynamic>{'password': password};
    if (emailField != null) {
      body['email'] = emailField;
    } else {
      body['phone'] = phoneField;
    }

    final response = await _api.post('/auth/login', body: body, includeAuth: false);

    if (!response.success) {
      print('[AuthController] login failed: ${response.error}');
      await TokenStore.instance.clearTokens();
      _errorMessage = response.error;
      _setState(AuthState.error);
      return false;
    }

    final accessToken = response.data['access_token'];
    final refreshToken = response.data['refresh_token'];
    final expiresIn = response.data['expires_in'] ?? 900; // default 15 min
    final userData = response.data['user'];

    print('[AuthController] login successful, saving tokens');

    // Use SecureApiClient helper to persist tokens (it delegates to TokenStore)
    await _api.saveTokens(accessToken, refreshToken, expiresIn);

    _user = userData;
    _errorMessage = null;
    _setState(AuthState.authenticated);
    return true;
  }

  // Logout
  Future<void> logout() async {
    _setState(AuthState.loading);
    try {
      // Attempt to notify backend of logout
      await _api.post('/auth/logout');
    } catch (e) {
      // If logout endpoint fails, still clear local state
      print('[AuthController] logout endpoint error: $e, clearing tokens anyway');
    }
    
    // Always clear tokens on logout
    // Use TokenStore.forceLogout for explicit user logout semantics
    await TokenStore.instance.forceLogout(reason: 'User logout');
    _user = null;
    _setState(AuthState.unauthenticated);
  }

  // Fetch current user (with session error handling)
  Future<void> fetchCurrentUser() async {
    final response = await _api.get('/auth/me');
    
    if (response.success) {
      _user = response.data;
      _setState(AuthState.authenticated);
    } else if (response.isAuthError) {
      // Auth error: session expired or unauthorized
      print('[AuthController] fetchCurrentUser: session error detected (${response.code})');
      await _handleSessionExpired(reason: response.error ?? 'Session expired');
      _setState(AuthState.unauthenticated);
    } else {
      // Other error: try to keep user logged in (server might be down)
      print('[AuthController] fetchCurrentUser: non-auth error: ${response.error}');
      _setState(AuthState.error);
    }
  }

  /// Handle session expiration event.
  /// Called when backend returns 401/403 or explicit "session expired" response.
  Future<void> _handleSessionExpired({String reason = 'Session expired'}) async {
    print('[AuthController] _handleSessionExpired: $reason');
    
    // Clear tokens from storage
    await TokenStore.instance.handleSessionError(
      reason: reason,
      shouldClearAll: true,
    );
    
    // Clear user data
    _user = null;
    _errorMessage = reason;
    
    // Notify UI to redirect to login (will be picked up by listeners)
    _setState(AuthState.unauthenticated);
  }

  // Forgot password
  Future<bool> forgotPassword(String email) async {
    final response = await _api.post('/auth/forgot-password', body: {'email': email}, includeAuth: false);
    return response.success;
  }

  // Reset password
  Future<bool> resetPassword(String token, String newPassword) async {
    final response = await _api.post('/auth/reset-password', body: {
      'token': token,
      'new_password': newPassword,
    }, includeAuth: false);
    return response.success;
  }

  // Verify email
  Future<bool> verifyEmail(String token) async {
    final response = await _api.post('/auth/verify-email', body: {'token': token}, includeAuth: false);
    return response.success;
  }

  void _setState(AuthState newState) {
    _state = newState;
    notifyListeners();
  }
}
