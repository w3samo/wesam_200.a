import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../utils/storage.dart';

class ApiInterceptor extends Interceptor {
  final Storage storage = Storage();

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      // Add token to headers
      final token = await storage.getToken();
      if (token != null) {
        // 🔴 تأكد أن التوكن ليس Future
        String tokenString;
        if (token is Future) {
          tokenString = token;
        } else {
          tokenString = token;
        }

        options.headers['Authorization'] = 'Bearer $tokenString';
      }

      // 🔴 🔴 🔴 التعديل المهم: لا تضيف Content-Type هنا!
      // لأن Dio سيتعامل معها تلقائياً
      // فقط أضف headers التحقق إذا لم تكن موجودة
      if (!options.headers.containsKey('Accept')) {
        options.headers['Accept'] = 'application/json';
      }

      if (!options.headers.containsKey('Accept-Language')) {
        options.headers['Accept-Language'] = 'ar';
      }

      // 🔴 تحقق من البيانات إذا كانت Map
      if (options.data != null) {
        if (options.data is Map<String, dynamic>) {
          final data = options.data as Map<String, dynamic>;
          data.forEach((key, value) {
            // 🔴 إذا وجدت Future، حوّله الآن
            if (value is Future) {}
          });
        }
      }

      handler.next(options);
    } catch (e) {
      handler.reject(
        DioException(
          requestOptions: options,
          error: 'فشل في إعداد الطلب: $e',
        ),
      );
    }
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 403) {
      // إذا كان خطأ صلاحيات
      final responseData = err.response?.data;
      final message = responseData?['message'] ?? 'غير مصرح';

      // إذا كان الخطأ بسبب نوع المستخدم
      if (message.contains('مزود') || message.contains('طالب خدمة')) {
        // لا نحذف التوكن، فقط نوجه للداشبورد الصحيح
        final userType = await storage.getUserType();

        if (userType == 'company') {
          // نوجه للداشبورد الخاص بطالب الخدمة
          // سنتعامل مع هذا في الواجهة
        }
      }
    }

    handler.next(err);
  }
}

/// Debug-only network logger. Headers and bodies are never logged,
/// so auth tokens and credentials cannot leak into logs.
PrettyDioLogger get prettyLogger => PrettyDioLogger(
      request: kDebugMode,
      requestHeader: false,
      requestBody: false,
      responseBody: false,
      responseHeader: false,
      error: kDebugMode,
      compact: true,
      maxWidth: 90,
    );
