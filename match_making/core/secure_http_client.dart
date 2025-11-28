import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import 'token_store.dart';

/// Centralized HTTP client that:
/// 1. Reads tokens from AuthController (single source of truth).
/// 2. Attaches Authorization header to all requests.
/// 3. On 401: queues requests, attempts one refresh, retries queued requests.
/// 4. Implements single-refresh lock to prevent concurrent refresh calls.
class SecureHttpClient {
  SecureHttpClient._internal();
  static final SecureHttpClient instance = SecureHttpClient._internal();

  // Refresh lock: only one refresh in flight at a time
  bool _isRefreshing = false;
  final List<Completer<bool>> _refreshWaiters = [];

  // Request queue for 401 retries
  final List<_PendingRequest> _queue = [];

  Future<void> initialize() async {
    // SecureHttpClient doesn't duplicate storage reads.
    // Tokens are already in TokenStore; we just reference them.
    print('[SecureHttpClient] initialize reading from TokenStore');
    print('[SecureHttpClient] access=${_mask(TokenStore.instance.accessToken)} refresh=${_mask(TokenStore.instance.refreshToken)}');
  }

  String _mask(String? t) {
    if (t == null) return '<null>';
    if (t.length <= 12) return t;
    return '${t.substring(0, 8)}...${t.substring(t.length - 4)}';
  }

  /// Make HTTP request with automatic token attachment and 401 refresh.
  Future<http.Response> request(
    String path, {
    String method = 'GET',
    Map<String, String>? headers,
    dynamic body,
  }) async {
    final uri = Uri.parse('${AppConfig.baseUrl}$path');
    final finalHeaders = {'Content-Type': 'application/json', ...?headers};

    // Attach current access token
    final accessToken = TokenStore.instance.accessToken;
    if (accessToken != null) {
      finalHeaders['Authorization'] = 'Bearer $accessToken';
    }
    print('[SecureHttpClient] Request $method $path auth=${_mask(accessToken)}');

    http.Response resp = await _doRequest(uri, method, finalHeaders, body);

    // On 401, attempt refresh once, then retry queued requests
    if (resp.statusCode == 401) {
      print('[SecureHttpClient] 401 received, queueing retry');
      final completer = Completer<http.Response>();
      _queue.add(_PendingRequest(uri, method, finalHeaders, body, completer));

      // Single-refresh lock: only one refresh in flight
      final refreshOk = await _refreshAccessTokenOnce();
      if (refreshOk) {
        print('[SecureHttpClient] Refresh succeeded, retrying queued requests');
        // Retry all queued requests with new token
        while (_queue.isNotEmpty) {
          final req = _queue.removeAt(0);
          // Refresh auth header with new token
          final newAccessToken = TokenStore.instance.accessToken;
          if (newAccessToken != null) {
            req.headers['Authorization'] = 'Bearer $newAccessToken';
          }
          try {
            final r = await _doRequest(req.uri, req.method, req.headers, req.body);
            req.completer.complete(r);
          } catch (e) {
            req.completer.completeError(e);
          }
        }
      } else {
        print('[SecureHttpClient] Refresh failed, clearing tokens and notifying app');
        // Refresh failed; complete all pending requests with error
        while (_queue.isNotEmpty) {
          final req = _queue.removeAt(0);
          req.completer.completeError(Exception('Refresh failed; unauthorized'));
        }
        
        // Handle session error (notify app to redirect to login)
        await TokenStore.instance.handleSessionError(reason: 'Session refresh failed');
        TokenStore.instance.onSessionError?.call('Session expired - please login again');
      }

      return completer.future;
    }

    return resp;
  }

  /// Perform actual HTTP request (delegates to http package).
  Future<http.Response> _doRequest(
    Uri uri,
    String method,
    Map<String, String> headers,
    dynamic body,
  ) async {
    switch (method.toUpperCase()) {
      case 'POST':
        return await http.post(uri, headers: headers, body: body == null ? null : jsonEncode(body));
      case 'PUT':
        return await http.put(uri, headers: headers, body: body == null ? null : jsonEncode(body));
      case 'DELETE':
        return await http.delete(uri, headers: headers, body: body == null ? null : jsonEncode(body));
      default:
        return await http.get(uri, headers: headers);
    }
  }

  /// Single-refresh lock: ensure only one refresh in flight.
  /// Other concurrent requests wait for the result.
  Future<bool> _refreshAccessTokenOnce() async {
    if (_isRefreshing) {
      // Already refreshing; wait for result
      print('[SecureHttpClient] Refresh already in flight, waiting...');
      final c = Completer<bool>();
      _refreshWaiters.add(c);
      return c.future;
    }

    _isRefreshing = true;
    try {
      final ok = await _doRefresh();
      // Notify all waiters
      for (final waiter in _refreshWaiters) {
        waiter.complete(ok);
      }
      _refreshWaiters.clear();
      return ok;
    } finally {
      _isRefreshing = false;
    }
  }

  /// Attempt to refresh access token using refresh token.
  Future<bool> _doRefresh() async {
    print('[SecureHttpClient] Attempting refresh with refresh=${_mask(TokenStore.instance.refreshToken)}');
    final refreshToken = TokenStore.instance.refreshToken;
    if (refreshToken == null) {
      print('[SecureHttpClient] No refresh token available');
      return false;
    }

    final uri = Uri.parse('${AppConfig.baseUrl}/auth/refresh');
    try {
      final r = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refresh_token': refreshToken}),
      );
      print('[SecureHttpClient] refresh response status=${r.statusCode}');
      if (r.statusCode == 200) {
        final data = jsonDecode(r.body);
        final newAccess = data['access_token'];
        final newRefresh = data['refresh_token'] ?? refreshToken;

        // Save to TokenStore (which saves to storage)
        await TokenStore.instance.saveTokens(
          access: newAccess,
          refresh: newRefresh,
          expiresIn: data['expires_in'] ?? 900, // default 15 min
        );
        print('[SecureHttpClient] refresh succeeded access=${_mask(newAccess)} refresh=${_mask(newRefresh)}');
        return true;
      } else {
        print('[SecureHttpClient] refresh failed status=${r.statusCode} body=${r.body}');
        return false;
      }
    } catch (e) {
      print('[SecureHttpClient] refresh exception $e');
      return false;
    }
  }
}

/// Pending request awaiting retry after refresh.
class _PendingRequest {
  final Uri uri;
  final String method;
  final Map<String, String> headers;
  final dynamic body;
  final Completer<http.Response> completer;

  _PendingRequest(this.uri, this.method, this.headers, this.body, this.completer);
}
