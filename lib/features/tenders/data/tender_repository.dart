import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:tenders_platform/core/api/api_client.dart';
import 'package:tenders_platform/core/api/api_endpoints.dart';
import 'package:tenders_platform/shared/models/tender_model.dart';

class TenderRepository {
  final ApiClient _apiClient = ApiClient();

  // جلب جميع المناقصات
  Future<List<TenderModel>> getAllTenders({
    int? categoryId,
    String? location,
    double? minBudget,
    double? maxBudget,
    String? status,
  }) async {
    try {
      Map<String, dynamic> queryParams = {};
      if (categoryId != null) queryParams['category_id'] = categoryId;
      if (location != null && location.isNotEmpty) {
        queryParams['location'] = location;
      }
      if (minBudget != null) queryParams['min_budget'] = minBudget;
      if (maxBudget != null) queryParams['max_budget'] = maxBudget;
      if (status != null && status.isNotEmpty) queryParams['status'] = status;

      final response = await _apiClient.get(
        ApiEndpoints.tenders,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      if (response.data['data'] is List) {
        return (response.data['data'] as List)
            .map((json) => TenderModel.fromJson(json))
            .toList();
      }

      return [];
    } catch (e) {
      rethrow;
    }
  }

  // جلب مناقصات طالب الخدمة
// جلب مناقصات طالب الخدمة
  Future<List<TenderModel>> getMyTenders() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.myTenders);

      // تحقق من بنية الرد
      if (response.data != null && response.data['success'] == true) {
        final responseData = response.data;

        // الحالة 1: data['data'] هو List مباشرة
        if (responseData['data'] is List) {
          final tenders = (responseData['data'] as List)
              .map((json) => TenderModel.fromJson(json))
              .toList();
          return tenders;
        }

        // الحالة 2: data['data']['data'] هو List (pagination)
        else if (responseData['data'] != null &&
            responseData['data'] is Map &&
            responseData['data']['data'] is List) {
          final tenders = (responseData['data']['data'] as List)
              .map((json) => TenderModel.fromJson(json))
              .toList();
          return tenders;
        }
      }

      return [];
    } catch (e) {
      return []; // ارجع بقائمة فارغة بدلاً من rethrow
    }
  }

  // جلب تفاصيل مناقصة
  Future<TenderModel> getTenderDetails(int tenderId) async {
    try {
      final response =
          await _apiClient.get(ApiEndpoints.tenderDetails(tenderId));

      if (response.data['data'] != null) {
        return TenderModel.fromJson(response.data['data']);
      }

      throw Exception('لا توجد بيانات للمناقصة');
    } catch (e) {
      rethrow;
    }
  }

  // إنشاء مناقصة جديدة
  // إنشاء مناقصة جديدة - نسخة معدلة
  Future<TenderModel> createTender({
    required String title,
    required String description,
    required int categoryId,
    required double budget,
    required String currency,
    required String location,
    required DateTime closingDate,
    required DateTime deadline,
    required int durationDays,
  }) async {
    try {
      // تنسيق التواريخ بصيغة MySQL (YYYY-MM-DD HH:MM:SS)
      final DateFormat formatter = DateFormat('yyyy-MM-dd HH:mm:ss');
      final closingDateFormatted = formatter.format(closingDate);
      final deadlineFormatted = formatter.format(deadline);

      final data = {
        'title': title,
        'description': description,
        'category_id': categoryId,
        'budget': budget,
        'currency': currency.toUpperCase(),
        'location': location,
        'closing_date': closingDateFormatted, // الصيغة الجديدة
        'deadline': deadlineFormatted, // الصيغة الجديدة
        'duration_days': durationDays,
      };

      data.forEach((key, value) {});

      final response = await _apiClient.post(
        ApiEndpoints.tenders,
        data: data,
      );

      if (response.data['data'] != null) {
        return TenderModel.fromJson(response.data['data']);
      }

      throw Exception('فشل إنشاء المناقصة');
    } catch (e) {
      if (e is DioException) {}
      rethrow;
    }
  }

  // تحديث مناقصة
  Future<TenderModel> updateTender({
    required int tenderId,
    String? title,
    String? description,
    int? categoryId,
    double? budget,
    String? currency,
    String? location,
    DateTime? closingDate,
  }) async {
    try {
      Map<String, dynamic> updateData = {};
      if (title != null) updateData['title'] = title;
      if (description != null) updateData['description'] = description;
      if (categoryId != null) updateData['category_id'] = categoryId;
      if (budget != null) updateData['budget'] = budget;
      if (currency != null && currency.trim().isNotEmpty) {
        updateData['currency'] = currency.toUpperCase();
      }
      if (location != null) updateData['location'] = location;
      if (closingDate != null) {
        updateData['closing_date'] = closingDate.toIso8601String();
      }

      final response = await _apiClient.put(
        ApiEndpoints.tenderDetails(tenderId),
        data: updateData,
      );

      if (response.data['data'] != null) {
        return TenderModel.fromJson(response.data['data']);
      }

      throw Exception('فشل تحديث المناقصة');
    } catch (e) {
      rethrow;
    }
  }

  // حذف مناقصة
  Future<void> deleteTender(int tenderId) async {
    try {
      await _apiClient.delete(ApiEndpoints.tenderDetails(tenderId));
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> uploadTenderAttachment(
    int tenderId,
    String filePath,
    String fileName,
    String description,
  ) async {
    try {
      final formData = FormData.fromMap({
        'attachment':
            await MultipartFile.fromFile(filePath, filename: fileName),
        'description': description,
      });

      final response = await _apiClient.post(
        '/api/tenders/$tenderId/attachments',
        data: formData,
      );

      return response.data['success'] == true;
    } on DioException {
      throw Exception('تعذر رفع المرفق');
    }
  }
  // رفع ملفات المناقصة

  // جلب ملفات المناقصة
  Future<List<Map<String, dynamic>>> getTenderAttachments(int tenderId) async {
    try {
      final response =
          await _apiClient.get(ApiEndpoints.tenderAttachments(tenderId));

      if (response.data['data'] is List) {
        return (response.data['data'] as List).cast<Map<String, dynamic>>();
      }

      return [];
    } catch (e) {
      rethrow;
    }
  }

  // إغلاق المناقصة
  Future<void> closeTender({
    required int tenderId,
    required String completionNotes,
    required int rating,
  }) async {
    try {
      await _apiClient.post(
        ApiEndpoints.closeTender(tenderId),
        data: {
          'completion_notes': completionNotes,
          'rating': rating,
        },
      );
    } catch (e) {
      rethrow;
    }
  }
}
