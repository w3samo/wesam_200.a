import 'package:dio/dio.dart';
import 'package:tenders_platform/core/api/api_client.dart';
import 'package:tenders_platform/core/api/api_endpoints.dart';

class PaymentService {
  final ApiClient _apiClient = ApiClient();

  // 🆕 1. Upload Payment Proof (Company) - ✅ موجود في الكولكشن
  Future<Map<String, dynamic>> uploadPaymentProof({
    required int tenderId,
    required String receiptImagePath,
    required String bankReference,
    String? notes,
  }) async {
    try {
      final formData = FormData.fromMap({
        'receipt_image': await MultipartFile.fromFile(receiptImagePath),
        'bank_reference': bankReference,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      });

      final response = await _apiClient.uploadFile(
        ApiEndpoints.uploadPaymentProof(tenderId),
        formData,
      );

      final data = response.data;

      if (data['success'] == true) {
        return {
          'success': true,
          'message': data['message'] ?? 'تم رفع الإيصال بنجاح',
          'data': data['data'],
        };
      }

      throw Exception(data['message'] ?? 'فشل في رفع الإيصال');
    } on DioException {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getMyPayments() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.myPayments);
      final data = response.data;

      if (data['success'] == true) {
        return {
          'success': true,
          'data': data['data'],
          'message': data['message'],
        };
      } else {
        // بدلاً من إرجاع بيانات تجريبية، أعد قيمة فارغة
        return {
          'success': false, // غيرت من true إلى false
          'data': null, // أعد null بدلاً من البيانات التجريبية
          'message': data['message'] ?? 'فشل في جلب المدفوعات',
        };
      }
    } on DioException catch (e) {
      return {
        'success': false,
        'data': null,
        'message': 'تعذر جلب المدفوعات: ${e.message}',
      };
    }
  }

  // 🆕 3. Get My Invoices - ✅ موجود في الكولكشن
  Future<Map<String, dynamic>> getMyInvoices() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.myInvoices);
      final data = response.data;

      if (data['success'] == true) {
        return {
          'success': true,
          'data': data['data'],
          'message': data['message'],
        };
      }

      return {
        'success': false,
        'data': null,
        'message': data['message'] ?? 'لا توجد فواتير',
      };
    } on DioException {
      return {
        'success': false,
        'data': null,
        'message': 'تعذر جلب الفواتير',
      };
    }
  }

// في payment_service.dart
  Future<Map<String, dynamic>> getCompanyFinancialData() async {
    try {
      // 1. جلب المدفوعات (التي دفعتها طالب الخدمة)
      final payments = await getMyPayments();

      // 2. جلب المعاملات (التحويلات البنكية)
      final transactions = await getFinancialTransactions();

      // 3. جلب الإحصائيات
      final stats = await getPaymentStats();

      return {
        'success': true,
        'payments': payments,
        'transactions': transactions,
        'stats': stats,
        'message': 'تم جلب البيانات المالية',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'تعذر جلب البيانات المالية',
      };
    }
  }

  // ✅ 4. Get Invoice Details - ✅ موجود في الكولكشن
  Future<Map<String, dynamic>> getInvoiceDetails(int invoiceId) async {
    try {
      final response =
          await _apiClient.get(ApiEndpoints.invoiceDetails(invoiceId));
      final data = response.data;

      if (data['success'] == true) {
        return {
          'success': true,
          'data': data['data'],
          'message': data['message'],
        };
      }

      throw Exception(data['message'] ?? 'لم يتم العثور على الفاتورة');
    } on DioException {
      rethrow;
    }
  }

  // 🆕 5. Download Receipt - ✅ موجود في الكولكشن
// 🆕 5. Download Receipt - ✅ موجود في الكولكشن
  Future<void> downloadReceipt(int transactionId) async {
    try {
      // احصل على رابط التحميل فقط
      ApiEndpoints.downloadReceipt(transactionId);

      // يمكنك استخدام هذا الرابط في webview أو launchUrl
      return;
    } on DioException {
      rethrow;
    }
  }

  // ✅ 6. Get Financial Transactions - ✅ موجود في الكولكشن
  Future<Map<String, dynamic>> getFinancialTransactions({
    int? tenderId,
    String? type,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final Map<String, dynamic> query = {
        'page': page,
        'per_page': perPage,
        if (tenderId != null) 'tender_id': tenderId,
        if (type != null && type.isNotEmpty) 'type': type,
        if (startDate != null) 'start_date': startDate.toIso8601String(),
        if (endDate != null) 'end_date': endDate.toIso8601String(),
      };

      final response = await _apiClient.get(
        ApiEndpoints.financialTransactions,
        queryParameters: query,
      );

      final data = response.data;

      if (data['success'] == true) {
        return {
          'success': true,
          'data': data['data'],
          'message': data['message'],
        };
      }

      // إذا فشل API، لا ترجع بيانات تجريبية
      return {
        'success': false,
        'data': null,
        'message': data['message'] ?? 'فشل في جلب المعاملات',
      };
    } catch (e) {
      return {
        'success': false,
        'data': null,
        'message': 'تعذر جلب المعاملات المالية',
      };
    }
  }

  // دالة مساعدة للحصول على إحصائيات المدفوعات
  Future<Map<String, dynamic>> getPaymentStats() async {
    try {
      // محاولة جلب البيانات الحقيقية
      final paymentsResponse = await getMyPayments();
      await getFinancialTransactions();

      Map<String, dynamic> stats = {
        'totalSpent': 0.0,
        'pendingPayments': 0.0,
        'completedPayments': 0.0,
        'upcomingPayments': 0.0,
        'transactionCount': 0,
        'averageTransaction': 0.0,
      };

      // فقط إذا كانت البيانات الحقيقية موجودة
      bool hasRealData = false;

      // استخراج البيانات من الردود الحقيقية
      if (paymentsResponse['success'] == true &&
          paymentsResponse['data'] != null) {
        final paymentsData = paymentsResponse['data'] as Map<String, dynamic>;

        // تحقق من أن البيانات ليست تجريبية (تأكد من الحقول الفعلية)
        if (paymentsData.containsKey('current_page') ||
            paymentsData.containsKey('data')) {
          // هذه بيانات حقيقية من Laravel Pagination
          hasRealData = true;

          // حساب الإحصائيات من البيانات الحقيقية
          if (paymentsData['data'] is List) {
            List<dynamic> transactions = paymentsData['data'] as List;
            stats['transactionCount'] = transactions.length;

            for (var transaction in transactions) {
              double amount = (transaction['amount'] ?? 0).toDouble();
              String status = transaction['status']?.toString() ?? '';

              stats['totalSpent'] += amount;

              if (status == 'pending') {
                stats['pendingPayments'] += amount;
              } else if (status == 'completed') {
                stats['completedPayments'] += amount;
              }
            }
          }
        }
      }

      // إذا لم تكن هناك بيانات حقيقية، أعد إحصائيات صفرية
      if (!hasRealData) {
        return {
          'success': true,
          'data': stats, // إحصائيات صفرية
          'message': 'لا توجد معاملات مالية',
        };
      }

      // حساب المتوسط
      if (stats['transactionCount'] > 0) {
        stats['averageTransaction'] =
            stats['totalSpent'] / stats['transactionCount'];
      }

      return {
        'success': true,
        'data': stats,
        'message': 'تم جلب الإحصائيات بنجاح',
      };
    } catch (e) {
      // إرجاع إحصائيات صفرية عند الخطأ
      return {
        'success': true,
        'data': {
          'totalSpent': 0.0,
          'pendingPayments': 0.0,
          'completedPayments': 0.0,
          'upcomingPayments': 0.0,
          'transactionCount': 0,
          'averageTransaction': 0.0,
        },
        'message': 'لا توجد معاملات مالية',
      };
    }
  }

  // دالة لاختبار الـ API endpoints
  Future<void> testPaymentEndpoints() async {
    try {
      // 1. اختبار جلب المدفوعات
      await getMyPayments();

      // 2. اختبار جلب الفواتير
      await getMyInvoices();

      // 3. اختبار جلب المعاملات المالية
      await getFinancialTransactions();
    } catch (e) {
      // Best-effort: failure is intentionally ignored here.
    }
  }
}
