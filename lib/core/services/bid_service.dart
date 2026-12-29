// lib/core/services/bid_service.dart
import 'package:dio/dio.dart';
import 'package:tenders_platform/core/api/api_client.dart';
import 'package:tenders_platform/core/api/api_endpoints.dart';
import 'package:tenders_platform/core/services/tender_service.dart';
import 'package:tenders_platform/core/utils/storage.dart';
import 'package:tenders_platform/shared/models/bid_model.dart';

import '../../shared/models/tender_model.dart';
import 'notification_service.dart';

class BidService {
  final ApiClient _apiClient = ApiClient();
  final Storage _storage = Storage();

  Future<BidModel> submitBid(
    int tenderId,
    double financialAmount,
    String technicalProposal,
    int durationDays,
    String? notes,
    String? currency,
  ) async {
    try {
      // جلب بيانات المستخدم
      final token = await _storage.getToken();
      final userId = await _storage.getUserId();
      await _storage.getUserName();

      if (token == null || userId == null) {
        throw Exception('يجب تسجيل الدخول أولاً');
      }

      // تحضير البيانات للإرسال
      final normalizedCurrency = _normalizeCurrency(currency);
      final Map<String, dynamic> finalData = {
        'tender_id': tenderId,
        'user_id': userId.toString(),
        'financial_amount': financialAmount,
        'technical_proposal': technicalProposal,
        'duration_days': durationDays,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
        if (normalizedCurrency != null) 'currency': normalizedCurrency,
      };

      finalData.forEach((key, value) {});

      final endpoint = ApiEndpoints.submitBid(tenderId);

      final response = await _apiClient.post(endpoint, data: finalData);
      final responseData = response.data;

      if (responseData['success'] == true && responseData['data'] != null) {
        final serverData = responseData['data'] as Map<String, dynamic>;

        BidModel bid;
        try {
          bid = BidModel.fromJson(serverData);
        } catch (e) {
          // التحويل اليدوي مع جميع المعلمات المطلوبة
          bid = BidModel(
            id: _parseInt(serverData['id']),
            tenderId: _parseInt(serverData['tender_id']),
            userId: _parseInt(serverData['user_id']),
            financialAmount: _parseDouble(serverData['financial_amount']),
            durationDays: _parseInt(serverData['duration_days']),
            // جميع المعلمات المطلوبة
            proposal: serverData['proposal']?.toString() ?? technicalProposal,
            technicalProposal: serverData['technical_proposal']?.toString() ??
                technicalProposal,
            notes: serverData['notes']?.toString() ?? notes ?? '',
            status: serverData['status']?.toString() ?? 'pending',
            createdAt: _parseDateTime(serverData['created_at']),
            updatedAt: _parseDateTime(serverData['updated_at']),
            user: null,
            tender: null,
            isSelected: _parseBool(serverData['is_selected']),
            isWinning: _parseBool(serverData['is_winning']),
          );
        }

        // ✅ إرسال إشعار إلى صاحب المناقصة
        try {
          final notificationService = NotificationService();
          final tenderService = TenderService();
          final tender = await tenderService.getTenderDetails(tenderId);

          // احصل على معلومات المستخدم الحالي
          final storage = Storage();
          final userName = await storage.getUserName() ?? 'مزود خدمة جديد';

          // استخدم الطريقة المحسنة
          await notificationService.sendBidSubmittedNotificationV2(
            tenderId: tenderId,
            bidId: bid.id,
            tenderTitle: tender.title,
            providerName: userName,
            companyUserId: tender.companyId,
          );
        } catch (e) {
          // ✅ المحاولة البديلة: إنشاء إشعار مباشر
          try {
            final notificationService = NotificationService();
            final storage = Storage();
            final userName = await storage.getUserName() ?? 'مزود خدمة جديد';
            final tenderService = TenderService();
            final tender = await tenderService.getTenderDetails(tenderId);

            await notificationService.createNotification(
              userId: tender.companyId,
              title: 'عرض جديد على مناقصتك 📋',
              message: 'قدم $userName عرضًا على مناقصتك "${tender.title}"',
              type: 'bid_submitted',
              tenderId: tenderId,
              bidId: bid.id,
              data: {
                'tender_id': tenderId,
                'bid_id': bid.id,
                'tender_title': tender.title,
                'provider_name': userName,
                'action': 'view_bids',
              },
            );
          } catch (e2) {
            // Best-effort: failure is intentionally ignored here.
          }
        }

        return bid;
      } else {
        final errorMsg = responseData['message'] ?? 'فشل في تقديم العرض';
        throw Exception(errorMsg);
      }
    } catch (e) {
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

  String? _normalizeCurrency(String? currency) {
    if (currency == null || currency.trim().isEmpty) return null;
    final value = currency.trim().toLowerCase();
    if (value == 'usd' || value.contains('دولار') || value.contains('dollar')) {
      return 'USD';
    }
    if (value == 'ils' || value.contains('شيكل') || value.contains('shekel')) {
      return 'ILS';
    }
    return currency.toUpperCase();
  }

// ✅ دالة معدلة تقبل status
  Future<List<BidModel>> getProviderBids({
    int? tenderId,
    String? status,
    int page = 1,
    int perPage = 10,
  }) async {
    try {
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
        return bidsData.map((json) => BidModel.fromJson(json)).toList();
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  Future<void> updateBidStatus(int bidId, bool isSelected) async {
    try {
      await _apiClient.put(
        ApiEndpoints.bidDetails(bidId),
        data: {'is_selected': isSelected},
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getBidStats() async {
    try {
      final bids = await getProviderBids();

      final total = bids.length;
      final pending = bids.where((b) => b.isPending).length;
      final accepted = bids.where((b) => b.isAccepted).length;
      final totalAmount =
          bids.fold(0.0, (sum, bid) => sum + bid.financialAmount);

      final stats = {
        'total': total,
        'pending': pending,
        'accepted': accepted,
        'totalAmount': totalAmount,
      };

      return stats;
    } catch (e) {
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
        return bidsData.map((json) => BidModel.fromJson(json)).toList();
      }

      return [];
    } catch (e) {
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
        return bidsData.map((json) => BidModel.fromJson(json)).toList();
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  Future<List<BidModel>> getTenderBidsForCompany(int tenderId) async {
    try {
      final response = await _apiClient.get(
        ApiEndpoints.tenderBids(tenderId),
      );

      final data = response.data;

      if (data['success'] == true && data['data'] != null) {
        final bidsData = data['data'] as List<dynamic>? ?? [];
        return bidsData.map((json) => BidModel.fromJson(json)).toList();
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>> selectWinningBid(int tenderId, int bidId) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.selectBid(tenderId, bidId),
      );

      final data = response.data;

      if (data['success'] == true) {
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
      rethrow;
    }
  }

  Future<Map<String, dynamic>> selectWinningBidWithNotification(
    int tenderId,
    int bidId,
    String tenderTitle,
    String companyName,
    double winningAmount,
  ) async {
    try {
      // 1. اختيار العرض الفائز
      final result = await selectWinningBid(tenderId, bidId);

      if (result['success'] == true) {
        // 2. الحصول على معلومات المزود من العرض
        final bidDetails = await getBidDetails(bidId);
        final providerUserId = bidDetails.userId;

        // 3. إرسال إشعار الفوز للمزود
        final notificationService = NotificationService();
        await notificationService.sendBidWonNotificationV2(
          tenderId: tenderId,
          bidId: bidId,
          tenderTitle: tenderTitle,
          companyName: companyName,
          providerUserId: providerUserId,
          winningAmount: winningAmount,
        );

        return {
          'success': true,
          'message': 'تم اختيار العرض الفائز وإرسال الإشعار بنجاح',
          'data': result['data'],
        };
      }

      return result;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getCompanyBidStats() async {
    try {
      final bids = await getCompanyBids();

      final total = bids.length;
      final pending = bids.where((b) => b.isPending).length;
      final accepted = bids.where((b) => b.isAccepted).length;
      final rejected = bids.where((b) => b.isRejected).length;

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

      return stats;
    } catch (e) {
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

  // دالة مساعدة لإنشاء BidModel يدوياً
  BidModel createBidModel({
    required int id,
    required int tenderId,
    required int userId,
    required double financialAmount,
    required int durationDays,
    String proposal = '',
    String technicalProposal = '',
    String notes = '',
    String status = 'pending',
    required DateTime createdAt,
    required DateTime updatedAt,
    User? user,
    TenderModel? tender,
    bool isSelected = false,
    bool isWinning = false,
  }) {
    return BidModel(
      id: id,
      tenderId: tenderId,
      userId: userId,
      financialAmount: financialAmount,
      durationDays: durationDays,
      proposal: proposal,
      technicalProposal: technicalProposal,
      notes: notes,
      status: status,
      createdAt: createdAt,
      updatedAt: updatedAt,
      user: user,
      tender: tender,
      isSelected: isSelected,
      isWinning: isWinning,
    );
  }

  // ✅ الحصول على عرض المستخدم (المورد) لمناقصة محددة
  Future<BidModel?> getProviderBidForTender(int tenderId) async {
    try {
      final userId = await _storage.getUserId();
      if (userId == null) return null;

      final endpoint = ApiEndpoints.getProviderBidForTender(
          tenderId, int.parse(userId.toString()));
      final response = await _apiClient.get(endpoint);

      if (response.data['success'] == true && response.data['data'] != null) {
        return BidModel.fromJson(response.data['data'] as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // ✅ حذف عرض
  Future<void> deleteBid(int bidId) async {
    try {
      final endpoint = ApiEndpoints.deleteBid(bidId);
      final response = await _apiClient.delete(endpoint);

      if (response.data['success'] != true) {
        throw Exception(response.data['message'] ?? 'فشل حذف العرض');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<BidModel> updateBid({
    required int bidId,
    required double financialAmount,
    required int durationDays,
    required String technicalProposal,
    String? notes,
    String? currency,
  }) async {
    try {
      // ✅ تغيير من patch إلى put
      final response = await _apiClient.put(
        ApiEndpoints.bidDetails(bidId), // هذا سيكون '/api/bids/$bidId'
        data: {
          'financial_amount': financialAmount,
          'duration_days': durationDays,
          'technical_proposal': technicalProposal,
          'notes': notes ?? '',
          if (currency != null) 'currency': _normalizeCurrency(currency),
        },
      );

      if (response.data['success'] == true && response.data['data'] != null) {
        return BidModel.fromJson(response.data['data'] as Map<String, dynamic>);
      }

      throw Exception(response.data['message'] ?? 'فشل تعديل العرض');
    } catch (e) {
      rethrow;
    }
  }

// ✅ دالة لجلب تفاصيل العرض للشركات (من خلال المناقصة)
  Future<BidModel> getBidDetailsForCompany(int bidId) async {
    try {
      // 1. جلب كل مناقصات الشركة
      final tenderService = TenderService();
      final companyTenders = await tenderService.getMyTenders();

      // 2. لكل مناقصة، نجلب عروضها
      List<BidModel> allBids = [];

      for (var tender in companyTenders) {
        try {
          // ✅ استخدام الـ route الصحيح: /api/tenders/{id}/bids
          final response =
              await _apiClient.get('/api/tenders/${tender.id}/bids');
          final data = response.data;

          if (data['success'] == true && data['data'] != null) {
            final bidsData = data['data'] as List<dynamic>? ?? [];
            final tenderBids =
                bidsData.map((json) => BidModel.fromJson(json)).toList();
            allBids.addAll(tenderBids);
          }
        } catch (e) {
          // Best-effort: failure is intentionally ignored here.
        }
      }

      // 3. البحث عن العرض المطلوب
      if (allBids.isEmpty) {
        throw Exception('لا توجد عروض في مناقصاتك');
      }

      final bid = allBids.firstWhere(
        (b) => b.id == bidId,
        orElse: () => throw Exception('العرض غير موجود في مناقصاتك'),
      );

      // 4. جلب تفاصيل إضافية إذا لزم الأمر
      if (bid.tender == null) {
        // إضافة معلومات المناقصة
        final tender = await tenderService.getTenderDetails(bid.tenderId);
        return bid.copyWith(tender: tender);
      }

      return bid;
    } catch (e) {
      throw Exception(
          'تعذر جلب تفاصيل العرض: ${e.toString().replaceAll('Exception: ', '')}');
    }
  }

  Future<BidModel> getBidDetails(int bidId) async {
    try {
      // التحقق من نوع المستخدم
      final userType = await _storage.getUserType();

      // إذا كان المستخدم شركة، استخدم الدالة الخاصة بالشركات
      if (userType == 'company') {
        return await getBidDetailsForCompany(bidId);
      }

      // للمزودين، استخدم API العرض المباشر
      final response = await _apiClient.get(ApiEndpoints.bidDetails(bidId));
      final data = response.data;

      if (data['success'] == true && data['data'] != null) {
        return BidModel.fromJson(data['data']);
      }

      throw Exception('لم يتم العثور على العرض');
    } catch (e) {
      // معالجة خاصة لحالة 403
      if (e is DioException && e.response?.statusCode == 403) {
        throw Exception('لا يمكنك مشاهدة هذا العرض لأنك لست مزود خدمة');
      }

      throw Exception('تعذر جلب تفاصيل العرض');
    }
  }
}
