import 'package:dio/dio.dart';
import 'package:tenders_platform/core/api/api_client.dart';
import 'package:tenders_platform/core/api/api_endpoints.dart';
import 'package:tenders_platform/shared/models/tender_model.dart';
import 'package:tenders_platform/shared/models/category_model.dart';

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
      print('📥 جلب جميع المناقصات...');
      
      Map<String, dynamic> queryParams = {};
      if (categoryId != null) queryParams['category_id'] = categoryId;
      if (location != null && location.isNotEmpty) queryParams['location'] = location;
      if (minBudget != null) queryParams['min_budget'] = minBudget;
      if (maxBudget != null) queryParams['max_budget'] = maxBudget;
      if (status != null && status.isNotEmpty) queryParams['status'] = status;
      
      final response = await _apiClient.get(
        ApiEndpoints.tenders,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );
      
      print('✅ استجابة المناقصات: ${response.data}');
      
      if (response.data['data'] is List) {
        return (response.data['data'] as List)
            .map((json) => TenderModel.fromJson(json))
            .toList();
      }
      
      return [];
    } catch (e) {
      print('❌ خطأ في جلب المناقصات: $e');
      rethrow;
    }
  }

  // جلب مناقصات الشركة
// جلب مناقصات الشركة
  Future<List<TenderModel>> getMyTenders() async {
    try {
      print('📥 جلب مناقصاتي...');
      final response = await _apiClient.get(ApiEndpoints.myTenders);

      print('📊 بيانات الرد كاملة: ${response.data}');
      print('📊 بنية الرد: ${response.data.runtimeType}');

      // تحقق من بنية الرد
      if (response.data != null && response.data['success'] == true) {
        final responseData = response.data;

        // الحالة 1: data['data'] هو List مباشرة
        if (responseData['data'] is List) {
          final tenders = (responseData['data'] as List)
              .map((json) => TenderModel.fromJson(json))
              .toList();
          print('✅ تم جلب ${tenders.length} مناقصة (مباشرة)');
          return tenders;
        }

        // الحالة 2: data['data']['data'] هو List (pagination)
        else if (responseData['data'] != null &&
            responseData['data'] is Map &&
            responseData['data']['data'] is List) {
          final tenders = (responseData['data']['data'] as List)
              .map((json) => TenderModel.fromJson(json))
              .toList();
          print('✅ تم جلب ${tenders.length} مناقصة (مع pagination)');
          return tenders;
        }
      }

      print('⚠️ لا توجد مناقصات أو بيانات فارغة');
      return [];
    } catch (e) {
      print('❌ خطأ في جلب مناقصاتي: $e');
      print('🧾 StackTrace: ${e.toString()}');
      return []; // ارجع بقائمة فارغة بدلاً من rethrow
    }
  }
  // جلب تفاصيل مناقصة
  Future<TenderModel> getTenderDetails(int tenderId) async {
    try {
      print('📥 جلب تفاصيل المناقصة ID: $tenderId');
      final response = await _apiClient.get(ApiEndpoints.tenderDetails(tenderId));
      
      if (response.data['data'] != null) {
        return TenderModel.fromJson(response.data['data']);
      }
      
      throw Exception('لا توجد بيانات للمناقصة');
    } catch (e) {
      print('❌ خطأ في جلب تفاصيل المناقصة: $e');
      rethrow;
    }
  }

  // إنشاء مناقصة جديدة
  Future<TenderModel> createTender({
    required String title,
    required String description,
    required int categoryId,
    required double budget,
    required String location,
    required DateTime closingDate,
  }) async {
    try {
      print('📝 إنشاء مناقصة جديدة...');
      print('📌 العنوان: $title');
      print('💰 الميزانية: $budget');
      print('📍 الموقع: $location');

      final response = await _apiClient.post(
        ApiEndpoints.tenders,
        data: {
          'title': title,
          'description': description,
          'category_id': categoryId,
          'budget': budget,
          'location': location,
          'closing_date': closingDate.toIso8601String(),
        },
      );

      print('✅ استجابة إنشاء المناقصة: ${response.data}');

      if (response.data['data'] != null) {
        return TenderModel.fromJson(response.data['data']);
      }

      throw Exception('فشل إنشاء المناقصة');
    } catch (e) {
      print('❌ خطأ في إنشاء المناقصة: $e');
      if (e is DioException) {
        print('📊 تفاصيل الخطأ: ${e.response?.data}');
      }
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
    String? location,
    DateTime? closingDate,
  }) async {
    try {
      print('✏️ تحديث المناقصة ID: $tenderId');

      Map<String, dynamic> updateData = {};
      if (title != null) updateData['title'] = title;
      if (description != null) updateData['description'] = description;
      if (categoryId != null) updateData['category_id'] = categoryId;
      if (budget != null) updateData['budget'] = budget;
      if (location != null) updateData['location'] = location;
      if (closingDate != null) updateData['closing_date'] = closingDate.toIso8601String();

      final response = await _apiClient.put(
        ApiEndpoints.tenderDetails(tenderId),
        data: updateData,
      );

      print('✅ استجابة تحديث المناقصة: ${response.data}');

      if (response.data['data'] != null) {
        return TenderModel.fromJson(response.data['data']);
      }

      throw Exception('فشل تحديث المناقصة');
    } catch (e) {
      print('❌ خطأ في تحديث المناقصة: $e');
      rethrow;
    }
  }

  // حذف مناقصة
  Future<void> deleteTender(int tenderId) async {
    try {
      print('🗑️ حذف المناقصة ID: $tenderId');
      await _apiClient.delete(ApiEndpoints.tenderDetails(tenderId));
      print('✅ تم حذف المناقصة بنجاح');
    } catch (e) {
      print('❌ خطأ في حذف المناقصة: $e');
      rethrow;
    }
  }

  // رفع ملفات المناقصة
  Future<void> uploadTenderAttachment({
    required int tenderId,
    required String filePath,
    required String type,
    required String description,
  }) async {
    try {
      print('📎 رفع ملف للمناقصة ID: $tenderId');
      print('📄 نوع الملف: $type');
      print('📝 الوصف: $description');
      
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath),
        'type': type,
        'description': description,
      });
      
      final response = await _apiClient.uploadFile(
        ApiEndpoints.tenderAttachments(tenderId),
        formData,
      );
      
      print('✅ تم رفع الملف بنجاح: ${response.data}');
    } catch (e) {
      print('❌ خطأ في رفع الملف: $e');
      rethrow;
    }
  }

  // جلب ملفات المناقصة
  Future<List<Map<String, dynamic>>> getTenderAttachments(int tenderId) async {
    try {
      print('📎 جلب ملفات المناقصة ID: $tenderId');
      final response = await _apiClient.get(ApiEndpoints.tenderAttachments(tenderId));
      
      if (response.data['data'] is List) {
        return (response.data['data'] as List).cast<Map<String, dynamic>>();
      }
      
      return [];
    } catch (e) {
      print('❌ خطأ في جلب ملفات المناقصة: $e');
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
      print('🔒 إغلاق المناقصة ID: $tenderId');
      
      final response = await _apiClient.post(
        ApiEndpoints.closeTender(tenderId),
        data: {
          'completion_notes': completionNotes,
          'rating': rating,
        },
      );
      
      print('✅ تم إغلاق المناقصة بنجاح: ${response.data}');
    } catch (e) {
      print('❌ خطأ في إغلاق المناقصة: $e');
      rethrow;
    }
  }
}