import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:tenders_platform/core/constants/app_constants.dart';
import 'package:tenders_platform/core/utils/js_object_normalizer.dart'
    if (dart.library.js_interop) 'package:tenders_platform/core/utils/js_object_normalizer_web.dart';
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
        // ✅ تم إزالة جميع رؤوس Access-Control
        // هذه الرؤوس مسؤولية الخادم (Laravel) وليس التطبيق
      },
      validateStatus: (status) {
        // ✅ نقبل كل الحالات حتى 500 (للاستثناءات من الخادم)
        return status! < 500;
      },
      // 🔥 إعدادات إضافية للتوافق
      followRedirects: false,
      maxRedirects: 0,
    );

    _dio = Dio(options);

    // Avoid setting User-Agent on web (browser blocks/ignores it).
    if (!kIsWeb) {
      _dio.options.headers['User-Agent'] =
          'TendersPlatform/${AppConstants.appVersion} (Flutter)';
    }

    // Add interceptors
    try {
      _dio.interceptors.add(ApiInterceptor());
    } catch (e) {
      // Best-effort: failure is intentionally ignored here.
    }

    // Add logger for debugging
    try {
      _dio.interceptors.add(prettyLogger);
    } catch (e) {
      // Best-effort: failure is intentionally ignored here.
    }

    // 🔥 إضافة interceptor خاص لمعالجة الأخطاء
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
        // إضافة timestamp للطلب
        options.extra['request_time'] = DateTime.now();
        handler.next(options);
      },
      onResponse: (Response response, ResponseInterceptorHandler handler) {
        final requestTime =
            response.requestOptions.extra['request_time'] as DateTime?;
        requestTime != null
            ? DateTime.now().difference(requestTime)
            : Duration.zero;
        handler.next(response);
      },
      onError: (DioException error, ErrorInterceptorHandler handler) {
        _handleErrorDetails(error);
        handler.next(error);
      },
    ));
  }

  Future<Uint8List> downloadFileFromUrl(String url) async {
    try {
      final response = await _dio.get<List<int>>(
        url,
        options: Options(responseType: ResponseType.bytes),
      );
      return Uint8List.fromList(response.data!);
    } catch (e) {
      rethrow;
    }
  }

  void _handleErrorDetails(DioException error) {
    if (error.response != null) {
      error.response!.headers.forEach((key, values) {});
    }

    if (error.type == DioExceptionType.connectionError) {}
  }

  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final mergedOptions = _mergeOptions(options);
      final response = await _dio.get(
        path,
        queryParameters: queryParameters,
        options: mergedOptions,
      );
      return _normalizeResponse(response);
    } on DioException catch (e) {
      _logError('GET', path, e);
      rethrow;
    }
  }

  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final processedData = await _processData(data);
      final mergedOptions = _mergeOptions(options);

      final response = await _dio.post(
        path,
        data: processedData,
        queryParameters: queryParameters,
        options: mergedOptions,
      );
      return _normalizeResponse(response);
    } on DioException catch (e) {
      _logError('POST', path, e);
      rethrow;
    }
  }

  Future<Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final processedData = await _processData(data);
      final mergedOptions = _mergeOptions(options);

      final response = await _dio.put(
        path,
        data: processedData,
        queryParameters: queryParameters,
        options: mergedOptions,
      );
      return _normalizeResponse(response);
    } on DioException catch (e) {
      _logError('PUT', path, e);
      rethrow;
    }
  }

  Future<Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final processedData = await _processData(data);
      final mergedOptions = _mergeOptions(options);

      final response = await _dio.delete(
        path,
        data: processedData,
        queryParameters: queryParameters,
        options: mergedOptions,
      );
      return _normalizeResponse(response);
    } on DioException catch (e) {
      _logError('DELETE', path, e);
      rethrow;
    }
  }

  Future<Response> patch(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final processedData = await _processData(data);
      final mergedOptions = _mergeOptions(options);

      final response = await _dio.patch(
        path,
        data: processedData,
        queryParameters: queryParameters,
        options: mergedOptions,
      );
      return _normalizeResponse(response);
    } on DioException catch (e) {
      _logError('PATCH', path, e);
      rethrow;
    }
  }

  Future<Response> uploadFile(
    String path,
    FormData formData, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    void Function(int, int)? onSendProgress,
  }) async {
    try {
      final mergedOptions = _mergeOptions(
        options ?? Options(contentType: 'multipart/form-data'),
      );

      final response = await _dio.post(
        path,
        data: formData,
        queryParameters: queryParameters,
        options: mergedOptions,
        onSendProgress: onSendProgress,
      );
      return _normalizeResponse(response);
    } on DioException catch (e) {
      _logError('UPLOAD', path, e);
      rethrow;
    }
  }

  Future<Uint8List> downloadFile(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final mergedOptions = _mergeOptions(
        options ?? Options(responseType: ResponseType.bytes),
      );

      final response = await _dio.get(
        endpoint,
        queryParameters: queryParameters,
        options: mergedOptions,
      );

      if (response.data is Uint8List) {
        return response.data as Uint8List;
      } else if (response.data is List<int>) {
        return Uint8List.fromList(response.data as List<int>);
      } else {
        throw Exception('نوع البيانات غير متوقع: ${response.data.runtimeType}');
      }
    } on DioException catch (e) {
      _logError('DOWNLOAD', endpoint, e);
      throw Exception('خطأ في تحميل الملف: ${e.message}');
    } catch (e) {
      rethrow;
    }
  }

  Future<String> download(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final bytes = await downloadFile(
        endpoint,
        queryParameters: queryParameters,
        options: options,
      );
      return 'تم تحميل ${bytes.length} بايت';
    } catch (e) {
      rethrow;
    }
  }

  // 🔥 دالة مساعدة لمعالجة البيانات (تأكد من عدم وجود Future)
  Future<dynamic> _processData(dynamic data) async {
    if (data == null) return null;

    // إذا كانت البيانات Map
    if (data is Map<String, dynamic>) {
      final Map<String, dynamic> result = {};

      for (var entry in data.entries) {
        final key = entry.key;
        dynamic value = entry.value;

        // تحويل Future إلى قيمة فعلية
        if (value is Future) {
          try {
            value = await value;
          } catch (e) {
            value = null;
          }
        }

        // معالجة الأنواع المختلفة
        if (value is DateTime) {
          result[key] = value.toIso8601String();
        } else {
          result[key] = value;
        }
      }

      return result;
    }

    return data;
  }

  Response _normalizeResponse(Response response) {
    response.data = _normalizeResponseData(
      response.data,
      response.requestOptions.responseType,
    );
    return response;
  }

  dynamic _normalizeResponseData(dynamic data, ResponseType responseType) {
    if (data == null) return null;

    if (responseType == ResponseType.bytes ||
        data is Uint8List ||
        data is List<int>) {
      return data;
    }

    final normalized = normalizeJsObject(data);
    return _toDartCollection(normalized);
  }

  dynamic _toDartCollection(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value.map((key, innerValue) {
        return MapEntry(key, _toDartCollection(innerValue));
      });
    }

    if (value is Map) {
      return value.map((key, innerValue) {
        return MapEntry(key.toString(), _toDartCollection(innerValue));
      });
    }

    if (value is List) {
      return value.map(_toDartCollection).toList();
    }

    return value;
  }

  Options _mergeOptions(Options? options) {
    final defaultHeaders = Map<String, dynamic>.from(_dio.options.headers);

    // 🔥 دمج Headers مع الأولوية للـ options المخصصة
    final mergedHeaders = {
      ...defaultHeaders,
      ...?options?.headers,
    };

    return Options(
      headers: mergedHeaders,
      contentType: options?.contentType ?? Headers.jsonContentType,
      responseType: options?.responseType ?? ResponseType.json,
      sendTimeout: options?.sendTimeout,
      receiveTimeout: options?.receiveTimeout,
      extra: options?.extra,
      followRedirects: options?.followRedirects,
      maxRedirects: options?.maxRedirects,
      persistentConnection: options?.persistentConnection,
      receiveDataWhenStatusError: options?.receiveDataWhenStatusError,
      validateStatus: options?.validateStatus,
    );
  }

  void _logError(String method, String path, DioException e) {
    if (e.response != null) {}
  }

  // 🔥 دالة مساعدة لاختبار الاتصال
  Future<bool> testConnection() async {
    try {
      final response = await _dio.get(
        '/',
        options: Options(
          validateStatus: (status) => true, // نقبل جميع الحالات
        ),
      );

      return response.statusCode != null;
    } on DioException {
      return false;
    }
  }
}
