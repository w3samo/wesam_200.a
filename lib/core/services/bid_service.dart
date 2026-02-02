// lib/core/services/bid_service.dart
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:tenders_platform/core/api/api_client.dart';
import 'package:tenders_platform/core/api/api_endpoints.dart';
import 'package:tenders_platform/core/utils/storage.dart';
import 'package:tenders_platform/shared/models/bid_model.dart';

class BidService {
  final ApiClient _apiClient = ApiClient();
  final Storage _storage = Storage();

  Future<BidModel> submitBid(
      int tenderId,
      double financialAmount,
      String technicalProposal,
      int durationDays,
      String? notes,
      ) async {
    try {
      print('🚀 === بدء تقديم العرض ===');

      // جلب بيانات المستخدم مع await للاثنين
      final token = await _storage.getToken();
      final userId = await _storage.getUserId(); // ⬅️ ⬅️ ⬅️ هنا التعديل الأساسي!

      print('👤 User ID: $userId');
      print('🔑 Token موجود: ${token != null ? "نعم" : "لا"}');

      if (token == null || userId == null) {
        throw Exception('يجب تسجيل الدخول أولاً');
      }

      // تحضير البيانات
      final Map<String, dynamic> data = {
        'tender_id': tenderId,
        'user_id': userId,
        'financial_amount': financialAmount,
        'technical_proposal': technicalProposal,
        'duration_days': durationDays,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      };

      print('📦 البيانات المرسلة:');
      print(jsonEncode(data));
// في دالة submitBid في bid_service.dart، أضف قبل final endpoint:
      print('🔍 التحقق النهائي المكثف:');
      final Map<String, dynamic> finalData = {};

// 🔴 تحويل كل قيمة يدوياً
      finalData['tender_id'] = tenderId;
      finalData['user_id'] = userId.toString(); // ⬅️ تأكد String
      finalData['financial_amount'] = financialAmount;
      finalData['technical_proposal'] = technicalProposal;
      finalData['duration_days'] = durationDays;
      if (notes != null && notes.isNotEmpty) {
        finalData['notes'] = notes;
      }

      print('✅ البيانات المعدة للإرسال:');
      finalData.forEach((key, value) {
        print('   $key: "$value" (${value.runtimeType})');
      });

// 🔴 محاولة jsonEncode نهائية
      try {
        final jsonString = jsonEncode(finalData);
        print('✅ jsonEncode نجح! طول النص: ${jsonString.length}');
      } catch (e) {
        print('❌ فشل jsonEncode: $e');
        throw Exception('فشل في تحويل البيانات: $e');
      }

      final endpoint = ApiEndpoints.submitBid(tenderId);
      print('🌐 الإرسال إلى: $endpoint');

// 🔴 أرسل finalData بدلاً من data
      final response = await _apiClient.post(endpoint, data: finalData);


      final responseData = response.data;
      print('✅ الرد من الخادم: ${jsonEncode(responseData)}');

      if (responseData['success'] == true && responseData['data'] != null) {
        print('🎉 تم تقديم العرض بنجاح!');

        // طباعة تفاصيل البيانات المستلمة
        print('🔍 تفاصيل البيانات المستلمة:');
        final serverData = responseData['data'] as Map<String, dynamic>;
        serverData.forEach((key, value) {
          print('   $key: $value (${value.runtimeType})');
        });

        // التحويل الآمن للبيانات
        try {
          final bid = BidModel.fromJson(serverData);
          print('✅ تم تحويل البيانات بنجاح إلى BidModel');
          print('📊 بيانات العرض المحولة:');
          print('   - ID: ${bid.id}');
          print('   - Tender ID: ${bid.tenderId}');
          print('   - User ID: ${bid.userId}');
          print('   - Financial Amount: ${bid.financialAmount}');
          print('   - Duration Days: ${bid.durationDays}');
          print('   - Is Selected: ${bid.isSelected}');

          return bid;
        } catch (e, stackTrace) {
          print('❌ خطأ في تحويل البيانات: $e');
          print('❌ Stack Trace: $stackTrace');

          // التحويل اليدوي في حالة الخطأ
          print('🔄 محاولة التحويل اليدوي...');

          return BidModel(
            id: _parseInt(serverData['id']),
            tenderId: _parseInt(serverData['tender_id']),
            userId: _parseInt(serverData['user_id']),
            financialAmount: _parseDouble(serverData['financial_amount']),
            technicalProposal: serverData['technical_proposal'].toString(),
            durationDays: _parseInt(serverData['duration_days']),
            notes: serverData['notes']?.toString(),
            isSelected: _parseBool(serverData['is_selected']),
            createdAt: _parseDateTime(serverData['created_at']),
            updatedAt: _parseDateTime(serverData['updated_at']),
            tender: null,
            user: null,
          );
        }
      } else {
        final errorMsg = responseData['message'] ?? 'فشل في تقديم العرض';
        print('❌ $errorMsg');
        throw Exception(errorMsg);
      }
    } on DioException catch (e) {
      print('❌ خطأ Dio: ${e.message}');
      print('❌ الرد: ${e.response?.data}');

      String errorMessage = 'تعذر تقديم العرض';
      if (e.response?.data != null && e.response!.data is Map) {
        final errorData = e.response!.data as Map;
        errorMessage = errorData['message']?.toString() ?? errorMessage;
      }

      throw Exception(errorMessage);
    } catch (e, stackTrace) {
      print('❌ خطأ غير متوقع: $e');
      print('❌ Stack Trace: $stackTrace');
      throw Exception('خطأ غير متوقع: $e');
    }
  }

  // دوال مساعدة للتحليل
  int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is double) return value.toInt();
    if (value is num) return value.toInt();
    return 0;
  }

  double _parseDouble(dynamic value) {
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

  bool _parseBool(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) {
      final lower = value.toLowerCase();
      return lower == 'true' || lower == '1' || lower == 'yes';
    }
    return false;
  }

  DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    if (value is String) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }
    return DateTime.now();
  }

  Future<List<BidModel>> getProviderBids({
    int? tenderId,
    String? status,
    int page = 1,
    int perPage = 10,
  }) async {
    try {
      print('🔍 جلب عروض المورد - صفحة $page');

      final Map<String, dynamic> query = {
        'page': page,
        'per_page': perPage,
        if (tenderId != null) 'tender_id': tenderId,
        if (status != null && status.isNotEmpty) 'status': status,
      };

      final response = await _apiClient.get(
        ApiEndpoints.providerBids,
        queryParameters: query,
      );

      final data = response.data;

      if (data['success'] == true && data['data'] != null) {
        final bidsData = data['data']['data'] as List<dynamic>? ?? [];
        print('✅ تم جلب ${bidsData.length} عرض');
        return bidsData.map((json) => BidModel.fromJson(json)).toList();
      }

      print('⚠️ لا توجد عروض');
      return [];
    } catch (e) {
      print('❌ خطأ في جلب عروض المورد: $e');
      return [];
    }
  }

  Future<BidModel> getBidDetails(int bidId) async {
    try {
      print('🔍 جلب تفاصيل العرض #$bidId');

      final response = await _apiClient.get(ApiEndpoints.bidDetails(bidId));
      final data = response.data;

      if (data['success'] == true && data['data'] != null) {
        print('✅ تم جلب تفاصيل العرض');
        return BidModel.fromJson(data['data']);
      }

      throw Exception('لم يتم العثور على العرض');
    } catch (e) {
      print('❌ خطأ في جلب تفاصيل العرض: $e');
      throw Exception('تعذر جلب تفاصيل العرض');
    }
  }

  Future<void> updateBidStatus(int bidId, bool isSelected) async {
    try {
      print('✏️ تحديث حالة العرض #$bidId إلى ${isSelected ? "مقبول" : "معلق"}');

      await _apiClient.put(
        ApiEndpoints.bidDetails(bidId),
        data: {'is_selected': isSelected},
      );

      print('✅ تم تحديث حالة العرض بنجاح');
    } catch (e) {
      print('❌ خطأ في تحديث حالة العرض: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getBidStats() async {
    try {
      print('📊 جلب إحصائيات العروض');

      final bids = await getProviderBids();

      final total = bids.length;
      final pending = bids.where((b) => b.isPending).length;
      final accepted = bids.where((b) => b.isAccepted).length;
      final totalAmount = bids.fold(0.0, (sum, bid) => sum + bid.financialAmount);

      final stats = {
        'total': total,
        'pending': pending,
        'accepted': accepted,
        'totalAmount': totalAmount,
      };

      print('✅ الإحصائيات: $stats');
      return stats;
    } catch (e) {
      print('❌ خطأ في جلب الإحصائيات: $e');
      return {
        'total': 0,
        'pending': 0,
        'accepted': 0,
        'totalAmount': 0.0,
      };
    }
  }

  Future<List<BidModel>> filterBids({
    int? tenderId,
    int? userId,
    double? minAmount,
    double? maxAmount,
    bool? isSelected,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int perPage = 10,
  }) async {
    try {
      print('🔍 فلترة العروض');

      final Map<String, dynamic> query = {
        'page': page,
        'per_page': perPage,
        if (tenderId != null) 'tender_id': tenderId,
        if (userId != null) 'user_id': userId,
        if (minAmount != null) 'min_amount': minAmount,
        if (maxAmount != null) 'max_amount': maxAmount,
        if (isSelected != null) 'is_selected': isSelected,
        if (startDate != null) 'start_date': startDate.toIso8601String(),
        if (endDate != null) 'end_date': endDate.toIso8601String(),
      };

      final response = await _apiClient.get(
        '/api/bids/filter',
        queryParameters: query,
      );

      final data = response.data;

      if (data['success'] == true && data['data'] != null) {
        final bidsData = data['data']['data'] as List<dynamic>? ?? [];
        print('✅ تم فلترة ${bidsData.length} عرض');
        return bidsData.map((json) => BidModel.fromJson(json)).toList();
      }

      return [];
    } catch (e) {
      print('❌ خطأ في فلترة العروض: $e');
      return [];
    }
  }

  Future<List<BidModel>> getCompanyBids({
    int? tenderId,
    String? status,
    int page = 1,
    int perPage = 20,
    String? search,
  }) async {
    try {
      print('🏢 جلب عروض الشركة - صفحة $page');

      final Map<String, dynamic> query = {
        'page': page,
        'per_page': perPage,
        if (tenderId != null) 'tender_id': tenderId,
        if (status != null && status.isNotEmpty) 'status': status,
        if (search != null && search.isNotEmpty) 'search': search,
      };

      final response = await _apiClient.get(
        ApiEndpoints.bids,
        queryParameters: query,
      );

      final data = response.data;

      if (data['success'] == true && data['data'] != null) {
        final bidsData = data['data']['data'] as List<dynamic>? ?? [];
        print('✅ تم جلب ${bidsData.length} عرض للشركة');
        return bidsData.map((json) => BidModel.fromJson(json)).toList();
      }

      print('⚠️ لا توجد عروض للشركة');
      return [];
    } catch (e) {
      print('❌ خطأ في جلب عروض الشركة: $e');
      return [];
    }
  }

  Future<List<BidModel>> getTenderBidsForCompany(int tenderId) async {
    try {
      print('📋 جلب عروض المناقصة #$tenderId (للشركة)');

      final response = await _apiClient.get(
        ApiEndpoints.tenderBids(tenderId),
      );

      final data = response.data;

      if (data['success'] == true && data['data'] != null) {
        final bidsData = data['data'] as List<dynamic>? ?? [];
        print('✅ تم جلب ${bidsData.length} عرض للمناقصة #$tenderId');
        return bidsData.map((json) => BidModel.fromJson(json)).toList();
      }

      return [];
    } catch (e) {
      print('❌ خطأ في جلب عروض المناقصة: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> selectWinningBid(int tenderId, int bidId) async {
    try {
      print('🏆 اختيار العرض الفائز #$bidId للمناقصة #$tenderId');

      final response = await _apiClient.post(
        ApiEndpoints.selectBid(tenderId, bidId),
      );

      final data = response.data;

      if (data['success'] == true) {
        print('✅ تم اختيار العرض الفائز بنجاح');

        // تحديث حالة العرض محلياً
        await updateBidStatus(bidId, true);

        return {
          'success': true,
          'message': data['message'] ?? 'تم اختيار العرض الفائز بنجاح',
          'data': data['data'],
        };
      } else {
        throw Exception(data['message'] ?? 'فشل في اختيار العرض الفائز');
      }
    } catch (e) {
      print('❌ خطأ في اختيار العرض الفائز: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getCompanyBidStats() async {
    try {
      print('📊 جلب إحصائيات عروض الشركة');

      final bids = await getCompanyBids();

      final total = bids.length;
      final pending = bids.where((b) => b.isPending).length;
      final accepted = bids.where((b) => b.isAccepted).length;
      final rejected = bids.where((b) => !b.isPending && !b.isAccepted).length;

      final tenders = bids.map((b) => b.tenderId).toSet().length;

      final stats = {
        'total': total,
        'pending': pending,
        'accepted': accepted,
        'rejected': rejected,
        'tenders': tenders,
        'avgAmount': total > 0
            ? bids.fold(0.0, (sum, bid) => sum + bid.financialAmount) / total
            : 0.0,
      };

      print('✅ إحصائيات عروض الشركة: $stats');
      return stats;
    } catch (e) {
      print('❌ خطأ في جلب إحصائيات الشركة: $e');
      return {
        'total': 0,
        'pending': 0,
        'accepted': 0,
        'rejected': 0,
        'tenders': 0,
        'avgAmount': 0.0,
      };
    }
  }
}