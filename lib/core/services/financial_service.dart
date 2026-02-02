import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:tenders_platform/core/api/api_client.dart';
import 'package:tenders_platform/core/api/api_endpoints.dart';
import 'package:tenders_platform/shared/models/financial_model.dart';
import '../../shared/models/InvoiceModel.dart';

class FinancialService {
  final ApiClient _apiClient = ApiClient();

  // الحصول على ملخص المالية للمورد
  Future<FinancialSummary> getProviderFinancialSummary() async {
    try {
      print('💰 جلب ملخص المالية للمورد...');

      // محاولة الحصول من endpoint مخصص
      try {
        final response = await _apiClient.get(
          '/api/provider/financial-summary',
        );

        final data = response.data as Map<String, dynamic>;
        print('📦 استجابة API للملخص:');
        print('   success: ${data['success']}');
        print('   data موجود: ${data['data'] != null}');

        if (data['success'] == true && data['data'] != null) {
          print('✅ تم جلب ملخص المالية من endpoint مخصص');
          print('📊 البيانات: ${data['data']}');
          return FinancialSummary.fromJson(data['data']);
        } else {
          print('⚠️ الـ API لم يرجع بيانات صحيحة');
          print('   الرسالة: ${data['message']}');
        }
      } catch (e) {
        print('⚠️ فشل endpoint الملخص: $e');
      }

      // الطريقة البديلة: حساب من المعاملات
      print('🔄 استخدام الطريقة البديلة (الحساب من المعاملات)...');
      final calculatedSummary = await _calculateFinancialSummary();

      print('✅ الحساب البديل:');
      print('   - availableBalance: ${calculatedSummary.availableBalance}');
      print('   - totalEarnings: ${calculatedSummary.totalEarnings}');
      print('   - pendingAmount: ${calculatedSummary.pendingAmount}');

      return calculatedSummary;

    } catch (e) {
      print('❌ خطأ في جلب ملخص المالية: $e');
      return _getDefaultSummary();
    }
  }
  // حساب الملصف من المعاملات
  Future<FinancialSummary> _calculateFinancialSummary() async {
    try {
      print('🧮 حساب الملخص مع عمولتك...');
      final transactions = await getFinancialTransactions();

      if (transactions.isEmpty) {
        return _getDefaultSummary();
      }

      // استخدام الدالة الجديدة التي تحسب عمولتك أنت فقط
      final summary = FinancialSummary.fromTransactions(transactions);

      print('💰 إحصائياتك:');
      print('   - إجمالي مكاسبك: ${summary.totalEarnings} ₪');
      print('   - عمولتك للمنصة: ${summary.commissionPaid} ₪ (${summary.formattedMyCommissionPercentage})');
      print('   - صافي ربحك: ${summary.myNetEarnings} ₪');
      print('   - المعلقة: ${summary.pendingAmount} ₪');
      print('   - المكتملة: ${summary.availableBalance} ₪');

      return summary;

    } catch (e) {
      print('❌ خطأ في حساب الملخص: $e');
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
      print('📊 جلب المعاملات المالية - صفحة $page');

      final Map<String, dynamic> query = {
        'page': page,
        'per_page': perPage,
        if (type != null && type.isNotEmpty) 'type': type,
        if (status != null && status.isNotEmpty) 'status': status,
        if (startDate != null && startDate.isNotEmpty) 'start_date': startDate,
        if (endDate != null && endDate.isNotEmpty) 'end_date': endDate,
      };

      // محاولة الحصول من الـ API الخاص بالمورد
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

        print('✅ تم جلب ${transactionsData.length} معاملة مالية');

        // طباعة عينة للتصحيح
        if (transactionsData.isNotEmpty) {
          print('🔍 عينة من البيانات الواردة:');
          final sample = transactionsData[0];
          print('ID: ${sample['id']}');
          print('Description: ${sample['description']}');
          print('Amount: ${sample['amount']} (نوع: ${sample['amount']?.runtimeType})');
          print('Type: ${sample['type']}');
          print('Status: ${sample['status']}');
        }

        final List<FinancialTransaction> transactions = [];
        for (var json in transactionsData) {
          try {
            if (json is Map<String, dynamic>) {
              final transaction = FinancialTransaction.fromJson(json);
              print('➕ تمت إضافة معاملة: ${transaction.id} - ${transaction.amount} ₪');
              transactions.add(transaction);
            }
          } catch (e, stackTrace) {
            print('❌ خطأ في تحويل معاملة مالية: $e');
            print('Stack trace: $stackTrace');
            print('البيانات المسببة للخطأ: $json');
          }
        }

        return transactions;
      }

      print('⚠️ لا توجد معاملات مالية');
      return [];
    } catch (e) {
      print('❌ خطأ في جلب المعاملات المالية: $e');
      return [];
    }
  }

  // الحصول على تفاصيل معاملة (النسخة الأولى)
// الحصول على تفاصيل معاملة (نسخة محسنة)

// وإيضاً عدل هذه الدالة لتناسب الخدمة الحالية
  Future<Uint8List> downloadReceipt(int transactionId) async {
    try {
      print('📥 تحميل إيصال المعاملة #$transactionId');

      // المحاولة 1: endpoint المورد
      try {
        final bytes = await _apiClient.downloadFile(
          '/api/provider/transactions/$transactionId/receipt',
        );
        print('✅ تم تحميل الإيصال من endpoint المورد');
        return bytes;
      } catch (e) {
        print('⚠️ فشل endpoint المورد: $e');
      }

      // المحاولة 2: endpoint العام
      try {
        final bytes = await _apiClient.downloadFile(
          '/api/transactions/$transactionId/receipt',
        );
        print('✅ تم تحميل الإيصال من endpoint العام');
        return bytes;
      } catch (e) {
        print('⚠️ فشل endpoint العام: $e');
      }

      throw Exception('فشل في تحميل الإيصال');
    } catch (e) {
      print('❌ خطأ في تحميل الإيصال: $e');
      throw e;
    }
  }
  // طلب سحب رصيد
  Future<bool> requestWithdrawal(double amount, String bankAccount) async {
    try {
      print('🏧 طلب سحب رصيد: $amount ₪');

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
        print('✅ تم إرسال طلب السحب بنجاح');
        return true;
      }

      throw Exception(data['message'] ?? 'فشل في طلب السحب');
    } catch (e) {
      print('❌ خطأ في طلب السحب: $e');
      rethrow;
    }
  }

  // الحصول على الفواتير
  Future<List<Map<String, dynamic>>> getMyInvoices() async {
    try {
      print('🧾 جلب الفواتير');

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

        print('✅ تم جلب ${invoicesData.length} فاتورة');
        return invoicesData.map((invoice) => Map<String, dynamic>.from(invoice)).toList();
      }

      return [];
    } catch (e) {
      print('❌ خطأ في جلب الفواتير: $e');
      return [];
    }
  }

  // الحصول على تفاصيل فاتورة
  Future<Map<String, dynamic>> getInvoiceDetails(int invoiceId) async {
    try {
      print('🔍 جلب تفاصيل الفاتورة #$invoiceId');

      final response = await _apiClient.get(
        ApiEndpoints.invoiceDetails(invoiceId),
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true && data['data'] != null) {
        print('✅ تم جلب تفاصيل الفاتورة');
        return Map<String, dynamic>.from(data['data']);
      }

      throw Exception('فشل في جلب تفاصيل الفاتورة');
    } catch (e) {
      print('❌ خطأ في جلب تفاصيل الفاتورة: $e');
      rethrow;
    }
  }

  // تحميل إيصال الدفع (النسخة الأولى) - استبدل download بـ downloadFile
  Future<String> downloadReceiptOld(int transactionId) async {
    try {
      print('📥 تحميل إيصال المعاملة #$transactionId');

      // استبدل _apiClient.download بـ _apiClient.downloadFile
      final bytes = await _apiClient.downloadFile(
        ApiEndpoints.downloadReceipt(transactionId),
      );

      print('✅ تم تحميل الإيصال');
      return 'تم تحميل الإيصال بنجاح - ${bytes.length} بايت';
    } catch (e) {
      print('❌ خطأ في تحميل الإيصال: $e');
      rethrow;
    }
  }

  // تصدير كشف حساب
  Future<String> exportStatement({
    required String startDate,
    required String endDate,
    String format = 'pdf',
  }) async {
    try {
      print('📤 تصدير كشف حساب من $startDate إلى $endDate');

      final response = await _apiClient.post(
        '/api/financial/export-statement',
        data: {
          'start_date': startDate,
          'end_date': endDate,
          'format': format,
        },
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true && data['data'] != null) {
        print('✅ تم تصدير كشف الحساب');
        return data['data']['download_url'] ?? '';
      }

      throw Exception('فشل في تصدير كشف الحساب');
    } catch (e) {
      print('❌ خطأ في تصدير كشف الحساب: $e');
      rethrow;
    }
  }

  // الحصول على جميع المعاملات مع فلترة
  Future<List<FinancialTransaction>> getAllFinancialTransactions({
    int page = 1,
    int perPage = 20,
    String? type, // all, income, withdrawal
    String? status, // all, pending, completed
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
            print('❌ خطأ في تحويل معاملة: $e');
          }
        }

        return transactions;
      }

      return [];
    } catch (e) {
      print('❌ خطأ في جلب جميع المعاملات: $e');
      throw e;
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
      print('❌ خطأ في جلب الفواتير: $e');
      throw e;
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
      print('🔄 محاولة استخدام financial-transactions endpoint...');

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
          print('✅ نجح financial-transactions: ${transactions.length} معاملة');
          return transactions;
        }
      } catch (e) {
        print('⚠️ فشل financial-transactions: $e');
      }

      // المحاولة 2: endpoint القديم
      print('🔄 محاولة استخدام my-payments endpoint...');
      final transactions = await getFinancialTransactions(
        page: page,
        perPage: perPage,
        type: type,
        status: status,
        startDate: fromDate != null ? DateFormat('yyyy-MM-dd').format(fromDate) : null,
        endDate: toDate != null ? DateFormat('yyyy-MM-dd').format(toDate) : null,
      );

      print('✅ نجح my-payments: ${transactions.length} معاملة');
      return transactions;

    } catch (e) {
      print('❌ فشل كلا endpoint: $e');
      return [];
    }
  }
  // الحصول على تفاصيل معاملة (نسخة محسنة)
  Future<FinancialTransaction> getTransactionDetails(int transactionId) async {
    try {
      print('🔍 محاولة جلب تفاصيل معاملة #$transactionId');

      // المحاولة 1: endpoint المورد
      try {
        print('🔄 المحاولة 1: /api/provider/transactions/$transactionId');
        final response1 = await _apiClient.get(
          '/api/provider/transactions/$transactionId',
        );

        final data1 = response1.data as Map<String, dynamic>;

        if (data1['success'] == true && data1['data'] != null) {
          print('✅ تم جلب التفاصيل من endpoint المورد');
          return FinancialTransaction.fromJson(data1['data']);
        }
      } catch (e) {
        print('⚠️ فشل endpoint المورد: $e');
      }

      // المحاولة 2: endpoint العام
      try {
        print('🔄 المحاولة 2: /api/transactions/$transactionId');
        final response2 = await _apiClient.get(
          '/api/transactions/$transactionId',
        );

        final data2 = response2.data as Map<String, dynamic>;

        if (data2['success'] == true && data2['data'] != null) {
          print('✅ تم جلب التفاصيل من endpoint العام');
          return FinancialTransaction.fromJson(data2['data']);
        }
      } catch (e) {
        print('⚠️ فشل endpoint العام: $e');
      }

      // المحاولة 3: endpoint المستخدم
      try {
        print('🔄 المحاولة 3: /api/user/transactions/$transactionId');
        final response3 = await _apiClient.get(
          '/api/user/transactions/$transactionId',
        );

        final data3 = response3.data as Map<String, dynamic>;

        if (data3['success'] == true && data3['data'] != null) {
          print('✅ تم جلب التفاصيل من endpoint المستخدم');
          return FinancialTransaction.fromJson(data3['data']);
        }
      } catch (e) {
        print('⚠️ فشل endpoint المستخدم: $e');
      }

      // المحاولة 4: البحث في قائمة المعاملات
      try {
        print('🔄 المحاولة 4: البحث في المعاملات المحملة');
        final allTransactions = await getTransactionsUniversal(page: 1, perPage: 100);
        final transaction = allTransactions.firstWhere(
              (t) => t.id == transactionId,
        );
        print('✅ تم العثور على المعاملة في القائمة');
        return transaction;
      } catch (e) {
        print('⚠️ فشل البحث في القائمة: $e');
      }

      throw Exception('لم يتم العثور على المعاملة في أي endpoint');

    } catch (e) {
      print('❌ خطأ في جلب تفاصيل المعاملة: $e');
      rethrow;
    }
  }

// وإيضاً عدل هذه الدالة لتناسب الخدمة الحالية
  // تحميل الفاتورة كـ PDF
  Future<Uint8List> downloadInvoice(int invoiceId) async {
    try {
      final bytes = await _apiClient.downloadFile(
          '/api/invoices/$invoiceId/download'
      );
      return bytes;
    } catch (e) {
      print('❌ خطأ في تحميل الفاتورة: $e');
      throw e;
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
      print('❌ خطأ في جلب إحصائيات الفواتير: $e');
      return {};
    }
  }
  // الحصول على الرصيد الحالي مباشرة
  Future<double> getCurrentBalance() async {
    try {
      print('💰 جلب الرصيد الحالي...');

      // محاولة من endpoint مخصص
      try {
        final response = await _apiClient.get(
          '/api/provider/current-balance',
        );

        final data = response.data as Map<String, dynamic>;

        if (data['success'] == true && data['data'] != null) {
          final balance = double.tryParse(data['data'].toString()) ?? 0.0;
          print('✅ الرصيد الحالي: $balance ₪');
          return balance;
        }
      } catch (e) {
        print('⚠️ فشل endpoint الرصيد المخصص: $e');
      }

      // الطريقة البديلة: حساب من الملخص
      final summary = await getProviderFinancialSummary();
      print('✅ الرصيد من الملخص: ${summary.availableBalance} ₪');
      return summary.availableBalance;

    } catch (e) {
      print('❌ خطأ في جلب الرصيد: $e');
      return 0.0;
    }
  }

// تحديث الرصيد بعد فوز بمناقصة
  Future<bool> updateBalanceAfterTenderWin(int tenderId, double amount) async {
    try {
      print('🔄 تحديث الرصيد بعد فوز بمناقصة #$tenderId');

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
        print('✅ تم تحديث الرصيد بنجاح');
        return true;
      }

      return false;
    } catch (e) {
      print('❌ خطأ في تحديث الرصيد: $e');
      return false;
    }
  }
// جلب الرصيد الحقيقي للمورد
  Future<Map<String, dynamic>> getProviderBalance() async {
    try {
      print('💰 جلب الرصيد للمورد...');

      final response = await _apiClient.get(
        '/api/provider/balance',
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true && data['data'] != null) {
        print('✅ تم جلب الرصيد بنجاح');
        return data['data'] as Map<String, dynamic>;
      }

      print('⚠️ لم يتم جلب الرصيد بشكل صحيح');
      return {};
    } catch (e) {
      print('❌ خطأ في جلب الرصيد: $e');
      return {};
    }
  }

// جلب ملخص المالية للمورد
  Future<Map<String, dynamic>> getProviderFinancialSummaryNew() async {
    try {
      print('📊 جلب ملخص المالية للمورد...');

      final response = await _apiClient.get(
        '/api/provider/financial-summary',
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true && data['data'] != null) {
        print('✅ تم جلب الملخص بنجاح');
        return data['data'] as Map<String, dynamic>;
      }

      print('⚠️ لم يتم جلب الملخص بشكل صحيح');
      return {};
    } catch (e) {
      print('❌ خطأ في جلب الملخص: $e');
      return {};
    }
  }

// الحصول على تفاصيل معاملة للمورد
  Future<Map<String, dynamic>> getProviderTransactionDetails(int transactionId) async {
    try {
      print('🔍 جلب تفاصيل معاملة المورد #$transactionId...');

      final response = await _apiClient.get(
        '/api/provider/transactions/$transactionId',
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true && data['data'] != null) {
        print('✅ تم جلب تفاصيل المعاملة');
        return data['data'] as Map<String, dynamic>;
      }

      throw Exception(data['message'] ?? 'فشل في جلب المعاملة');
    } catch (e) {
      print('❌ خطأ في جلب تفاصيل المعاملة: $e');
      rethrow;
    }
  }
  // إضافة دوال مساعدة للتحقق من نوع المعاملة
  bool _isWithdrawal(FinancialTransaction transaction) {
    return transaction.type == 'withdrawal';
  }

  bool _isCommission(FinancialTransaction transaction) {
    return transaction.type == 'commission';
  }

}