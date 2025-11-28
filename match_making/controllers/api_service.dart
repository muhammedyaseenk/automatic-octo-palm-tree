import 'dart:convert';

// DUMMY: HTTP - install package: http: ^1.1.0
class http {
  static Future<Response> get(Uri uri, {Map<String, String>? headers}) async {
    return Response('{}', 200);
  }
  static Future<Response> post(Uri uri, {Map<String, String>? headers, String? body}) async {
    return Response('{}', 200);
  }
  static Future<Response> put(Uri uri, {Map<String, String>? headers, String? body}) async {
    return Response('{}', 200);
  }
  static Future<Response> delete(Uri uri, {Map<String, String>? headers}) async {
    return Response('{}', 200);
  }

  // static MultipartRequest MultipartRequest(String method, Uri uri) => _DummyMultipart();
  static _DummyMultipart MultipartRequest(String method, Uri uri) => _DummyMultipart();

  static Future<Response> fromStream(dynamic stream) async => Response('{}', 200);
}
class Response {
  final String body;
  final int statusCode;
  Response(this.body, this.statusCode);
}
class MultipartFile {
  static Future<MultipartFile> fromPath(String field, String path) async => MultipartFile();
}
class _DummyMultipart {
  Map<String, String> headers = {};
  Map<String, String> fields = {};
  List files = [];
  Future send() async => _DummyStreamedResponse();
}
class _DummyStreamedResponse {}

// DUMMY: Secure storage - install: flutter_secure_storage: ^9.0.0
class FlutterSecureStorage {
  const FlutterSecureStorage({AndroidOptions? aOptions, IOSOptions? iOptions});
  Future<void> write({required String key, required String value}) async {}
  Future<String?> read({required String key}) async => null;
  Future<void> delete({required String key}) async {}
}
class AndroidOptions {
  final bool encryptedSharedPreferences;
  const AndroidOptions({required this.encryptedSharedPreferences});
}
class IOSOptions {
  final KeychainAccessibility accessibility;
  const IOSOptions({required this.accessibility});
}
enum KeychainAccessibility { first_unlock }

// DUMMY: Connectivity - install: connectivity_plus: ^5.0.0
class Connectivity {
  Future<ConnectivityResult> checkConnectivity() async => ConnectivityResult.wifi;
}
enum ConnectivityResult { none, wifi, mobile }

/*
PRODUCTION BACKEND: FastAPI (Python)
Base URL: https://api.aurum.com (replace with your domain)

Required Python packages:
- fastapi
- uvicorn[standard]
- python-jose[cryptography] (JWT)
- passlib[bcrypt] (password hashing)
- python-multipart (file uploads)
- redis (caching)
- sqlalchemy (database ORM)
- alembic (migrations)
- pydantic (validation)
- python-dotenv (environment variables)

Security Features:
- JWT authentication with refresh tokens
- Rate limiting (slowapi)
- CORS configuration
- Input validation
- SQL injection prevention
- XSS protection
- HTTPS only
- Request signing
*/

class ApiService {
  // Development base URL (includes `/api/v1` prefix expected by backend)
  // Change this to your production API domain when deploying
  static const String baseUrl = 'http://localhost:8000/api/v1';
  static const Duration timeout = Duration(seconds: 30);
  
  final _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  // Singleton pattern
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  String? _accessToken;
  String? _refreshToken;

  // Add this ↓
  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;

  // Security: Token management
  Future<void> saveTokens(String accessToken, String refreshToken) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    await _storage.write(key: 'access_token', value: accessToken);
    await _storage.write(key: 'refresh_token', value: refreshToken);
  }

  Future<void> loadTokens() async {
    _accessToken = await _storage.read(key: 'access_token');
    _refreshToken = await _storage.read(key: 'refresh_token');
  }

  Future<void> clearTokens() async {
    _accessToken = null;
    _refreshToken = null;
    await _storage.delete(key: 'access_token');
    await _storage.delete(key: 'refresh_token');
  }

  // Security: Check network connectivity
  Future<bool> _hasConnection() async {
    final result = await Connectivity().checkConnectivity();
    return result != ConnectivityResult.none;
  }

  // Security: Build headers with authentication
  Map<String, String> _buildHeaders({bool includeAuth = true}) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'X-Client-Version': '1.0.0',
      'X-Platform': 'flutter',
    };
    
    if (includeAuth && _accessToken != null) {
      headers['Authorization'] = 'Bearer $_accessToken';
    }
    
    return headers;
  }

  // Security: Refresh access token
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

  // Core HTTP methods with retry logic
  Future<ApiResponse> get(String endpoint, {Map<String, String>? params}) async {
    return _makeRequest('GET', endpoint, queryParams: params);
  }

  Future<ApiResponse> post(String endpoint, {Map<String, dynamic>? body}) async {
    return _makeRequest('POST', endpoint, body: body);
  }

  Future<ApiResponse> put(String endpoint, {Map<String, dynamic>? body}) async {
    return _makeRequest('PUT', endpoint, body: body);
  }

  Future<ApiResponse> delete(String endpoint) async {
    return _makeRequest('DELETE', endpoint);
  }

  // Security: Main request handler with retry and error handling
  Future<ApiResponse> _makeRequest(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParams,
    int retryCount = 0,
  }) async {
    // Check connectivity
    if (!await _hasConnection()) {
      return ApiResponse.error('No internet connection');
    }

    try {
      // Build URI
      var uri = Uri.parse('$baseUrl$endpoint');
      if (queryParams != null) {
        uri = uri.replace(queryParameters: queryParams);
      }

      // Make request
      // http.Response response;
      Response response;

      final headers = _buildHeaders();

      switch (method) {
        case 'GET':
          response = await http.get(uri, headers: headers).timeout(timeout);
          break;
        case 'POST':
          response = await http.post(
            uri,
            headers: headers,
            body: body != null ? json.encode(body) : null,
          ).timeout(timeout);
          break;
        case 'PUT':
          response = await http.put(
            uri,
            headers: headers,
            body: body != null ? json.encode(body) : null,
          ).timeout(timeout);
          break;
        case 'DELETE':
          response = await http.delete(uri, headers: headers).timeout(timeout);
          break;
        default:
          return ApiResponse.error('Invalid HTTP method');
      }

      // Handle 401 - Token expired, retry with refresh
      if (response.statusCode == 401 && retryCount == 0) {
        final refreshed = await _refreshAccessToken();
        if (refreshed) {
          return _makeRequest(method, endpoint, body: body, queryParams: queryParams, retryCount: 1);
        } else {
          await clearTokens();
          return ApiResponse.error('Session expired. Please login again.', statusCode: 401);
        }
      }

      // Parse response
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = response.body.isNotEmpty ? json.decode(response.body) : null;
        return ApiResponse.success(data);
      } else {
        final error = response.body.isNotEmpty ? json.decode(response.body) : {'message': 'Unknown error'};
        return ApiResponse.error(error['message'] ?? 'Request failed', statusCode: response.statusCode);
      }
    } catch (e) {
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // File upload with multipart
  Future<ApiResponse> uploadFile(String endpoint, String filePath, {Map<String, String>? fields}) async {
    if (!await _hasConnection()) {
      return ApiResponse.error('No internet connection');
    }

    try {
      final uri = Uri.parse('$baseUrl$endpoint');
      // final request = http.MultipartRequest('POST', uri);
      final request = http.MultipartRequest('POST', uri) as _DummyMultipart;

      
      request.headers.addAll(_buildHeaders());
      // request.files.add(await http.MultipartFile.fromPath('file', filePath));

  request.files.add(await MultipartFile.fromPath('file', filePath));

      if (fields != null) {
        request.fields.addAll(fields);
      }

      final streamedResponse = await request.send().timeout(timeout);
      // final response = await http.Response.fromStream(streamedResponse);
      final response = await http.fromStream(streamedResponse);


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

// Response wrapper
class ApiResponse {
  final bool success;
  final dynamic data;
  final String? error;
  final int? statusCode;

  ApiResponse._({
    required this.success,
    this.data,
    this.error,
    this.statusCode,
  });

  factory ApiResponse.success(dynamic data) {
    return ApiResponse._(success: true, data: data);
  }

  factory ApiResponse.error(String error, {int? statusCode}) {
    return ApiResponse._(success: false, error: error, statusCode: statusCode);
  }
}
