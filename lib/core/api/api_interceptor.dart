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
      print('🔧 Interceptor: ${options.method} ${options.path}');

      // Add token to headers
      final token = await storage.getToken();
      if (token != null) {
        // 🔴 تأكد أن التوكن ليس Future
        String tokenString;
        if (token is Future) {
          tokenString = await token;
        } else {
          tokenString = token;
        }

        options.headers['Authorization'] = 'Bearer $tokenString';
        print('🔑 تم إضافة التوكن: ${tokenString.substring(0, 10)}...');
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
        print('🔍 Interceptor تحقق من نوع البيانات: ${options.data.runtimeType}');

        if (options.data is Map<String, dynamic>) {
          final data = options.data as Map<String, dynamic>;
          print('📊 تحقق من محتوى البيانات (${data.length} حقل):');
          data.forEach((key, value) {
            print('   $key: ${value.runtimeType}');
            // 🔴 إذا وجدت Future، حوّله الآن
            if (value is Future) {
              print('   ⚠️ ⚠️ ⚠️ $key هو Future! هذا خطأ!');
            }
          });
        }
      }

      handler.next(options);
    } catch (e) {
      print('❌ خطأ في Interceptor: $e');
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
    print('❌ خطأ في الـ API: ${err.response?.statusCode}');

    if (err.response?.statusCode == 403) {
      // إذا كان خطأ صلاحيات
      final responseData = err.response?.data;
      final message = responseData?['message'] ?? 'غير مصرح';

      print('🔒 خطأ صلاحيات: $message');

      // إذا كان الخطأ بسبب نوع المستخدم
      if (message.contains('مزود') || message.contains('شركة')) {
        // لا نحذف التوكن، فقط نوجه للداشبورد الصحيح
        final userType = await storage.getUserType();

        if (userType == 'company') {
          // نوجه للداشبورد الخاص بالشركة
          // سنتعامل مع هذا في الواجهة
        }
      }
    }

    handler.next(err);
  }
}

PrettyDioLogger get prettyLogger => PrettyDioLogger(
  requestHeader: true,
  requestBody: true,
  responseBody: true,
  responseHeader: false,
  error: true,
  compact: true,
  maxWidth: 90,
);