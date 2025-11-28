class AppConfig {
  // Backend Configuration
  static const String baseUrl = 'http://localhost:8000/api/v1';
  static const String apiSecret = 'your-api-secret-key';
  
  // App Settings
  static const Duration requestTimeout = Duration(seconds: 30);
  static const int defaultPageSize = 20;
  
  // Cache Settings
  static const Duration cacheExpiry = Duration(minutes: 10);
  static const int maxCacheSize = 100;
  
  // Security
  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(seconds: 2);
  
  // Environment
  static bool get isProduction => baseUrl.contains('https://');
  static bool get isDevelopment => !isProduction;
}