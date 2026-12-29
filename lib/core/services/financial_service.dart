import 'dart:typed_data';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:tenders_platform/core/api/api_client.dart';
import 'package:tenders_platform/core/api/api_endpoints.dart';
import 'package:tenders_platform/shared/models/financial_model.dart';
import '../../shared/models/invoice_model.dart';

class FinancialService {
  final ApiClient _apiClient = ApiClient();

  // ==================== دوال رفع إثبات الدفع (محدثة بالتسلسل الجديد) ====================

  // 🔄 دالة رئيسية لرفع إيصال الدفع (تدعم File للجوال و Uint8List للويب)
  Future<Map<String, dynamic>> uploadPaymentProof({
    required int tenderId,
    required dynamic
        receiptImage, // File للموبايل أو Uint8List للويب
    String bankReference = '',
    String notes = '',
    String? fileName,
  }) async {
    try {
      final formData = FormData.fromMap({
        'bank_reference': bankReference,
        'notes': notes,
      });

      // التعامل مع الملف حسب نوعه
      if (receiptImage is File) {
        formData.files.add(MapEntry(
          'receipt_image',
          await MultipartFile.fromFile(
            receiptImage.path,
            filename: fileName ??
                'receipt_${DateTime.now().millisecondsSinceEpoch}.jpg',
          ),
        ));
      } else if (receiptImage is Uint8List) {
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

      // 🔥 استخدام endpoint الجديد
      final response = await _apiClient.post(
        ApiEndpoints.uploadPaymentProof(tenderId), // ✅ صح
        data: formData,
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true) {
        if (data['data']?['tender']?['status'] == 'under_review') {}

        return data;
      }

      throw Exception(data['message'] ?? 'فشل في رفع الإيصال');
    } catch (e) {
      rethrow;
    }
  }

  // 🔍 التحقق من صلاحية رفع الإيصال
  Future<Map<String, dynamic>> checkPaymentProofEligibility(
      int tenderId) async {
    try {
      final response = await _apiClient.get(
        '/api/company/tenders/$tenderId/payment-proof-eligibility',
      );

      final data = response.data as Map<String, dynamic>;

      return {
        'can_upload': data['success'] == true,
        'message': data['message'],
        'current_status': data['data']?['current_status'],
        'allowed_statuses': data['data']?['allowed_statuses'],
      };
    } catch (e) {
      return {
        'can_upload': false,
        'message': 'تعذر التحقق من الصلاحية',
        'current_status': 'unknown',
      };
    }
  }

  // 📜 الحصول على تاريخ رفع الإيصالات السابقة
  Future<List<Map<String, dynamic>>> getPaymentProofHistory(
      int tenderId) async {
    try {
      final response = await _apiClient.get(
        '/api/company/tenders/$tenderId/payment-proof-history',
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true && data['data'] != null) {
        return List<Map<String, dynamic>>.from(data['data'] as List);
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  // 📋 الحصول على تفاصيل الرفض في حالة payment_rejected
  Future<Map<String, dynamic>> getRejectionDetails(int tenderId) async {
    try {
      final response = await _apiClient.get(
        '/api/company/tenders/$tenderId/rejection-details',
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true && data['data'] != null) {
        return data['data'] as Map<String, dynamic>;
      }

      return {};
    } catch (e) {
      return {};
    }
  }

  // 🔍 دالة للتأكد من إمكانية بدء التنفيذ
  Future<Map<String, dynamic>> checkExecutionEligibility(int tenderId) async {
    try {
      final response = await _apiClient.get(
        '/api/company/tenders/$tenderId/execution-eligibility',
      );

      final data = response.data as Map<String, dynamic>;

      return {
        'can_start': data['success'] == true,
        'message': data['message'],
        'current_status': data['data']?['current_status'],
        'requirements': data['data']?['requirements'],
      };
    } catch (e) {
      return {
        'can_start': false,
        'message': 'تعذر التحقق من الصلاحية',
        'current_status': 'unknown',
      };
    }
  }

  // 🌐 دالة خاصة للويب
  Future<Map<String, dynamic>> uploadPaymentProofWeb({
    required int tenderId,
    required Uint8List imageBytes,
    required String bankReference,
    required String notes,
    String? fileName,
  }) async {
    return await uploadPaymentProof(
      tenderId: tenderId,
      receiptImage: imageBytes,
      bankReference: bankReference,
      notes: notes,
      fileName: fileName,
    );
  }

  // 📱 دالة خاصة للجوال
  Future<Response> uploadPaymentProofMobile({
    required int tenderId,
    required File receiptImage,
    required String bankReference,
    required String notes,
  }) async {
    final result = await uploadPaymentProof(
      tenderId: tenderId,
      receiptImage: receiptImage,
      bankReference: bankReference,
      notes: notes,
    );

    return Response(
      requestOptions: RequestOptions(path: ''),
      data: result,
    );
  }

  // ==================== دوال رفع إثبات الدفع (القديمة - للحفاظ على التوافق) ====================

  // رفع إيصال الدفع (القديم - للحفاظ على التوافق)
  Future<Map<String, dynamic>> uploadPaymentProofLegacy({
    required int tenderId,
    required File receiptImage,
    String bankReference = '',
    String notes = '',
  }) async {
    try {
      final formData = FormData.fromMap({
        'bank_reference': bankReference,
        'notes': notes,
      });

      // إضافة ملف الصورة
      formData.files.add(MapEntry(
        'receipt_image',
        await MultipartFile.fromFile(receiptImage.path,
            filename: 'receipt_${DateTime.now().millisecondsSinceEpoch}.jpg'),
      ));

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

  // الحصول على تفاصيل معاملة
  Future<FinancialTransaction> getTransactionById(int transactionId) async {
    try {
      final response = await _apiClient.get('/api/transactions/$transactionId');
      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true && data['data'] != null) {
        return FinancialTransaction.fromJson(data['data']);
      }

      throw Exception(data['message'] ?? 'فشل في جلب المعاملة');
    } catch (e) {
      rethrow;
    }
  }

  // جلب مدفوعات المستخدم
  Future<List<Map<String, dynamic>>> getMyPayments() async {
    try {
      final response = await _apiClient.get('/api/my-payments');
      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true && data['data'] != null) {
        if (data['data'] is List) {
          return List<Map<String, dynamic>>.from(data['data'] as List);
        } else if (data['data'] is Map && data['data']['data'] is List) {
          return List<Map<String, dynamic>>.from(data['data']['data'] as List);
        }
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  // ==================== الدوال الحالية (محفوظة) ====================

  // الحصول على ملخص المالية للمزود خدمة
  Future<FinancialSummary> getProviderFinancialSummary() async {
    try {
      // محاولة الحصول من endpoint مخصص
      try {
        final response = await _apiClient.get(
          '/api/provider/financial-summary',
        );

        final data = response.data as Map<String, dynamic>;

        if (data['success'] == true && data['data'] != null) {
          return FinancialSummary.fromJson(data['data']);
        } else {}
      } catch (e) {
        // Best-effort: failure is intentionally ignored here.
      }

      // الطريقة البديلة: حساب من المعاملات
      final calculatedSummary = await _calculateFinancialSummary();

      return calculatedSummary;
    } catch (e) {
      return _getDefaultSummary();
    }
  }

  // حساب الملصف من المعاملات
  Future<FinancialSummary> _calculateFinancialSummary() async {
    try {
      final transactions = await getFinancialTransactions();

      if (transactions.isEmpty) {
        return _getDefaultSummary();
      }

      // استخدام الدالة الجديدة التي تحسب عمولتك أنت فقط
      final summary = FinancialSummary.fromTransactions(transactions);

      return summary;
    } catch (e) {
      return _getDefaultSummary();
    }
  }

  FinancialSummary _getDefaultSummary() {
    return FinancialSummary(
      totalEarnings: 0,
      totalWithdrawals: 0,
      pendingAmount: 0,
      availableBalance: 0,
      commissionPaid: 0,
      transactionsCount: 0,
      pendingTransactions: 0,
      completedTransactions: 0,
    );
  }

  // الحصول على المعاملات المالية
  Future<List<FinancialTransaction>> getFinancialTransactions({
    int page = 1,
    int perPage = 20,
    String? type,
    String? status,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final Map<String, dynamic> query = {
        'page': page,
        'per_page': perPage,
        if (type != null && type.isNotEmpty) 'type': type,
        if (status != null && status.isNotEmpty) 'status': status,
        if (startDate != null && startDate.isNotEmpty) 'start_date': startDate,
        if (endDate != null && endDate.isNotEmpty) 'end_date': endDate,
      };

      final response = await _apiClient.get(
        ApiEndpoints.myPayments,
        queryParameters: query,
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true) {
        List<dynamic> transactionsData;

        if (data['data'] is Map && data['data']['data'] != null) {
          transactionsData = data['data']['data'] as List<dynamic>;
        } else if (data['data'] is List) {
          transactionsData = data['data'] as List<dynamic>;
        } else {
          transactionsData = [];
        }

        final List<FinancialTransaction> transactions = [];
        for (var json in transactionsData) {
          try {
            if (json is Map<String, dynamic>) {
              final transaction = FinancialTransaction.fromJson(json);
              transactions.add(transaction);
            }
          } catch (e) {
            // Best-effort: failure is intentionally ignored here.
          }
        }

        return transactions;
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  // تحميل إيصال
  Future<Uint8List> downloadReceipt(int transactionId) async {
    try {
      // المحاولة 1: endpoint مزود الخدمة
      try {
        final bytes = await _apiClient.downloadFile(
          '/api/provider/transactions/$transactionId/receipt',
        );
        return bytes;
      } catch (e) {
        // Best-effort: failure is intentionally ignored here.
      }

      // المحاولة 2: endpoint العام
      try {
        final bytes = await _apiClient.downloadFile(
          '/api/transactions/$transactionId/receipt',
        );
        return bytes;
      } catch (e) {
        // Best-effort: failure is intentionally ignored here.
      }

      throw Exception('فشل في تحميل الإيصال');
    } catch (e) {
      rethrow;
    }
  }

  // طلب سحب رصيد
  Future<bool> requestWithdrawal(double amount, String bankAccount) async {
    try {
      final response = await _apiClient.post(
        '/api/provider/withdraw-request',
        data: {
          'amount': amount,
          'bank_account': bankAccount,
          'notes': 'طلب سحب رصيد من التطبيق',
        },
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true) {
        return true;
      }

      throw Exception(data['message'] ?? 'فشل في طلب السحب');
    } catch (e) {
      rethrow;
    }
  }

  // الحصول على الفواتير
  Future<List<Map<String, dynamic>>> getMyInvoices() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.myInvoices);
      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true && data['data'] != null) {
        List<dynamic> invoicesData;

        if (data['data'] is Map && data['data']['data'] != null) {
          invoicesData = data['data']['data'] as List<dynamic>;
        } else if (data['data'] is List) {
          invoicesData = data['data'] as List<dynamic>;
        } else {
          invoicesData = [];
        }

        return invoicesData
            .map((invoice) => Map<String, dynamic>.from(invoice))
            .toList();
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  // الحصول على تفاصيل فاتورة
  Future<Map<String, dynamic>> getInvoiceDetails(int invoiceId) async {
    try {
      final response = await _apiClient.get(
        ApiEndpoints.invoiceDetails(invoiceId),
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true && data['data'] != null) {
        return Map<String, dynamic>.from(data['data']);
      }

      throw Exception('فشل في جلب تفاصيل الفاتورة');
    } catch (e) {
      rethrow;
    }
  }

  // الحصول على جميع المعاملات مع فلترة
  Future<List<FinancialTransaction>> getAllFinancialTransactions({
    int page = 1,
    int perPage = 20,
    String? type,
    String? status,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    try {
      // بناء URL مع الفلاتر
      String url = '/api/financial-transactions?page=$page&per_page=$perPage';

      if (type != null && type != 'all') {
        url += '&type=$type';
      }

      if (status != null && status != 'all') {
        url += '&status=$status';
      }

      if (fromDate != null) {
        url += '&from_date=${DateFormat('yyyy-MM-dd').format(fromDate)}';
      }

      if (toDate != null) {
        url += '&to_date=${DateFormat('yyyy-MM-dd').format(toDate)}';
      }

      final response = await _apiClient.get(url);
      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true && data['data'] is List) {
        final List<dynamic> jsonList = data['data'] as List<dynamic>;
        final List<FinancialTransaction> transactions = [];

        for (var json in jsonList) {
          try {
            if (json is Map<String, dynamic>) {
              transactions.add(FinancialTransaction.fromJson(json));
            }
          } catch (e) {
            // Best-effort: failure is intentionally ignored here.
          }
        }

        return transactions;
      }

      return [];
    } catch (e) {
      rethrow;
    }
  }

  // الحصول على جميع الفواتير
  Future<List<Invoice>> getInvoices({
    int page = 1,
    int perPage = 20,
    String? status,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    try {
      String url = '/api/my-invoices?page=$page&per_page=$perPage';

      if (status != null && status != 'all') {
        url += '&status=$status';
      }

      if (fromDate != null) {
        url += '&from_date=${DateFormat('yyyy-MM-dd').format(fromDate)}';
      }

      if (toDate != null) {
        url += '&to_date=${DateFormat('yyyy-MM-dd').format(toDate)}';
      }

      final response = await _apiClient.get(url);
      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true && data['data'] is List) {
        return (data['data'] as List)
            .map((json) => Invoice.fromJson(json))
            .toList();
      }

      return [];
    } catch (e) {
      rethrow;
    }
  }

  // الحصول على المعاملات (تحاول endpoint الجديد ثم القديم)
  Future<List<FinancialTransaction>> getTransactionsUniversal({
    int page = 1,
    int perPage = 20,
    String? type,
    String? status,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    try {
      // المحاولة 1: endpoint الجديد
      try {
        final transactions = await getAllFinancialTransactions(
          page: page,
          perPage: perPage,
          type: type,
          status: status,
          fromDate: fromDate,
          toDate: toDate,
        );

        if (transactions.isNotEmpty) {
          return transactions;
        }
      } catch (e) {
        // Best-effort: failure is intentionally ignored here.
      }

      // المحاولة 2: endpoint القديم
      final transactions = await getFinancialTransactions(
        page: page,
        perPage: perPage,
        type: type,
        status: status,
        startDate:
            fromDate != null ? DateFormat('yyyy-MM-dd').format(fromDate) : null,
        endDate:
            toDate != null ? DateFormat('yyyy-MM-dd').format(toDate) : null,
      );

      return transactions;
    } catch (e) {
      return [];
    }
  }

  // الحصول على تفاصيل معاملة
  Future<FinancialTransaction> getTransactionDetails(int transactionId) async {
    try {
      // المحاولة 1: endpoint مزود الخدمة
      try {
        final response1 = await _apiClient.get(
          '/api/provider/transactions/$transactionId',
        );

        final data1 = response1.data as Map<String, dynamic>;

        if (data1['success'] == true && data1['data'] != null) {
          return FinancialTransaction.fromJson(data1['data']);
        }
      } catch (e) {
        // Best-effort: failure is intentionally ignored here.
      }

      // المحاولة 2: endpoint العام
      try {
        final response2 = await _apiClient.get(
          '/api/transactions/$transactionId',
        );

        final data2 = response2.data as Map<String, dynamic>;

        if (data2['success'] == true && data2['data'] != null) {
          return FinancialTransaction.fromJson(data2['data']);
        }
      } catch (e) {
        // Best-effort: failure is intentionally ignored here.
      }

      // المحاولة 3: البحث في قائمة المعاملات
      try {
        final allTransactions =
            await getTransactionsUniversal(page: 1, perPage: 100);
        final transaction = allTransactions.firstWhere(
          (t) => t.id == transactionId,
        );
        return transaction;
      } catch (e) {
        // Best-effort: failure is intentionally ignored here.
      }

      throw Exception(
          'لم يتم العثور على المعاملة في أي endpoint');
    } catch (e) {
      rethrow;
    }
  }

  // تحميل الفاتورة كـ PDF
  Future<Uint8List> downloadInvoice(int invoiceId) async {
    try {
      final bytes =
          await _apiClient.downloadFile('/api/invoices/$invoiceId/download');
      return bytes;
    } catch (e) {
      rethrow;
    }
  }

  // الحصول على إحصائيات الفواتير
  Future<Map<String, dynamic>> getInvoiceStats() async {
    try {
      final response = await _apiClient.get('/api/my-invoices/stats');
      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true) {
        return data['data'] ?? {};
      }

      return {};
    } catch (e) {
      return {};
    }
  }

  // الحصول على الرصيد الحالي مباشرة
  Future<double> getCurrentBalance() async {
    try {
      // محاولة من endpoint مخصص
      try {
        final response = await _apiClient.get(
          '/api/provider/current-balance',
        );

        final data = response.data as Map<String, dynamic>;

        if (data['success'] == true && data['data'] != null) {
          final balance = double.tryParse(data['data'].toString()) ?? 0.0;
          return balance;
        }
      } catch (e) {
        // Best-effort: failure is intentionally ignored here.
      }

      // الطريقة البديلة: حساب من الملخص
      final summary = await getProviderFinancialSummary();
      return summary.availableBalance;
    } catch (e) {
      return 0.0;
    }
  }

  // تحديث الرصيد بعد فوز بمناقصة
  Future<bool> updateBalanceAfterTenderWin(int tenderId, double amount) async {
    try {
      final response = await _apiClient.post(
        '/api/provider/update-balance',
        data: {
          'tender_id': tenderId,
          'amount': amount,
          'type': 'tender_win',
        },
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true) {
        return true;
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  // جلب الرصيد الحقيقي للمزود خدمة
  Future<Map<String, dynamic>> getProviderBalance() async {
    try {
      final response = await _apiClient.get(
        '/api/provider/balance',
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true && data['data'] != null) {
        return data['data'] as Map<String, dynamic>;
      }

      return {};
    } catch (e) {
      return {};
    }
  }

  // جلب ملخص المالية للمزود خدمة
  Future<Map<String, dynamic>> getProviderFinancialSummaryNew() async {
    try {
      final response = await _apiClient.get(
        '/api/provider/financial-summary',
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true && data['data'] != null) {
        return data['data'] as Map<String, dynamic>;
      }

      return {};
    } catch (e) {
      return {};
    }
  }

  // الحصول على تفاصيل معاملة للمزود خدمة
  Future<Map<String, dynamic>> getProviderTransactionDetails(
      int transactionId) async {
    try {
      final response = await _apiClient.get(
        '/api/provider/transactions/$transactionId',
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true && data['data'] != null) {
        return data['data'] as Map<String, dynamic>;
      }

      throw Exception(data['message'] ?? 'فشل في جلب المعاملة');
    } catch (e) {
      rethrow;
    }
  }
}
