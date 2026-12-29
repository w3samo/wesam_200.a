class AppConstants {
  // API - تم التحديث إلى السيرفر الحي
  /// API origin, injected at build/run time:
  /// `--dart-define=API_BASE_URL=https://bridgehub2026.com`
  /// Defaults to the production domain; use http://localhost:8000 only
  /// for local development via the same flag.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://bridgehub2026.com',
  );
  static const String apiVersion = '/api';

  // 🔥 الرابط الكامل للـ API
  static String get fullApiUrl => '$baseUrl$apiVersion';

  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String userTypeKey = 'user_type';
  static const String userIdKey = 'user_id';
  static const String userDataKey = 'user_data';

  // Pagination
  static const int itemsPerPage = 10;

  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 60); // كانت 30
  static const Duration receiveTimeout = Duration(seconds: 60); // كانت 30
  static const Duration sendTimeout = Duration(seconds: 60); // أضف هذا

  // Date Formats
  static const String dateFormat = 'yyyy-MM-dd';
  static const String dateTimeFormat = 'yyyy-MM-dd HH:mm:ss';
  static const String displayDateFormat = 'dd/MM/yyyy';

  // User Types
  static const String userTypeCompany = 'company';
  static const String userTypeProvider = 'provider';
  static const String userTypeAdmin = 'admin';

  // 🔥 إعدادات الملفات
  static const int maxFileSize = 10 * 1024 * 1024; // 10MB
  static const List<String> allowedFileTypes = [
    'pdf',
    'doc',
    'docx',
    'jpg',
    'jpeg',
    'png',
    'xls',
    'xlsx',
    'zip',
    'rar'
  ];

  // 🔥 معلومات التطبيق
  static const String appName = 'BridgeHub';
  static const String appVersion = '1.0.0';

  // 🔥 دالة مساعدة للحصول على URL كامل
  static String getApiUrl(String endpoint) {
    final cleanEndpoint = endpoint.startsWith('/') ? endpoint : '/$endpoint';
    return '$baseUrl$apiVersion$cleanEndpoint';
  }

  // 🔥 Headers افتراضية لـ API
  static Map<String, String> get defaultApiHeaders {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Accept-Language': 'ar',
      'User-Agent': '$appName/$appVersion',
    };
  }
}
