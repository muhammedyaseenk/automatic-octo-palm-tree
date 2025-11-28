import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:connectivity_plus/connectivity_plus.dart';
import '../config/app_config.dart';
import 'token_store.dart';

/// Production-grade API client with bank-level security.
/// Delegates token management to AuthController (single source of truth).
class SecureApiClient {
  static final SecureApiClient _instance = SecureApiClient._internal();
  factory SecureApiClient() => _instance;
  SecureApiClient._internal();

  bool _isRefreshing = false;

  String _mask(String? t) {
    if (t == null) return '<null>';
    if (t.length <= 12) return t;
    return '${t.substring(0, 8)}...${t.substring(t.length - 4)}';
  }

  Future<void> init() async {
    // Don't duplicate initialization; TokenStore already loaded tokens.
    print('[SecureApiClient] init — tokens managed by TokenStore');
    print('[SecureApiClient] access=${_mask(TokenStore.instance.accessToken)} refresh=${_mask(TokenStore.instance.refreshToken)}');
  }

  // Backwards-compatible alias
  Future<void> loadTokens() async => init();

  // Expose access token for websocket builders
  String? get accessToken => TokenStore.instance.accessToken;

  // Save tokens to TokenStore
  Future<void> saveTokens(String accessToken, String refreshToken, [int? expiresIn]) async {
    await TokenStore.instance.saveTokens(
      access: accessToken,
      refresh: refreshToken,
      expiresIn: expiresIn,
    );
  }

  Future<void> clearTokens() async {
    await TokenStore.instance.clearTokens();
  }

  bool get isAuthenticated => TokenStore.instance.isAuthenticated;

  Future<bool> _checkConnectivity() async {
    final result = await Connectivity().checkConnectivity();
    return result != ConnectivityResult.none;
  }

  Map<String, String> _buildHeaders({bool includeAuth = true}) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'X-Request-ID': DateTime.now().millisecondsSinceEpoch.toString(),
    };

    if (includeAuth) {
      final auth = TokenStore.instance.accessToken;
      if (auth != null) {
        headers['Authorization'] = 'Bearer $auth';
      }
    }

    print('[SecureApiClient] _buildHeaders auth=${_mask(TokenStore.instance.accessToken)}');
    return headers;
  }

  Future<ApiResponse> get(String endpoint, {Map<String, String>? params, bool includeAuth = true}) async {
    return _request('GET', endpoint, queryParams: params, includeAuth: includeAuth);
  }

  Future<ApiResponse> post(String endpoint, {Map<String, dynamic>? body, bool includeAuth = true}) async {
    return _request('POST', endpoint, body: body, includeAuth: includeAuth);
  }

  Future<ApiResponse> put(String endpoint, {Map<String, dynamic>? body, bool includeAuth = true}) async {
    return _request('PUT', endpoint, body: body, includeAuth: includeAuth);
  }

  Future<ApiResponse> delete(String endpoint, {bool includeAuth = true}) async {
    return _request('DELETE', endpoint, includeAuth: includeAuth);
  }

  Future<ApiResponse> _request(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParams,
    bool includeAuth = true,
    int retryCount = 0,
  }) async {
    if (!await _checkConnectivity()) {
      return ApiResponse.error('No internet connection', code: 'NETWORK_ERROR');
    }

    // Skip refresh check for auth endpoints (login, register, forgot-password, etc)
    // These endpoints don't need a valid access token
    final isAuthEndpoint = endpoint.startsWith('/auth/');

    // If token expired and we have refresh token, attempt refresh
    // But skip this for auth endpoints or when caller explicitly disables auth
    if (!isAuthEndpoint && includeAuth &&
        TokenStore.instance.isAccessTokenExpired() && 
        TokenStore.instance.refreshToken != null && 
        !_isRefreshing) {
      await _refreshAccessToken();
    }

    try {
      var uri = Uri.parse('${AppConfig.baseUrl}$endpoint');
      if (queryParams != null) {
        uri = uri.replace(queryParameters: queryParams);
      }

      final headers = _buildHeaders(includeAuth: includeAuth && !isAuthEndpoint);
      // For auth endpoints, log the request body with sensitive fields masked
      if (isAuthEndpoint && body != null) {
        try {
          final Map<String, dynamic> b = Map<String, dynamic>.from(body);
          if (b.containsKey('password')) {
            final p = b['password'] as String;
            if (p.length > 2) {
              b['password'] = '${p[0]}***${p.substring(p.length - 1)}';
            } else {
              b['password'] = '***';
            }
          }
          print('[SecureApiClient] auth request body (masked) => ${json.encode(b)}');
        } catch (e) {
          // ignore
        }
      }
      http.Response response;

      switch (method) {
        case 'GET':
          response = await http.get(uri, headers: headers).timeout(AppConfig.requestTimeout);
          break;
        case 'POST':
          response = await http.post(
            uri,
            headers: headers,
            body: body != null ? json.encode(body) : null,
          ).timeout(AppConfig.requestTimeout);
          break;
        case 'PUT':
          response = await http.put(
            uri,
            headers: headers,
            body: body != null ? json.encode(body) : null,
          ).timeout(AppConfig.requestTimeout);
          break;
        case 'DELETE':
          response = await http.delete(uri, headers: headers).timeout(AppConfig.requestTimeout);
          break;
        default:
          return ApiResponse.error('Invalid method', code: 'INVALID_METHOD');
      }

      if (response.statusCode == 401 && retryCount == 0) {
        print('[SecureApiClient] 401 from $endpoint — response body: ${response.body}');

        // If this is an auth endpoint (login/register/etc), do not treat 401
        // as a session-expired event. Return the backend error directly so
        // callers (login) can show accurate messages like "Invalid phone or password".
        if (isAuthEndpoint) {
          final error = response.body.isNotEmpty ? json.decode(response.body) : {'detail': 'Unauthorized'};
          return ApiResponse.error(
            error['detail'] ?? 'Unauthorized',
            code: 'API_ERROR',
            statusCode: 401,
          );
        }

        final refreshed = await _refreshAccessToken();
        if (refreshed) {
          print('[SecureApiClient] refresh succeeded after 401 for $endpoint — retrying');
          return _request(method, endpoint, body: body, queryParams: queryParams, retryCount: 1);
        } else {
          print('[SecureApiClient] refresh failed after 401 for $endpoint — clearing tokens');
          await clearTokens();
          return ApiResponse.error('Session expired', code: 'SESSION_EXPIRED', statusCode: 401);
        }
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = response.body.isNotEmpty ? json.decode(response.body) : null;
        return ApiResponse.success(data);
      } else {
        final error = response.body.isNotEmpty ? json.decode(response.body) : {'detail': 'Unknown error'};
        return ApiResponse.error(
          error['detail'] ?? 'Request failed',
          code: 'API_ERROR',
          statusCode: response.statusCode,
        );
      }
    } on SocketException {
      return ApiResponse.error('Network error', code: 'NETWORK_ERROR');
    } on TimeoutException {
      return ApiResponse.error('Request timeout', code: 'TIMEOUT');
    } catch (e) {
      return ApiResponse.error('Unexpected error: $e', code: 'UNKNOWN_ERROR');
    }
  }

  Future<bool> _refreshAccessToken() async {
    if (_isRefreshing || TokenStore.instance.refreshToken == null) return false;

    _isRefreshing = true;
    try {
      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/auth/refresh'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'refresh_token': TokenStore.instance.refreshToken}),
      ).timeout(AppConfig.requestTimeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        await saveTokens(
          data['access_token'],
          data['refresh_token'],
          data['expires_in'],
        );
        print('[SecureApiClient] _refreshAccessToken succeeded');
        return true;
      }
    } catch (e) {
      return false;
    } finally {
      _isRefreshing = false;
    }
    return false;
  }

  Future<ApiResponse> uploadFile(String endpoint, String filePath, {Map<String, String>? fields}) async {
    if (!await _checkConnectivity()) {
      return ApiResponse.error('No internet connection', code: 'NETWORK_ERROR');
    }

    try {
      final uri = Uri.parse('${AppConfig.baseUrl}$endpoint');
      final request = http.MultipartRequest('POST', uri);
      
      request.headers.addAll(_buildHeaders());
      request.files.add(await http.MultipartFile.fromPath('file', filePath));

      if (fields != null) request.fields.addAll(fields);

      final streamedResponse = await request.send().timeout(AppConfig.requestTimeout);
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        return ApiResponse.success(data);
      } else {
        return ApiResponse.error('Upload failed', code: 'UPLOAD_ERROR', statusCode: response.statusCode);
      }
    } catch (e) {
      return ApiResponse.error('Upload error: $e', code: 'UPLOAD_ERROR');
    }
  }
}

class ApiResponse {
  final bool success;
  final dynamic data;
  final String? error;
  final String? code;
  final int? statusCode;
  final DateTime timestamp;

  ApiResponse._({
    required this.success,
    this.data,
    this.error,
    this.code,
    this.statusCode,
  }) : timestamp = DateTime.now();

  factory ApiResponse.success(dynamic data) => ApiResponse._(success: true, data: data);
  
  factory ApiResponse.error(String error, {String? code, int? statusCode}) =>
    ApiResponse._(success: false, error: error, code: code, statusCode: statusCode);

  bool get isNetworkError => code == 'NETWORK_ERROR';
  bool get isAuthError => code == 'SESSION_EXPIRED' || statusCode == 401;
}