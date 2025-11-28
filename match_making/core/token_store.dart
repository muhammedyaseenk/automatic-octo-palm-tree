import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Callback for session errors (401/403)
typedef OnSessionError = void Function(String reason);

/// Unified singleton token store — single source of truth for all HTTP clients.
/// Prevents token sync issues between SecureApiClient, SecureHttpClient, and other services.
/// Named TokenStore to avoid conflict with ChangeNotifierProvider-based AuthController.
class TokenStore {
  static final TokenStore instance = TokenStore._();
  TokenStore._();

  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  String? accessToken;
  String? refreshToken;
  DateTime? accessExpiry;
  
  /// Debounce / diagnostics fields
  DateTime? _lastClearAt;
  final Duration _clearDebounce = Duration(seconds: 5);

  /// Callback for session error handling (401/403)
  /// Set by AuthController to notify app of session expiration
  OnSessionError? _onSessionError;

  OnSessionError? get onSessionError => _onSessionError;
  set onSessionError(OnSessionError? cb) {
    _onSessionError = cb;
    // Instrument assignment so we can detect multiple registrations
    final id = identityHashCode(this);
    print('[TokenStore#$id] onSessionError assigned — printing caller stack:');
    try {
      throw Exception('onSessionError assign stack');
    } catch (e, st) {
      final lines = st.toString().split('\n');
      for (var i = 0; i < (lines.length < 6 ? lines.length : 6); i++) {
        print('[TokenStore#$id] ${lines[i]}');
      }
    }
  }

  /// Initialize — load tokens from secure storage into memory.
  /// Call this once in main() before any network requests.
  Future<void> initialize() async {
    accessToken = await _storage.read(key: 'access_token');
    refreshToken = await _storage.read(key: 'refresh_token');
    final expiryStr = await _storage.read(key: 'access_token_expiry');
    if (expiryStr != null) {
      try {
        accessExpiry = DateTime.parse(expiryStr).toUtc();
      } catch (e) {
        print('[TokenStore] Failed to parse expiry: $expiryStr, error: $e');
        accessExpiry = null;
      }
    }
    print('[TokenStore] initialize access=${_mask(accessToken)} refresh=${_mask(refreshToken)} expiry=$accessExpiry');
  }

  /// Save tokens to memory and secure storage.
  /// Called after successful login or token refresh.
  /// If expiresIn provided (seconds), compute expiry as now + duration.
  Future<void> saveTokens({
    required String access,
    required String refresh,
    int? expiresIn,
  }) async {
    accessToken = access;
    refreshToken = refresh;
    if (expiresIn != null) {
      accessExpiry = DateTime.now().toUtc().add(Duration(seconds: expiresIn));
    } else {
      // Default to 15 minutes
      accessExpiry = DateTime.now().toUtc().add(Duration(minutes: 15));
    }

    await _storage.write(key: 'access_token', value: access);
    await _storage.write(key: 'refresh_token', value: refresh);
    await _storage.write(key: 'access_token_expiry', value: accessExpiry!.toIso8601String());
    print('[TokenStore] saveTokens access=${_mask(access)} refresh=${_mask(refresh)} expiry=$accessExpiry');
  }

  /// Clear all tokens from memory and storage.
  /// Called on logout or when refresh fails.
  Future<void> clearTokens() async {
    final id = identityHashCode(this);
    // Debounce repeated clears to avoid noisy loops during startup
    final now = DateTime.now().toUtc();
    if (_lastClearAt != null && now.difference(_lastClearAt!) < _clearDebounce) {
      print('[TokenStore#$id] clearTokens() suppressed (debounce) — lastClearAt=$_lastClearAt');
      return;
    }
    _lastClearAt = now;

    print('[TokenStore#$id] clearTokens() called — printing caller stack trace:');
    try {
      throw Exception('TokenStore.clearTokens stacktrace');
    } catch (e, st) {
      final lines = st.toString().split('\n');
      for (var i = 0; i < (lines.length < 10 ? lines.length : 10); i++) {
        print('[TokenStore#$id] ${lines[i]}');
      }
    }

    // Existing behavior: still clear. Comment out destructive storage deletes if debugging.
    accessToken = null;
    refreshToken = null;
    accessExpiry = null;
    try {
      await _storage.delete(key: 'access_token');
      await _storage.delete(key: 'refresh_token');
      await _storage.delete(key: 'access_token_expiry');
    } catch (e) {
      print('[TokenStore#$id] clearTokens: storage delete error: $e');
    }
    print('[TokenStore#$id] clearTokens completed');
  }

  /// Check if access token is expired or near expiry (60s buffer).
  bool isAccessTokenExpired() {
    if (accessExpiry == null) return true;
    final now = DateTime.now().toUtc();
    final threshold = now.add(Duration(seconds: 60));
    return accessExpiry!.isBefore(threshold);
  }

  /// Check if user is authenticated (has valid, non-expired access token).
  bool get isAuthenticated => accessToken != null && !isAccessTokenExpired();

  /// Validate and cleanup tokens on app startup.
  /// Removes expired or invalid tokens to prevent "session expired" on first request.
  /// This is called during initialization to ensure clean state.
  Future<void> validateAndCleanup() async {
    print('[TokenStore] validateAndCleanup: checking token validity...');
    
    // If no tokens, nothing to validate
    if (accessToken == null && refreshToken == null) {
      print('[TokenStore] No tokens found, skipping cleanup');
      return;
    }

    // Check if access token is expired
    if (isAccessTokenExpired()) {
      print('[TokenStore] Access token is expired or near expiry (expiry=$accessExpiry)');
      
      // If we have a refresh token, keep it for automatic refresh on first request
      // If not, clear everything
      if (refreshToken == null) {
        print('[TokenStore] No refresh token available, clearing all tokens');
        await clearTokens();
      } else {
        print('[TokenStore] Keeping refresh token for automatic refresh, clearing expired access token');
        accessToken = null;
        accessExpiry = null;
        await _storage.delete(key: 'access_token');
        await _storage.delete(key: 'access_token_expiry');
      }
    } else {
      print('[TokenStore] Access token is valid (expiry=$accessExpiry)');
    }
  }

  /// Handle session error (401/403 or explicit "session expired").
  /// This is called when backend explicitly says session has ended.
  /// Clears all auth state and notifies app to redirect to login.
  Future<void> handleSessionError({
    String reason = 'Session expired',
    bool shouldClearAll = true,
  }) async {
    print('[TokenStore] handleSessionError: $reason, shouldClearAll=$shouldClearAll');
    
    if (shouldClearAll) {
      await clearTokens();
    } else {
      // Partial clear: keep refresh token for potential recovery
      accessToken = null;
      accessExpiry = null;
      await _storage.delete(key: 'access_token');
      await _storage.delete(key: 'access_token_expiry');
    }
  }

  /// Force logout: clear all tokens and end session immediately.
  /// Called explicitly by user logout action or when session becomes invalid.
  Future<void> forceLogout({String reason = 'User logout'}) async {
    print('[TokenStore] forceLogout: $reason');
    await clearTokens();
  }

  /// Mask token for safe logging.
  String _mask(String? t) {
    if (t == null) return '<null>';
    if (t.length <= 12) return t;
    return '${t.substring(0, 8)}...${t.substring(t.length - 4)}';
  }
}
