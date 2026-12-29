import 'dart:io';
import 'package:tenders_platform/core/constants/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:dio/dio.dart';
import 'package:tenders_platform/core/services/auth_service.dart';

class DownloadHelper {
  static Future<void> downloadFile({
    required String url,
    required String fileName,
    required BuildContext context,
    String? token,
  }) async {
    try {
      // عرض مؤشر التحميل
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('جاري تحميل الملف...'),
            ],
          ),
        ),
      );

      // إعداد headers مع التوكن
      Map<String, String> headers = {
        'Accept': 'application/octet-stream',
        'Content-Type': 'application/json',
      };

      final authService = AuthService();
      final userToken = token ?? await authService.getToken();

      if (userToken != null && userToken.isNotEmpty) {
        headers['Authorization'] = 'Bearer $userToken';
      }

      // تحميل الملف
      final dio = Dio();
      final response = await dio.get(
        url,
        options: Options(
          responseType: ResponseType.bytes,
          headers: headers,
          validateStatus: (status) {
            return status! < 500;
          },
        ),
      );

      // إغلاق مؤشر التحميل
      if (context.mounted) {
        Navigator.of(context).pop();
      }

      if (response.statusCode != 200) {
        throw Exception('خطأ في استلام الملف: ${response.statusCode}');
      }

      // الحصول على مسار التخزين
      final dir = await getApplicationDocumentsDirectory();
      final filePath = '${dir.path}/$fileName';
      final file = File(filePath);

      // حفظ الملف
      await file.writeAsBytes(response.data as List<int>);

      // إرسال إشعار نجاح
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ تم تحميل الملف: $fileName'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      }

      // محاولة فتح الملف
      try {
        await OpenFilex.open(filePath);
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('تم تحميل الملف بنجاح في: $filePath'),
              backgroundColor: const Color(0xFF0F5392),
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.of(context).pop();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ خطأ في تحميل الملف: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  // ✅ دالة خاصة لتحميل إيصال
  static Future<void> downloadReceipt({
    required int transactionId,
    required String fileName,
    required BuildContext context,
    String? token,
  }) async {
    try {
      // بناء URL الإيصال
      final url =
          '${AppConstants.baseUrl}/api/transactions/$transactionId/receipt';

      await downloadFile(
        url: url,
        fileName: fileName,
        context: context,
        token: token,
      );
    } catch (e) {
      rethrow;
    }
  }

  // ✅ دالة أخرى لتحميل الإيصال بدون BuildContext
  static Future<String> downloadReceiptSimple({
    required int transactionId,
    required String fileName,
  }) async {
    try {
      final url =
          '${AppConstants.baseUrl}/api/transactions/$transactionId/receipt';
      final dio = Dio();

      final authService = AuthService();
      final userToken = await authService.getToken();

      final headers = {
        'Accept': 'application/octet-stream',
        'Content-Type': 'application/json',
        if (userToken != null && userToken.isNotEmpty)
          'Authorization': 'Bearer $userToken',
      };

      final response = await dio.get(
        url,
        options: Options(
          responseType: ResponseType.bytes,
          headers: headers,
        ),
      );

      final dir = await getApplicationDocumentsDirectory();
      final filePath = '${dir.path}/$fileName';
      final file = File(filePath);

      await file.writeAsBytes(response.data as List<int>);

      return filePath;
    } catch (e) {
      rethrow;
    }
  }
}
