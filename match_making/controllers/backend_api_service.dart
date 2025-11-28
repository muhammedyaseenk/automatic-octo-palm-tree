import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../config/app_config.dart';
import '../core/secure_http_client.dart';

/// Production API Service - Matches EXACT backend implementation
/// Backend: FastAPI at D:\Dart\backend\app\domains\
class BackendApiService {
  static String get baseUrl => AppConfig.baseUrl;
  static Duration get timeout => AppConfig.requestTimeout;
  
  final _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  static final BackendApiService _instance = BackendApiService._internal();
  factory BackendApiService() => _instance;
  BackendApiService._internal();

  String? _accessToken;
  String? _refreshToken;

  String _mask(String? t) {
    if (t == null) return '<null>';
    if (t.length <= 12) return t;
    return '${t.substring(0,8)}...${t.substring(t.length-4)}';
  }

  String? get accessToken => _accessToken;
  bool get isAuthenticated => _accessToken != null;

  Future<void> saveTokens(String accessToken, String refreshToken) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    await _storage.write(key: 'access_token', value: accessToken);
    await _storage.write(key: 'refresh_token', value: refreshToken);
    print('[BackendApiService] saveTokens access=${_mask(_accessToken)} refresh=${_mask(_refreshToken)}');
  }

  Future<void> loadTokens() async {
    _accessToken = await _storage.read(key: 'access_token');
    _refreshToken = await _storage.read(key: 'refresh_token');
    print('[BackendApiService] loadTokens access=${_mask(_accessToken)} refresh=${_mask(_refreshToken)}');
  }

  Future<void> clearTokens() async {
    _accessToken = null;
    _refreshToken = null;
    await _storage.delete(key: 'access_token');
    await _storage.delete(key: 'refresh_token');
    print('[BackendApiService] clearTokens()');
  }

  Future<bool> _hasConnection() async {
    try {
      final result = await Connectivity().checkConnectivity();
      return result != ConnectivityResult.none;
    } catch (e) {
      return false;
    }
  }

  Map<String, String> _buildHeaders({bool includeAuth = true}) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    
    if (includeAuth && _accessToken != null) {
      headers['Authorization'] = 'Bearer $_accessToken';
    }
    
    return headers;
  }

  Future<bool> _refreshAccessToken() async {
    if (_refreshToken == null) return false;

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/refresh'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'refresh_token': _refreshToken}),
      ).timeout(timeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        await saveTokens(data['access_token'], data['refresh_token']);
        return true;
      }
    } catch (e) {
      return false;
    }
    return false;
  }

  Future<ApiResponse> get(String endpoint, {Map<String, String>? params}) async {
    return _makeRequest('GET', endpoint, queryParams: params);
  }

  Future<ApiResponse> post(String endpoint, {Map<String, dynamic>? body}) async {
    return _makeRequest('POST', endpoint, body: body);
  }

  Future<ApiResponse> delete(String endpoint) async {
    return _makeRequest('DELETE', endpoint);
  }

  Future<ApiResponse> _makeRequest(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParams,
    int retryCount = 0,
  }) async {
    if (!await _hasConnection()) {
      return ApiResponse.error('No internet connection');
    }

    try {
      // Delegate request handling to SecureHttpClient which handles auth and refresh queueing
      final path = queryParams == null
          ? endpoint
          : '$endpoint?${Uri(queryParameters: queryParams).query}';

      final response = await SecureHttpClient.instance.request(
        path,
        method: method,
        body: body,
      );

      if (response.statusCode == 401 && retryCount == 0) {
        final refreshed = await _refreshAccessToken();
        if (refreshed) {
          return _makeRequest(method, endpoint, body: body, queryParams: queryParams, retryCount: 1);
        } else {
          await clearTokens();
          return ApiResponse.error('Session expired', statusCode: 401);
        }
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = response.body.isNotEmpty ? json.decode(response.body) : null;
        return ApiResponse.success(data);
      } else {
        final error = response.body.isNotEmpty ? json.decode(response.body) : {'detail': 'Unknown error'};
        return ApiResponse.error(error['detail'] ?? 'Request failed', statusCode: response.statusCode);
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  Future<ApiResponse> uploadFile(String endpoint, String filePath, {Map<String, String>? fields}) async {
    if (!await _hasConnection()) {
      return ApiResponse.error('No internet connection');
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
        return ApiResponse.success(data);
      } else {
        return ApiResponse.error('Upload failed', statusCode: response.statusCode);
      }
    } catch (e) {
      return ApiResponse.error('Upload error: ${e.toString()}');
    }
  }
}

class ApiResponse {
  final bool success;
  final dynamic data;
  final String? error;
  final int? statusCode;

  ApiResponse._({required this.success, this.data, this.error, this.statusCode});

  factory ApiResponse.success(dynamic data) => ApiResponse._(success: true, data: data);
  factory ApiResponse.error(String error, {int? statusCode}) => 
    ApiResponse._(success: false, error: error, statusCode: statusCode);
}