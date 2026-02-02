// lib/core/services/provider_service.dart
import 'package:dio/dio.dart';
import 'package:tenders_platform/core/api/api_client.dart';
import 'package:tenders_platform/core/api/api_endpoints.dart';

class ProviderService {
  final ApiClient _apiClient = ApiClient();

  Future<Map<String, dynamic>> getProviderStats() async {
    try {
      print('📊 جلب إحصائيات المورد');

      final bidsResponse = await _apiClient.get(ApiEndpoints.providerBids);
      final tendersResponse = await _apiClient.get(ApiEndpoints.tenders);

      final bidsData = bidsResponse.data;
      final tendersData = tendersResponse.data;

      // معالجة بيانات العروض
      final List<dynamic> bids = [];
      if (bidsData['success'] == true && bidsData['data'] != null) {
        bids.addAll(bidsData['data']['data'] ?? []);
      }

      // معالجة بيانات المناقصات
      final List<dynamic> tenders = [];
      if (tendersData['success'] == true && tendersData['data'] != null) {
        tenders.addAll(tendersData['data']['data'] ?? []);
      }

      // حساب الإحصائيات
      final activeBids = bids.where((bid) => bid['status'] == 'pending').length;
      final wonBids = bids.where((bid) =>
      bid['status'] == 'accepted' || bid['status'] == 'winner'
      ).length;

      final availableTenders = tenders.where((tender) =>
      tender['status'] == 'open'
      ).length;

      double totalEarnings = 0;
      for (var bid in bids) {
        if (bid['status'] == 'accepted' || bid['status'] == 'winner') {
          final amount = bid['financial_amount'];
          if (amount != null) {
            totalEarnings += double.tryParse(amount.toString()) ?? 0;
          }
        }
      }

      print('✅ الإحصائيات: $activeBids عروض نشطة, $wonBids عروض ربحها, $availableTenders مناقصات متاحة');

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
      print('❌ خطأ في جلب إحصائيات المورد: $e');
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

  Future<void> requestCertification() async {
    try {
      print('📋 طلب التوثيق كمزود معتمد');

      await _apiClient.post(ApiEndpoints.requestCertification);

      print('✅ تم إرسال طلب التوثيق بنجاح');
    } catch (e) {
      print('❌ خطأ في طلب التوثيق: $e');
      throw Exception('تعذر إرسال طلب التوثيق');
    }
  }

  Future<void> uploadDocument(FormData formData) async {
    try {
      print('📎 رفع وثيقة');

      await _apiClient.uploadFile(
        ApiEndpoints.uploadDocument,
        formData,
      );

      print('✅ تم رفع الوثيقة بنجاح');
    } catch (e) {
      print('❌ خطأ في رفع الوثيقة: $e');
      throw Exception('تعذر رفع الوثيقة');
    }
  }

  Future<List<Map<String, dynamic>>> getMyDocuments() async {
    try {
      print('📂 جلب وثائقي');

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
      print('❌ خطأ في جلب الوثائق: $e');
      return [];
    }
  }

  Future<void> deleteDocument(int documentId) async {
    try {
      print('🗑️ حذف الوثيقة #$documentId');

      await _apiClient.delete(
        ApiEndpoints.deleteDocument(documentId),
      );

      print('✅ تم حذف الوثيقة بنجاح');
    } catch (e) {
      print('❌ خطأ في حذف الوثيقة: $e');
      throw Exception('تعذر حذف الوثيقة');
    }
  }

  Future<String> downloadDocument(int documentId) async {
    try {
      print('📥 تنزيل الوثيقة #$documentId');

      final response = await _apiClient.get(
        ApiEndpoints.downloadDocument(documentId),
      );

      final data = response.data;

      if (data['success'] == true && data['data'] != null) {
        return data['data']['url'] ?? data['data']['download_url'] ?? '';
      }

      throw Exception('لم يتم العثور على رابط التنزيل');
    } catch (e) {
      print('❌ خطأ في تنزيل الوثيقة: $e');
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
      print('❌ خطأ في جلب إحصائيات الملف الشخصي: $e');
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
}