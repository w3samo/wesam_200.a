import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:tenders_platform/core/api/api_client.dart';
import 'package:tenders_platform/core/api/api_endpoints.dart';
import 'package:tenders_platform/shared/models/tender_model.dart';
import 'package:tenders_platform/shared/models/bid_model.dart';
import '../constants/app_constants.dart';
import 'bid_service.dart';
import 'package:http_parser/http_parser.dart';
import 'dart:typed_data' as typed_data;
import 'package:flutter/foundation.dart';

class TenderService {
  final ApiClient _apiClient = ApiClient();

  // ----------------- جلب كل المناقصات -----------------
  Future<List<TenderModel>> getAllTenders({
    int? categoryId,
    String? location,
    double? minBudget,
    double? maxBudget,
    String? status,
    int page = 1,
    int perPage = 10,
  }) async {
    final query = {
      'page': page,
      'per_page': perPage,
      if (categoryId != null) 'category_id': categoryId,
      if (location != null && location.isNotEmpty) 'location': location,
      if (minBudget != null) 'min_budget': minBudget,
      if (maxBudget != null) 'max_budget': maxBudget,
      if (status != null && status.isNotEmpty) 'status': status,
    };

    final response = await _apiClient.get(
      ApiEndpoints.tenders,
      queryParameters: query,
    );

    if (response.data?['success'] == true &&
        response.data?['data']?['data'] is List) {
      final list = response.data['data']['data'] as List<dynamic>;
      return list.map((e) => TenderModel.fromJson(_asMap(e))).toList();
    }

    return [];
  }

  // ----------------- تفاصيل المناقصة -----------------
  Future<TenderModel> getTenderDetails(int tenderId) async {
    final response = await _apiClient.get(ApiEndpoints.tenderDetails(tenderId));

    if (response.data?['success'] == true && response.data?['data'] != null) {
      final json = _asMap(response.data['data']);
      _fixNumericFields(json);
      return TenderModel.fromJson(json);
    }

    throw Exception('لم يتم العثور على المناقصة');
  }

  // دالة مساعدة لإصلاح الحقول الرقمية
  Map<String, dynamic> _fixNumericFields(Map<String, dynamic> data) {
    final Map<String, dynamic> fixedData = {};

    data.forEach((key, value) {
      if (value is String) {
        // محاولة تحويل الأرقام النصية
        if (key.contains('id') || key.contains('Id') || key.contains('ID')) {
          final intValue = int.tryParse(value);
          fixedData[key] = intValue ?? value;
        } else if (key.contains('budget') ||
            key.contains('price') ||
            key.contains('amount') ||
            key.contains('cost')) {
          final doubleValue = double.tryParse(value);
          fixedData[key] = doubleValue ?? value;
        } else if (value.toLowerCase() == 'null') {
          fixedData[key] = null;
        } else if (value.toLowerCase() == 'true' ||
            value.toLowerCase() == 'false') {
          fixedData[key] = value.toLowerCase() == 'true';
        } else {
          fixedData[key] = value;
        }
      } else if (value is num) {
        // تحويل num إلى النوع المناسب
        if (key.contains('id') || key.contains('Id') || key.contains('ID')) {
          fixedData[key] = value.toInt();
        } else if (key.contains('budget') ||
            key.contains('price') ||
            key.contains('amount') ||
            key.contains('cost')) {
          fixedData[key] = value.toDouble();
        } else {
          fixedData[key] = value;
        }
      } else {
        fixedData[key] = value;
      }
    });

    return fixedData;
  }

  // دالة مساعدة لحفظ الملف محلياً
  Future<Map<String, dynamic>> _saveFileLocally(
    typed_data.Uint8List bytes,
    String fileName,
  ) async {
    try {
      // الحصول على directory للتخزين
      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/$fileName';

      // كتابة الملف
      final file = File(filePath);
      await file.writeAsBytes(bytes);

      return {
        'success': true,
        'path': filePath,
        'size': bytes.length,
      };
    } catch (e) {
      rethrow;
    }
  }

  // ----------------- عدد العروض -----------------
  Future<int> getTenderBidsCount(int tenderId) async {
    try {
      final response = await _apiClient.get(
        '${ApiEndpoints.tenderDetails(tenderId)}/bids-count',
      );

      final data = response.data;
      if (data?['success'] == true) {
        return _safeInt(data['data']?['count'] ?? data['count']);
      }
    } catch (_) {}

    // fallback
    final bids = await getTenderBids(tenderId);
    return bids.length;
  }

  // ----------------- جلب العروض -----------------
  Future<List<BidModel>> getTenderBids(int tenderId) async {
    final response = await _apiClient.get(
      '${ApiEndpoints.tenderDetails(tenderId)}/bids',
    );

    if (response.data?['success'] == true && response.data?['data'] is List) {
      return (response.data['data'] as List)
          .map((e) => BidModel.fromJson(_asMap(e)))
          .toList();
    }

    return [];
  }

  // ----------------- مناقصاتي -----------------
  Future<List<TenderModel>> getMyTenders() async {
    final response = await _apiClient.get(ApiEndpoints.myTenders);

    if (response.data?['success'] == true) {
      final data = response.data?['data'];
      final list = data is List ? data : data?['data'];

      if (list is List) {
        return list.map((e) => TenderModel.fromJson(_asMap(e))).toList();
      }
    }

    return [];
  }

  // ----------------- إنشاء / تحديث -----------------
  Future<TenderModel> createTender(Map<String, dynamic> tenderData) async {
    final response =
        await _apiClient.post(ApiEndpoints.tenders, data: tenderData);

    if (response.data?['success'] == true) {
      return TenderModel.fromJson(_asMap(response.data['data']));
    }

    throw Exception('فشل في إنشاء المناقصة');
  }

  Future<TenderModel> updateTender(
      int tenderId, Map<String, dynamic> tenderData) async {
    final response = await _apiClient.put(
      ApiEndpoints.tenderDetails(tenderId),
      data: tenderData,
    );

    if (response.data?['success'] == true) {
      return TenderModel.fromJson(_asMap(response.data['data']));
    }

    throw Exception('فشل في تحديث المناقصة');
  }

  // ----------------- رفع مرفق -----------------
  Future<Map<String, dynamic>> uploadTenderAttachment(
      int tenderId,
      String fileName,
      List<int>? fileBytes,
      String? filePath,
      String? description) async {
    try {
      FormData formData;

      if (fileBytes != null) {
        formData = FormData.fromMap({
          'attachment': MultipartFile.fromBytes(
            fileBytes,
            filename: fileName,
            contentType: MediaType('application', 'octet-stream'),
          ),
          'description': description ?? '',
        });
      } else if (filePath != null) {
        formData = FormData.fromMap({
          'attachment': await MultipartFile.fromFile(
            filePath,
            filename: fileName,
            contentType: MediaType('application', 'octet-stream'),
          ),
          'description': description ?? '',
        });
      } else {
        return {'success': false, 'message': 'لا يوجد ملف'};
      }

      final response = await _apiClient.post(
        '/api/tenders/$tenderId/attachments',
        data: formData,
      );

      return response.data as Map<String, dynamic>;
    } catch (e) {
      return {
        'success': false,
        'message': 'فشل في رفع المرفق',
        'error': e.toString()
      };
    }
  }

  // ----------------- تنزيل المرفق -----------------
  Future<Map<String, dynamic>> downloadTenderAttachment(
      int attachmentId, String fileName) async {
    try {
      final Uint8List bytes = await _apiClient.downloadFile(
        '/api/tenders/attachments/$attachmentId/download',
      );

      if (bytes.isEmpty) {
        return {'success': false, 'message': 'الملف فارغ أو لم يتم التنزيل'};
      }

      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/$fileName';
      final file = File(filePath);
      await file.writeAsBytes(bytes, flush: true);

      return {
        'success': true,
        'file_path': filePath,
        'file_name': fileName,
        'size': bytes.length,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'فشل في تنزيل الملف',
        'error': e.toString()
      };
    }
  }

  // ----------------- مرفقات المناقصة -----------------
  Future<List<dynamic>> getTenderAttachments(int tenderId) async {
    final response =
        await _apiClient.get(ApiEndpoints.tenderAttachments(tenderId));

    if (response.data?['success'] == true && response.data?['data'] is List) {
      return response.data['data'] as List<dynamic>;
    }

    return [];
  }

  // ----------------- معلومات طالب الخدمة -----------------
  Future<Map<String, dynamic>> getTenderCompanyInfo(int tenderId) async {
    final response = await _apiClient.get(
      '${ApiEndpoints.tenderDetails(tenderId)}/company-info',
    );

    if (response.data?['success'] == true) {
      return response.data['data'] as Map<String, dynamic>? ?? {};
    }

    return {};
  }

  // ----------------- منح المناقصة -----------------
  Future<void> awardTenderWithNotification(
    int tenderId,
    int bidId,
    String companyName,
  ) async {
    final tender = await getTenderDetails(tenderId);
    final bidService = BidService();
    final bid = await bidService.getBidDetails(bidId);

    await bidService.selectWinningBidWithNotification(
      tenderId,
      bidId,
      tender.title,
      companyName,
      bid.financialAmount,
    );
  }

  // ================= أدوات مساعدة =================
  Map<String, dynamic> _asMap(dynamic json) {
    if (json is Map<String, dynamic>) return json;
    if (json is String) return jsonDecode(json);
    return {};
  }

  int _safeInt(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is num) return value.toInt();
    return 0;
  }

  // دالة لعرض الملف
  Future<Map<String, dynamic>> viewAttachment(
    int attachmentId,
    String fileName,
  ) async {
    try {
      // 🔥 التعديل: إضافة /download في النهاية
      final apiPath = '/api/tenders/attachments/$attachmentId/download';

      // على Web، نعيد الرابط مباشرة للعرض
      if (kIsWeb) {
        final url = '${AppConstants.baseUrl}$apiPath';

        // 🔥 اختبر الرابط أولاً
        try {
          final response = await _apiClient.dio.head(url);
          if (response.statusCode == 200) {
            return {
              'success': true,
              'message': 'جاهز للعرض',
              'url': url,
              'is_web': true,
            };
          }
        } catch (e) {
          // 🔥 جرب رابط الـ storage مباشرة
          return _tryStorageLink(attachmentId, fileName);
        }
      }

      // على Mobile، ننزله أولاً ثم نعرضه
      try {
        final typed_data.Uint8List bytes =
            await _apiClient.downloadFile(apiPath);

        final result = await _saveFileLocally(bytes, fileName);
        return {
          'success': true,
          'message': 'تم تحميل الملف للعرض',
          'file_path': result['path'],
          'file_name': fileName,
          'size': bytes.length,
          'is_web': false,
        };
      } catch (e) {
        // 🔥 إذا فشل الـ API، جرب الـ storage
        return _tryStorageLink(attachmentId, fileName);
      }
    } on DioException catch (e) {
      // 🔥 جرب الـ storage كبديل
      final storageResult = await _tryStorageLink(attachmentId, fileName);
      if (storageResult['success'] == true) {
        return storageResult;
      }

      return {
        'success': false,
        'message': 'تعذر عرض المرفق: ${e.message}',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'حدث خطأ غير متوقع في العرض',
      };
    }
  }

  Future<Map<String, dynamic>> viewAttachmentDirect(
      int attachmentId, String fileName) async {
    return await viewAttachment(attachmentId, fileName);
  }

  // 🔥 دالة مساعدة لجرب رابط الـ storage
  Future<Map<String, dynamic>> _tryStorageLink(
    int attachmentId,
    String fileName,
  ) async {
    try {
      // بناء رابط الـ storage الافتراضي
      final storageUrl =
          '${AppConstants.baseUrl}/storage/tender_attachments/$attachmentId';

      if (kIsWeb) {
        return {
          'success': true,
          'message': 'جاهز للعرض من الـ storage',
          'url': storageUrl,
          'is_web': true,
          'is_storage_link': true,
        };
      }

      // للموبايل، حاول تحميل من الـ storage
      final bytes = await _apiClient.downloadFileFromUrl(storageUrl);
      final result = await _saveFileLocally(bytes, fileName);

      return {
        'success': true,
        'message': 'تم التحميل من الـ storage',
        'file_path': result['path'],
        'file_name': fileName,
        'size': bytes.length,
        'is_web': false,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'تعذر العثور على الملف في أي مكان',
      };
    }
  }

  // ==================== دوال رحلة الدفع ====================

  Future<List<Map<String, dynamic>>> getTenderHistory(int tenderId) async {
    try {
      final response = await _apiClient.get('/api/tenders/$tenderId/history');
      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true && data['data'] != null) {
        return List<Map<String, dynamic>>.from(data['data'] as List);
      }

      return [];
    } catch (e) {
      return [];
    }
  }

// اختيار الفائز وتحديث الحالة إلى payment_pending
  Future<Map<String, dynamic>> selectWinningBid(int tenderId, int bidId) async {
    try {
      final response = await _apiClient.post(
        '/api/tenders/$tenderId/select-bid/$bidId',
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true) {
        return data;
      }

      throw Exception(data['message'] ?? 'فشل في اختيار الفائز');
    } catch (e) {
      rethrow;
    }
  }

// رفع إيصال الدفع وتحديث الحالة إلى under_review
  Future<Map<String, dynamic>> uploadPaymentProof({
    required int tenderId,
    required dynamic receiptImage, // يمكن أن يكون File أو Uint8List
    required String bankReference,
    String notes = '',
    String? fileName,
  }) async {
    try {
      final formData = FormData.fromMap({
        'bank_reference': bankReference,
        'notes': notes,
      });

      // التعامل مع الملف بناءً على المنصة
      if (receiptImage is File) {
        // للموبايل
        formData.files.add(MapEntry(
          'receipt_image',
          await MultipartFile.fromFile(
            receiptImage.path,
            filename: fileName ??
                'receipt_${DateTime.now().millisecondsSinceEpoch}.jpg',
          ),
        ));
      } else if (receiptImage is Uint8List) {
        // للويب
        formData.files.add(MapEntry(
          'receipt_image',
          MultipartFile.fromBytes(
            receiptImage,
            filename: fileName ??
                'receipt_${DateTime.now().millisecondsSinceEpoch}.jpg',
          ),
        ));
      } else {
        throw Exception('نوع الملف غير مدعوم');
      }

      final response = await _apiClient.post(
        '/api/tenders/$tenderId/upload-proof',
        data: formData,
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true) {
        return data;
      }

      throw Exception(data['message'] ?? 'فشل في رفع الإيصال');
    } catch (e) {
      rethrow;
    }
  }

// بدء تنفيذ المناقصة بعد تأكيد الدفع
  Future<Map<String, dynamic>> startExecution(int tenderId) async {
    try {
      final response = await _apiClient.post(
        '/api/company/tenders/$tenderId/start-execution',
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true) {
        return data;
      }

      throw Exception(data['message'] ?? 'فشل في بدء التنفيذ');
    } catch (e) {
      rethrow;
    }
  }

// الحصول على حالة الدفع للمناقصة
  Future<Map<String, dynamic>> getTenderPaymentStatus(int tenderId) async {
    try {
      final response =
          await _apiClient.get('/api/tenders/$tenderId/payment-status');
      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true) {
        return {
          'has_payment': true,
          'status': data['data']?['status'] ?? 'none',
          'transaction': data['data']?['transaction'],
          'tender': data['data']?['tender'],
        };
      }

      return {
        'has_payment': false,
        'status': 'none',
        'message': data['message'] ?? 'لا توجد معلومات دفع',
      };
    } catch (e) {
      return {
        'has_payment': false,
        'status': 'error',
        'message': 'تعذر جلب معلومات الدفع',
      };
    }
  }

// الحصول على تفاصيل المعاملة المالية للمناقصة
  Future<Map<String, dynamic>> getTenderTransaction(int tenderId) async {
    try {
      final response =
          await _apiClient.get('/api/tenders/$tenderId/transaction');
      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true && data['data'] != null) {
        return data['data'] as Map<String, dynamic>;
      }

      return {};
    } catch (e) {
      return {};
    }
  }

// إغلاق المناقصة بعد اكتمال التنفيذ
  Future<Map<String, dynamic>> closeTender({
    required int tenderId,
    required String completionNotes,
    int rating = 5,
  }) async {
    try {
      final response = await _apiClient.post(
        '/api/tenders/$tenderId/close',
        data: {
          'completion_notes': completionNotes,
          'rating': rating,
        },
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true) {
        return data;
      }

      throw Exception(data['message'] ?? 'فشل في إغلاق المناقصة');
    } catch (e) {
      rethrow;
    }
  }

// ----------------- إكمال المناقصة بعد التنفيذ -----------------
  Future<Map<String, dynamic>> closeProjectTender({
    required int tenderId,
    required String completionNotes,
    int rating = 5,
  }) async {
    try {
      final response = await _apiClient.post(
        '/api/company/tenders/$tenderId/close-project',
        data: {
          'completion_notes': completionNotes,
          'rating': rating,
        },
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true) {
        return data;
      }

      throw Exception(data['message'] ?? 'فشل في إكمال المناقصة');
    } catch (e) {
      rethrow;
    }
  }

// الحصول على سجل حالة المناقصة
  Future<List<Map<String, dynamic>>> getTenderStatusHistory(
      int tenderId) async {
    try {
      final response =
          await _apiClient.get('/api/tenders/$tenderId/status-history');
      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true && data['data'] != null) {
        return List<Map<String, dynamic>>.from(data['data'] as List);
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  // ✅ حذف مناقصة
  Future<void> deleteTender(int tenderId) async {
    try {
      final response = await _apiClient.delete(
        ApiEndpoints.tenderDetails(tenderId),
      );

      if (response.data['success'] != true) {
        throw Exception(response.data['message'] ?? 'فشل حذف المناقصة');
      }
    } catch (e) {
      rethrow;
    }
  }

  // ✅ تحديث حالة المناقصة
  Future<void> updateTenderStatus(int tenderId, String newStatus) async {
    try {
      final response = await _apiClient.patch(
        '${ApiEndpoints.tenderDetails(tenderId)}/status',
        data: {'status': newStatus},
      );

      if (response.data['success'] != true) {
        throw Exception(response.data['message'] ?? 'فشل تحديث الحالة');
      }
    } catch (e) {
      rethrow;
    }
  }
}
