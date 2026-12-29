import 'package:dio/dio.dart';
import 'package:tenders_platform/core/api/api_client.dart';
import 'package:tenders_platform/core/api/api_endpoints.dart';

class ProviderService {
  final ApiClient _apiClient = ApiClient();

  Future<Map<String, dynamic>> getProviderStats() async {
    try {
      final bidsResponse = await _apiClient.get(ApiEndpoints.providerBids);
      final tendersResponse = await _apiClient.get(
        ApiEndpoints.tenders,
        queryParameters: {
          'status': 'open',
          'page': 1,
          'per_page': 100,
        },
      );

      final bidsData = bidsResponse.data;
      final tendersData = tendersResponse.data;

      // معالجة بيانات العروض
      final List<dynamic> bids = [];
      if (bidsData['success'] == true && bidsData['data'] != null) {
        bids.addAll(bidsData['data']['data'] ?? []);
      }

      // معالجة بيانات المناقصات
      final List<dynamic> tenders = [];
      int? availableTendersTotal;
      if (tendersData['success'] == true && tendersData['data'] != null) {
        final dataNode = tendersData['data'];

        if (dataNode is Map<String, dynamic>) {
          if (dataNode['data'] is List) {
            tenders.addAll(dataNode['data'] as List<dynamic>);
          }

          availableTendersTotal = _parseInt(
            dataNode['total'] ??
                (dataNode['meta'] is Map<String, dynamic>
                    ? (dataNode['meta'] as Map<String, dynamic>)['total']
                    : null) ??
                (dataNode['pagination'] is Map<String, dynamic>
                    ? (dataNode['pagination'] as Map<String, dynamic>)['total']
                    : null),
          );
        } else if (dataNode is List) {
          tenders.addAll(dataNode);
        }
      }

      // حساب الإحصائيات
      final activeBids = bids.where((bid) => bid['status'] == 'pending').length;
      final wonBids = bids
          .where(
              (bid) => bid['status'] == 'accepted' || bid['status'] == 'winner')
          .length;

      final availableTenders = availableTendersTotal ??
          tenders
              .where((tender) => tender['status']?.toString() == 'open')
              .length;

      double totalEarnings = 0;
      for (var bid in bids) {
        if (bid['status'] == 'accepted' || bid['status'] == 'winner') {
          final amount = bid['financial_amount'];
          if (amount != null) {
            totalEarnings += double.tryParse(amount.toString()) ?? 0;
          }
        }
      }

      return {
        'success': true,
        'activeBids': activeBids,
        'wonBids': wonBids,
        'availableTenders': availableTenders,
        'totalEarnings': totalEarnings,
        'bidsCount': bids.length,
        'tendersCount': tenders.length,
      };
    } catch (e) {
      return {
        'success': false,
        'activeBids': 0,
        'wonBids': 0,
        'availableTenders': 0,
        'totalEarnings': 0.0,
        'bidsCount': 0,
        'tendersCount': 0,
      };
    }
  }

// في provider_service.dart - تعديل دالة uploadDocument
  Future<Map<String, dynamic>> uploadDocument(FormData formData) async {
    try {
      // إضافة headers للتأكد من استقبال JSON
      final options = Options(
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'multipart/form-data',
        },
        sendTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
      );

      final response = await _apiClient.post(
        ApiEndpoints.uploadDocument,
        data: formData,
        options: options,
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = response.data;

        if (data['success'] == true) {
          return {
            'success': true,
            'message': data['message'] ?? 'تم رفع الوثيقة بنجاح',
            'data': data['data'],
          };
        } else {
          return {
            'success': false,
            'message': data['message'] ?? 'فشل في رفع الوثيقة',
            'errors': data['errors'],
          };
        }
      } else {
        return {
          'success': false,
          'message': 'خطأ في السيرفر: ${response.statusCode}',
        };
      }
    } catch (e) {
      // تحديد نوع الخطأ
      String errorMessage = 'تعذر الاتصال بالسيرفر';
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Connection failed')) {
        errorMessage = 'تعذر الاتصال بالإنترنت';
      } else if (e.toString().contains('Timeout')) {
        errorMessage = 'انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى';
      } else if (e.toString().contains('size')) {
        errorMessage = 'حجم الملف كبير جداً';
      }

      return {
        'success': false,
        'message': '$errorMessage: $e',
      };
    }
  }

  Future<void> requestCertification() async {
    try {
      await _apiClient.post(ApiEndpoints.requestCertification);
    } catch (e) {
      throw Exception('تعذر إرسال طلب التوثيق');
    }
  }

  Future<List<Map<String, dynamic>>> getMyDocuments() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.getDocuments);

      final data = response.data;

      if (data['success'] == true && data['data'] != null) {
        final documents = data['data']['data'] as List<dynamic>?;

        if (documents != null) {
          return documents.cast<Map<String, dynamic>>();
        }
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  Future<void> deleteDocument(int documentId) async {
    try {
      await _apiClient.delete(
        ApiEndpoints.deleteDocument(documentId),
      );
    } catch (e) {
      throw Exception('تعذر حذف الوثيقة');
    }
  }

  Future<String> downloadDocument(int documentId) async {
    try {
      final response = await _apiClient.get(
        ApiEndpoints.downloadDocument(documentId),
      );

      final data = response.data;

      if (data['success'] == true && data['data'] != null) {
        return data['data']['url'] ?? data['data']['download_url'] ?? '';
      }

      throw Exception('لم يتم العثور على رابط التنزيل');
    } catch (e) {
      throw Exception('تعذر تنزيل الوثيقة');
    }
  }

  Future<Map<String, dynamic>> getProfileStats() async {
    try {
      final stats = await getProviderStats();
      final documents = await getMyDocuments();

      return {
        ...stats,
        'documentsCount': documents.length,
        'certified': documents.any((doc) => doc['is_approved'] == true),
      };
    } catch (e) {
      return {
        'success': false,
        'activeBids': 0,
        'wonBids': 0,
        'availableTenders': 0,
        'totalEarnings': 0.0,
        'documentsCount': 0,
        'certified': false,
      };
    }
  }

  int? _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value.trim());
    return null;
  }
}
