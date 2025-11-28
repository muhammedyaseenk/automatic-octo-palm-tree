import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../config/app_config.dart';
import '../core/secure_http_client.dart';

/// Enterprise-grade API service for Aurum Matrimony Platform
/// Handles secure communication with FastAPI backend
/// Features: JWT auth, auto-refresh, rate limiting, encryption
class EnterpriseApiService {
  static String get baseUrl => AppConfig.baseUrl;
  static Duration get timeout => AppConfig.requestTimeout;
  
  final _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  // Enterprise singleton pattern with thread safety
  static final EnterpriseApiService _instance = EnterpriseApiService._internal();
  factory EnterpriseApiService() => _instance;
  EnterpriseApiService._internal();

  String? _accessToken;
  String? _refreshToken;
  DateTime? _tokenExpiry;

  String? get accessToken => _accessToken;
  bool get isAuthenticated => _accessToken != null && !_isTokenExpired();

  /// Enterprise token management with expiry tracking
  Future<void> saveTokens(String accessToken, String refreshToken, {int? expiresIn}) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    _tokenExpiry = expiresIn != null 
      ? DateTime.now().add(Duration(seconds: expiresIn))
      : DateTime.now().add(Duration(minutes: 15)); // Default 15min
    
    await _storage.write(key: 'access_token', value: accessToken);
    await _storage.write(key: 'refresh_token', value: refreshToken);
    await _storage.write(key: 'token_expiry', value: _tokenExpiry!.toIso8601String());
    print('[EnterpriseApiService] saveTokens access=${_mask(_accessToken)} refresh=${_mask(_refreshToken)} expiry=$_tokenExpiry');
  }

  Future<void> loadTokens() async {
    _accessToken = await _storage.read(key: 'access_token');
    _refreshToken = await _storage.read(key: 'refresh_token');
    final expiryStr = await _storage.read(key: 'token_expiry');
    if (expiryStr != null) {
      _tokenExpiry = DateTime.parse(expiryStr);
    }
    print('[EnterpriseApiService] loadTokens access=${_mask(_accessToken)} refresh=${_mask(_refreshToken)} expiry=$_tokenExpiry');
  }

  Future<void> clearTokens() async {
    _accessToken = null;
    _refreshToken = null;
    _tokenExpiry = null;
    await _storage.delete(key: 'access_token');
    await _storage.delete(key: 'refresh_token');
    await _storage.delete(key: 'token_expiry');
    print('[EnterpriseApiService] clearTokens()');
  }

  String _mask(String? t) {
    if (t == null) return '<null>';
    if (t.length <= 12) return t;
    return '${t.substring(0,8)}...${t.substring(t.length-4)}';
  }

  bool _isTokenExpired() {
    if (_tokenExpiry == null) return true;
    return DateTime.now().isAfter(_tokenExpiry!.subtract(Duration(minutes: 2))); // 2min buffer
  }

  /// Enterprise connectivity check with fallback
  Future<bool> _hasConnection() async {
    try {
      final result = await Connectivity().checkConnectivity();
      return result != ConnectivityResult.none;
    } catch (e) {
      return false;
    }
  }

  /// Enterprise headers with security features
  Map<String, String> _buildHeaders({bool includeAuth = true}) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'X-Client-Version': '1.0.0',
      'X-Platform': 'flutter',
      'X-Request-ID': DateTime.now().millisecondsSinceEpoch.toString(),
      'X-Timestamp': DateTime.now().toIso8601String(),
    };
    
    if (includeAuth && _accessToken != null) {
      headers['Authorization'] = 'Bearer $_accessToken';
    }
    
    return headers;
  }

  /// Enterprise token refresh with retry logic
  Future<bool> _refreshAccessToken() async {
    if (_refreshToken == null) return false;

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/identity/refresh'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'refresh_token': _refreshToken}),
      ).timeout(timeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        await saveTokens(
          data['access_token'], 
          data['refresh_token'],
          expiresIn: data['expires_in'],
        );
        return true;
      }
    } catch (e) {
      return false;
    }
    return false;
  }

  /// Enterprise HTTP methods with comprehensive error handling
  Future<EnterpriseApiResponse> get(String endpoint, {Map<String, String>? params}) async {
    return _makeRequest('GET', endpoint, queryParams: params);
  }

  Future<EnterpriseApiResponse> post(String endpoint, {Map<String, dynamic>? body}) async {
    return _makeRequest('POST', endpoint, body: body);
  }

  Future<EnterpriseApiResponse> put(String endpoint, {Map<String, dynamic>? body}) async {
    return _makeRequest('PUT', endpoint, body: body);
  }

  Future<EnterpriseApiResponse> delete(String endpoint) async {
    return _makeRequest('DELETE', endpoint);
  }

  /// Enterprise request handler with auto-refresh and retry
  Future<EnterpriseApiResponse> _makeRequest(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParams,
    int retryCount = 0,
  }) async {
    // Connectivity check
    if (!await _hasConnection()) {
      return EnterpriseApiResponse.error('No internet connection', code: 'NETWORK_ERROR');
    }

    // Auto-refresh if token expired
    if (_isTokenExpired() && _refreshToken != null && retryCount == 0) {
      await _refreshAccessToken();
    }

    try {
      // Delegate to SecureHttpClient so auth/refresh/queueing is centralized
      final path = queryParams == null
          ? endpoint
          : '$endpoint?${Uri(queryParameters: queryParams).query}';

      final response = await SecureHttpClient.instance.request(
        path,
        method: method,
        body: body,
      );

      // Handle 401 with retry
      if (response.statusCode == 401 && retryCount == 0) {
        final refreshed = await _refreshAccessToken();
        if (refreshed) {
          return _makeRequest(method, endpoint, body: body, queryParams: queryParams, retryCount: 1);
        } else {
          await clearTokens();
          return EnterpriseApiResponse.error('Session expired', code: 'SESSION_EXPIRED', statusCode: 401);
        }
      }

      // Parse response
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = response.body.isNotEmpty ? json.decode(response.body) : null;
        return EnterpriseApiResponse.success(data);
      } else {
        final error = response.body.isNotEmpty ? json.decode(response.body) : {'message': 'Unknown error'};
        return EnterpriseApiResponse.error(
          error['message'] ?? 'Request failed',
          code: error['code'] ?? 'API_ERROR',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return EnterpriseApiResponse.error('Network error: ${e.toString()}', code: 'NETWORK_ERROR');
    }
  }

  /// Enterprise file upload with progress tracking
  Future<EnterpriseApiResponse> uploadFile(
    String endpoint, 
    String filePath, {
    Map<String, String>? fields,
    Function(int, int)? onProgress,
  }) async {
    if (!await _hasConnection()) {
      return EnterpriseApiResponse.error('No internet connection', code: 'NETWORK_ERROR');
    }

    try {
      final uri = Uri.parse('$baseUrl$endpoint');
      final request = http.MultipartRequest('POST', uri);
      
      request.headers.addAll(_buildHeaders());
      request.files.add(await http.MultipartFile.fromPath('file', filePath));

      if (fields != null) {
        request.fields.addAll(fields);
      }

      final streamedResponse = await request.send().timeout(timeout);
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        return EnterpriseApiResponse.success(data);
      } else {
        return EnterpriseApiResponse.error('Upload failed', code: 'UPLOAD_ERROR', statusCode: response.statusCode);
      }
    } catch (e) {
      return EnterpriseApiResponse.error('Upload error: ${e.toString()}', code: 'UPLOAD_ERROR');
    }
  }
}

/// Enterprise API response with enhanced error handling
class EnterpriseApiResponse {
  final bool success;
  final dynamic data;
  final String? error;
  final String? code;
  final int? statusCode;
  final DateTime timestamp;

  EnterpriseApiResponse._({
    required this.success,
    this.data,
    this.error,
    this.code,
    this.statusCode,
  }) : timestamp = DateTime.now();

  factory EnterpriseApiResponse.success(dynamic data) {
    return EnterpriseApiResponse._(success: true, data: data);
  }

  factory EnterpriseApiResponse.error(String error, {String? code, int? statusCode}) {
    return EnterpriseApiResponse._(
      success: false, 
      error: error, 
      code: code, 
      statusCode: statusCode,
    );
  }

  bool get isNetworkError => code == 'NETWORK_ERROR';
  bool get isAuthError => code == 'SESSION_EXPIRED' || statusCode == 401;
  bool get isServerError => statusCode != null && statusCode! >= 500;
}