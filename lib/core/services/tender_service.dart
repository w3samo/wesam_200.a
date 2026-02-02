// lib/core/services/tender_service.dart
import 'package:dio/dio.dart';
import 'package:tenders_platform/core/api/api_client.dart';
import 'package:tenders_platform/core/api/api_endpoints.dart';
import 'package:tenders_platform/shared/models/tender_model.dart';
import 'package:tenders_platform/shared/models/bid_model.dart';

class TenderService {
  final ApiClient _apiClient = ApiClient();

  Future<List<TenderModel>> getAllTenders({
    int? categoryId,
    String? location,
    double? minBudget,
    double? maxBudget,
    String? status,
    int page = 1,
    int perPage = 10,
  }) async {
    try {
      print('🔍 جلب المناقصات - الصفحة: $page');

      final Map<String, dynamic> query = {
        'page': page,
        'per_page': perPage,
      };

      if (categoryId != null) query['category_id'] = categoryId;
      if (location != null && location.isNotEmpty) query['location'] = location;
      if (minBudget != null) query['min_budget'] = minBudget;
      if (maxBudget != null) query['max_budget'] = maxBudget;
      if (status != null && status.isNotEmpty) query['status'] = status;

      final response = await _apiClient.get(
        ApiEndpoints.tenders,
        queryParameters: query,
      );

      print('✅ تم جلب المناقصات بنجاح - العدد: ${response.data['data']?['data']?.length ?? 0}');

      final data = response.data;

      if (data['success'] == true && data['data'] != null) {
        final tendersData = data['data']['data'] as List<dynamic>?;

        if (tendersData != null) {
          final tenders = <TenderModel>[];

          for (var json in tendersData) {
            try {
              final tender = TenderModel.fromJson(json);
              tenders.add(tender);
            } catch (e) {
              print('❌ خطأ في تحويل JSON: $e');
              print('📄 JSON: $json');
            }
          }

          return tenders;
        }
      }

      return [];
    } on DioException catch (e) {
      print('❌ خطأ Dio في جلب المناقصات: ${e.message}');
      print('📊 نوع الخطأ: ${e.type}');
      print('🔗 URL: ${e.requestOptions.uri}');

      if (e.type == DioExceptionType.connectionError) {
        throw Exception('تعذر الاتصال بالخادم. يرجى التحقق من اتصال الإنترنت.');
      }

      throw Exception('حدث خطأ في جلب المناقصات');
    } catch (e) {
      print('❌ خطأ غير متوقع في جلب المناقصات: $e');
      throw Exception('حدث خطأ غير متوقع');
    }
  }

  Future<TenderModel> getTenderDetails(int tenderId) async {
    try {
      print('🔍 جلب تفاصيل المناقصة #$tenderId');

      final response = await _apiClient.get(
        ApiEndpoints.tenderDetails(tenderId),
      );

      print('✅ تم جلب تفاصيل المناقصة بنجاح');

      final data = response.data;

      if (data['success'] == true && data['data'] != null) {
        return TenderModel.fromJson(data['data']);
      }

      throw Exception('لم يتم العثور على المناقصة');
    } on DioException catch (e) {
      print('❌ خطأ في جلب تفاصيل المناقصة: $e');
      throw Exception('تعذر جلب تفاصيل المناقصة');
    }
  }
// lib/core/services/tender_service.dart - أضيفي هذه الدالة
Future<int> getTenderBidsCount(int tenderId) async {
  try {
    print('🔍 جلب عدد العروض للمناقصة #$tenderId');
    
    // جرب الـ endpoint التالي إذا كان موجوداً في Laravel
    final response = await _apiClient.get(
      '${ApiEndpoints.tenderDetails(tenderId)}/bids-count',
    );
    
    final data = response.data;
    
    if (data['success'] == true) {
      // حاولي استخراج العدد بطرق مختلفة
      int count = 0;
      
      if (data['data'] != null) {
        if (data['data'] is Map && data['data']['count'] != null) {
          count = _safeInt(data['data']['count']);
        } else if (data['data'] is int) {
          count = data['data'];
        } else if (data['data'] is String) {
          count = int.tryParse(data['data']) ?? 0;
        }
      } else if (data['count'] != null) {
        count = _safeInt(data['count']);
      }
      
      print('✅ عدد العروض للمناقصة #$tenderId: $count');
      return count;
    }
    
    print('⚠️ لم يتم العثور على عدد العروض');
    return 0;
    
  } catch (e) {
    // إذا فشل الـ endpoint الأول، جربي طريقة بديلة
    print('⚠️ المحاولة الأولى فشلت: $e، جرب الطريقة البديلة...');
    
    try {
      // الطريقة البديلة: جلب جميع العروض ثم عدها
      final bids = await getTenderBids(tenderId);
      final count = bids.length;
      print('✅ عدد العروض (الطريقة البديلة): $count');
      return count;
    } catch (e2) {
      print('❌ فشلت الطريقة البديلة: $e2');
      return 0;
    }
  }
}

// أضيفي هذه الدالة المساعدة
int _safeInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is String) return int.tryParse(value) ?? 0;
  if (value is double) return value.toInt();
  if (value is num) return value.toInt();
  return 0;
}

// وإذا لم تكن موجودة، أضيفي دالة getTenderBids
Future<List<BidModel>> getTenderBids(int tenderId) async {
  try {
    print('🔍 جلب عروض المناقصة #$tenderId');
    
    final response = await _apiClient.get(
      '${ApiEndpoints.tenderDetails(tenderId)}/bids',
    );
    
    final data = response.data;
    
    if (data['success'] == true && data['data'] != null) {
      final bidsData = data['data'] as List<dynamic>? ?? [];
      return bidsData.map((json) => BidModel.fromJson(json)).toList();
    }
    
    return [];
  } catch (e) {
    print('❌ خطأ في جلب عروض المناقصة: $e');
    return [];
  }
}
  Future<List<TenderModel>> getMyTenders() async {
    try {
      print('🔍 [TenderService] جلب مناقصاتي');

      final response = await _apiClient.get(ApiEndpoints.myTenders);

      final data = response.data;
      print('📦 [TenderService] بنية الرد: ${data.runtimeType}');

      if (data['success'] == true) {
        // حاول جميع البنى المحتملة
        List<dynamic>? tendersData;

        // الحالة 1: data['data'] مباشرة
        if (data['data'] is List) {
          tendersData = data['data'] as List<dynamic>;
          print('✅ [TenderService] بنية مباشرة: ${tendersData.length} مناقصة');
        }
        // الحالة 2: data['data']['data'] (pagination)
        else if (data['data'] != null &&
            data['data'] is Map &&
            data['data']['data'] is List) {
          tendersData = data['data']['data'] as List<dynamic>;
          print('✅ [TenderService] بنية pagination: ${tendersData.length} مناقصة');
        }

        if (tendersData != null && tendersData.isNotEmpty) {
          final result = <TenderModel>[];

          for (var json in tendersData) {
            try {
              final tender = TenderModel.fromJson(json);
              result.add(tender);
            } catch (e) {
              print('❌ خطأ في تحويل JSON: $e');
              print('📄 JSON المسبب: $json');

              // إنشاء TenderModel يدوياً باستخدام الحقول المتاحة فقط
              final tender = TenderModel(
                id: _safeInt(json['id']),
                title: json['title']?.toString() ?? 'بدون عنوان',
                description: json['description']?.toString() ?? '',
                categoryId: _safeInt(json['category_id']),
                categoryName: json['category']?['name']?.toString() ??
                    json['category_name']?.toString(),
                budget: _safeDouble(json['budget']),
                location: json['location']?.toString() ?? 'غير محدد',
                status: json['status']?.toString() ?? 'open',
                companyId: _safeInt(json['company_id'] ?? json['user_id']),
                companyName: json['company']?['name']?.toString() ??
                    json['company_name']?.toString(),
                closingDate: _parseDateTime(json['closing_date']),
                bidsCount: _safeInt(json['bids_count'] ?? json['bids']?.length),
              );
              result.add(tender);
            }
          }

          print('✅ [TenderService] تم تحويل ${result.length} مناقصة بنجاح');
          return result;
        }
      }

      print('⚠️ [TenderService] لا توجد مناقصات أو بيانات فارغة');
      return [];
    } on DioException catch (e) {
      print('❌ [TenderService] خطأ Dio في جلب مناقصاتي: ${e.message}');
      print('🔗 URL: ${e.requestOptions.uri}');
      print('📊 الرد: ${e.response?.data}');
      print('🧾 StackTrace: ${e.stackTrace}');
      return [];
    } catch (e) {
      print('❌ [TenderService] خطأ غير متوقع: $e');
      print('🧾 StackTrace: $e');
      return [];
    }
  }
// أضف هذه الدوال المساعدة في TenderService

  double _safeDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      final clean = value.replaceAll(',', '').trim();
      return double.tryParse(clean) ?? 0.0;
    }
    if (value is num) return value.toDouble();
    return 0.0;
  }

  DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    if (value is String) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }
    return DateTime.now();
  }
  Future<TenderModel> createTender(Map<String, dynamic> tenderData) async {
    try {
      print('➕ إنشاء مناقصة جديدة');

      final response = await _apiClient.post(
        ApiEndpoints.tenders,
        data: tenderData,
      );

      final data = response.data;

      if (data['success'] == true && data['data'] != null) {
        return TenderModel.fromJson(data['data']);
      }

      throw Exception('فشل في إنشاء المناقصة');
    } on DioException catch (e) {
      print('❌ خطأ في إنشاء المناقصة: $e');

      if (e.response?.data != null) {
        final errorData = e.response!.data;
        if (errorData['errors'] != null) {
          final errors = errorData['errors'];
          final errorMessages = errors.values.map((v) => v.join(', ')).join('\n');
          throw Exception(errorMessages);
        }
      }

      throw Exception('تعذر إنشاء المناقصة');
    }
  }

  Future<TenderModel> updateTender(
      int tenderId,
      Map<String, dynamic> tenderData,
      ) async {
    try {
      print('✏️ تحديث المناقصة #$tenderId');

      final response = await _apiClient.put(
        ApiEndpoints.tenderDetails(tenderId),
        data: tenderData,
      );

      final data = response.data;

      if (data['success'] == true && data['data'] != null) {
        return TenderModel.fromJson(data['data']);
      }

      throw Exception('فشل في تحديث المناقصة');
    } on DioException catch (e) {
      print('❌ خطأ في تحديث المناقصة: $e');
      throw Exception('تعذر تحديث المناقصة');
    }
  }

  Future<void> uploadAttachment(
      int tenderId,
      FormData formData,
      ) async {
    try {
      print('📎 رفع مرفق للمناقصة #$tenderId');

      await _apiClient.uploadFile(
        ApiEndpoints.tenderAttachments(tenderId),
        formData,
      );

      print('✅ تم رفع المرفق بنجاح');
    } on DioException catch (e) {
      print('❌ خطأ في رفع المرفق: $e');
      throw Exception('تعذر رفع المرفق');
    }
  }

  Future<void> closeTender(
      int tenderId,
      String completionNotes,
      int rating,
      ) async {
    try {
      print('🔒 إغلاق المناقصة #$tenderId');

      await _apiClient.post(
        ApiEndpoints.closeTender(tenderId),
        data: {
          'completion_notes': completionNotes,
          'rating': rating,
        },
      );

      print('✅ تم إغلاق المناقصة بنجاح');
    } on DioException catch (e) {
      print('❌ خطأ في إغلاق المناقصة: $e');
      throw Exception('تعذر إغلاق المناقصة');
    }
  }

  Future<List<dynamic>> getTenderAttachments(int tenderId) async {
    try {
      print('📂 جلب مرفقات المناقصة #$tenderId');

      final response = await _apiClient.get(
        ApiEndpoints.tenderAttachments(tenderId),
      );

      final data = response.data;

      if (data['success'] == true && data['data'] != null) {
        final attachments = data['data']['data'] as List<dynamic>?;
        return attachments ?? [];
      }

      return [];
    } on DioException catch (e) {
      print('❌ خطأ في جلب المرفقات: $e');
      return [];
    }
  }
}