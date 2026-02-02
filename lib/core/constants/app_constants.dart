class AppConstants {
  // API
  static const String baseUrl = 'http://localhost:8000';
  static const String apiVersion = '/api';

  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String userTypeKey = 'user_type';
  static const String userIdKey = 'user_id';
  static const String userDataKey = 'user_data';

  // Pagination
  static const int itemsPerPage = 10;

  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Date Formats
  static const String dateFormat = 'yyyy-MM-dd';
  static const String dateTimeFormat = 'yyyy-MM-dd HH:mm:ss';
  static const String displayDateFormat = 'dd/MM/yyyy';

  // User Types
  static const String userTypeCompany = 'company';
  static const String userTypeProvider = 'provider';
  static const String userTypeAdmin = 'admin';
}