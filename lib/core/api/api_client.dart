import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:tenders_platform/core/constants/app_constants.dart';
import 'api_interceptor.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  late Dio _dio;

  Dio get dio => _dio;

  void init() {
    final options = BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: AppConstants.connectTimeout,
      receiveTimeout: AppConstants.receiveTimeout,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Accept-Language': 'ar',
      },
      validateStatus: (status) {
        return true; // ✅ هذا سيمنع Dio من رمي استثناء عند 500
      },
    );

    _dio = Dio(options);

    // Add interceptors
    _dio.interceptors.add(ApiInterceptor());

    // Add logger always for debugging
    _dio.interceptors.add(prettyLogger);
  }

  Future<Response> get(
      String path, {
        Map<String, dynamic>? queryParameters,
        Options? options,
      }) async {
    return await _dio.get(
      path,
      queryParameters: queryParameters,
      options: options,
    );
  }

  Future<Response> post(
      String path, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Options? options,
      }) async {
    return await _dio.post(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  Future<Response> put(
      String path, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Options? options,
      }) async {
    return await _dio.put(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  Future<Response> delete(
      String path, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Options? options,
      }) async {
    return await _dio.delete(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  Future<Response> patch(
      String path, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Options? options,
      }) async {
    return await _dio.patch(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  Future<Response> uploadFile(
      String path,
      FormData formData, {
        Map<String, dynamic>? queryParameters,
        Options? options,
        void Function(int, int)? onSendProgress,
      }) async {
    return await _dio.post(
      path,
      data: formData,
      queryParameters: queryParameters,
      options: options ?? Options(contentType: 'multipart/form-data'),
      onSendProgress: onSendProgress,
    );
  }

  // إضافة دالة downloadFile (نسخة مبسطة)
  Future<Uint8List> downloadFile(String endpoint) async {
    try {
      final response = await _dio.get(
        endpoint,
        options: Options(
          responseType: ResponseType.bytes,
        ),
      );

      if (response.data is Uint8List) {
        return response.data as Uint8List;
      } else if (response.data is List<int>) {
        return Uint8List.fromList(response.data as List<int>);
      } else {
        throw Exception('نوع البيانات غير متوقع');
      }
    } on DioException catch (e) {
      throw Exception('خطأ في تحميل الملف: ${e.message}');
    } catch (e) {
      throw Exception('فشل في تحميل الملف: $e');
    }
  }

  // دالة download مبسطة
  Future<String> download(String endpoint) async {
    try {
      final bytes = await downloadFile(endpoint);
      return 'تم تحميل ${bytes.length} بايت';
    } catch (e) {
      rethrow;
    }
  }

  // دالة مساعدة لمعالجة أخطاء Dio
  Exception _handleDioError(DioException e) {
    if (e.response != null) {
      final statusCode = e.response!.statusCode;
      final data = e.response!.data;

      String message = 'حدث خطأ في الاتصال';

      if (data is Map<String, dynamic>) {
        message = data['message'] ?? message;
      } else if (data is String) {
        message = data;
      }

      return Exception('$message (رمز الخطأ: $statusCode)');
    } else {
      return Exception('خطأ في الاتصال: ${e.message}');
    }
  }
}