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

  // ==================== ط¯ظˆط§ظ„ ط±ظپط¹ ط¥ط«ط¨ط§طھ ط§ظ„ط¯ظپط¹ (ظ…ط­ط¯ط«ط© ط¨ط§ظ„طھط³ظ„ط³ظ„ ط§ظ„ط¬ط¯ظٹط¯) ====================

  // ًں”„ ط¯ط§ظ„ط© ط±ط¦ظٹط³ظٹط© ظ„ط±ظپط¹ ط¥ظٹطµط§ظ„ ط§ظ„ط¯ظپط¹ (طھط¯ط¹ظ… File ظ„ظ„ط¬ظˆط§ظ„ ظˆ Uint8List ظ„ظ„ظˆظٹط¨)
  Future<Map<String, dynamic>> uploadPaymentProof({
    required int tenderId,
    required dynamic
        receiptImage, // File ظ„ظ„ظ…ظˆط¨ط§ظٹظ„ ط£ظˆ Uint8List ظ„ظ„ظˆظٹط¨
    String bankReference = '',
    String notes = '',
    String? fileName,
  }) async {
    try {
      final formData = FormData.fromMap({
        'bank_reference': bankReference,
        'notes': notes,
      });

      // ط§ظ„طھط¹ط§ظ…ظ„ ظ…ط¹ ط§ظ„ظ…ظ„ظپ ط­ط³ط¨ ظ†ظˆط¹ظ‡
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
        throw Exception('ظ†ظˆط¹ ط§ظ„ظ…ظ„ظپ ط؛ظٹط± ظ…ط¯ط¹ظˆظ…');
      }

      // ًں”¥ ط§ط³طھط®ط¯ط§ظ… endpoint ط§ظ„ط¬ط¯ظٹط¯
      final response = await _apiClient.post(
        ApiEndpoints.uploadPaymentProof(tenderId), // âœ… طµط­
        data: formData,
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true) {
        if (data['data']?['tender']?['status'] == 'under_review') {}

        return data;
      }

      throw Exception(data['message'] ?? 'ظپط´ظ„ ظپظٹ ط±ظپط¹ ط§ظ„ط¥ظٹطµط§ظ„');
    } catch (e) {
      rethrow;
    }
  }

  // ًں”چ ط§ظ„طھط­ظ‚ظ‚ ظ…ظ† طµظ„ط§ط­ظٹط© ط±ظپط¹ ط§ظ„ط¥ظٹطµط§ظ„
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
        'message': 'طھط¹ط°ط± ط§ظ„طھط­ظ‚ظ‚ ظ…ظ† ط§ظ„طµظ„ط§ط­ظٹط©',
        'current_status': 'unknown',
      };
    }
  }

  // ًں“œ ط§ظ„ط­طµظˆظ„ ط¹ظ„ظ‰ طھط§ط±ظٹط® ط±ظپط¹ ط§ظ„ط¥ظٹطµط§ظ„ط§طھ ط§ظ„ط³ط§ط¨ظ‚ط©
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

  // ًں“‹ ط§ظ„ط­طµظˆظ„ ط¹ظ„ظ‰ طھظپط§طµظٹظ„ ط§ظ„ط±ظپط¶ ظپظٹ ط­ط§ظ„ط© payment_rejected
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

  // ًں”چ ط¯ط§ظ„ط© ظ„ظ„طھط£ظƒط¯ ظ…ظ† ط¥ظ…ظƒط§ظ†ظٹط© ط¨ط¯ط، ط§ظ„طھظ†ظپظٹط°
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
        'message': 'طھط¹ط°ط± ط§ظ„طھط­ظ‚ظ‚ ظ…ظ† ط§ظ„طµظ„ط§ط­ظٹط©',
        'current_status': 'unknown',
      };
    }
  }

  // ًںŒگ ط¯ط§ظ„ط© ط®ط§طµط© ظ„ظ„ظˆظٹط¨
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

  // ًں“± ط¯ط§ظ„ط© ط®ط§طµط© ظ„ظ„ط¬ظˆط§ظ„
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

  // ==================== ط¯ظˆط§ظ„ ط±ظپط¹ ط¥ط«ط¨ط§طھ ط§ظ„ط¯ظپط¹ (ط§ظ„ظ‚ط¯ظٹظ…ط© - ظ„ظ„ط­ظپط§ط¸ ط¹ظ„ظ‰ ط§ظ„طھظˆط§ظپظ‚) ====================

  // ط±ظپط¹ ط¥ظٹطµط§ظ„ ط§ظ„ط¯ظپط¹ (ط§ظ„ظ‚ط¯ظٹظ… - ظ„ظ„ط­ظپط§ط¸ ط¹ظ„ظ‰ ط§ظ„طھظˆط§ظپظ‚)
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

      // ط¥ط¶ط§ظپط© ظ…ظ„ظپ ط§ظ„طµظˆط±ط©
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

      throw Exception(data['message'] ?? 'ظپط´ظ„ ظپظٹ ط±ظپط¹ ط§ظ„ط¥ظٹطµط§ظ„');
    } catch (e) {
      rethrow;
    }
  }

  // ط§ظ„ط­طµظˆظ„ ط¹ظ„ظ‰ طھظپط§طµظٹظ„ ظ…ط¹ط§ظ…ظ„ط©
  Future<FinancialTransaction> getTransactionById(int transactionId) async {
    try {
      final response = await _apiClient.get('/api/transactions/$transactionId');
      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true && data['data'] != null) {
        return FinancialTransaction.fromJson(data['data']);
      }

      throw Exception(data['message'] ?? 'ظپط´ظ„ ظپظٹ ط¬ظ„ط¨ ط§ظ„ظ…ط¹ط§ظ…ظ„ط©');
    } catch (e) {
      rethrow;
    }
  }

  // ط¬ظ„ط¨ ظ…ط¯ظپظˆط¹ط§طھ ط§ظ„ظ…ط³طھط®ط¯ظ…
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

  // ==================== ط§ظ„ط¯ظˆط§ظ„ ط§ظ„ط­ط§ظ„ظٹط© (ظ…ط­ظپظˆط¸ط©) ====================

  // ط§ظ„ط­طµظˆظ„ ط¹ظ„ظ‰ ظ…ظ„ط®طµ ط§ظ„ظ…ط§ظ„ظٹط© ظ„ظ„ظ…ط²ظˆط¯ ط®ط¯ظ…ط©
  Future<FinancialSummary> getProviderFinancialSummary() async {
    try {
      // ظ…ط­ط§ظˆظ„ط© ط§ظ„ط­طµظˆظ„ ظ…ظ† endpoint ظ…ط®طµطµ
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

      // ط§ظ„ط·ط±ظٹظ‚ط© ط§ظ„ط¨ط¯ظٹظ„ط©: ط­ط³ط§ط¨ ظ…ظ† ط§ظ„ظ…ط¹ط§ظ…ظ„ط§طھ
      final calculatedSummary = await _calculateFinancialSummary();

      return calculatedSummary;
    } catch (e) {
      return _getDefaultSummary();
    }
  }

  // ط­ط³ط§ط¨ ط§ظ„ظ…ظ„طµظپ ظ…ظ† ط§ظ„ظ…ط¹ط§ظ…ظ„ط§طھ
  Future<FinancialSummary> _calculateFinancialSummary() async {
    try {
      final transactions = await getFinancialTransactions();

      if (transactions.isEmpty) {
        return _getDefaultSummary();
      }

      // ط§ط³طھط®ط¯ط§ظ… ط§ظ„ط¯ط§ظ„ط© ط§ظ„ط¬ط¯ظٹط¯ط© ط§ظ„طھظٹ طھط­ط³ط¨ ط¹ظ…ظˆظ„طھظƒ ط£ظ†طھ ظپظ‚ط·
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

  // ط§ظ„ط­طµظˆظ„ ط¹ظ„ظ‰ ط§ظ„ظ…ط¹ط§ظ…ظ„ط§طھ ط§ظ„ظ…ط§ظ„ظٹط©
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

  // طھط­ظ…ظٹظ„ ط¥ظٹطµط§ظ„
  Future<Uint8List> downloadReceipt(int transactionId) async {
    try {
      // ط§ظ„ظ…ط­ط§ظˆظ„ط© 1: endpoint ظ…ط²ظˆط¯ ط§ظ„ط®ط¯ظ…ط©
      try {
        final bytes = await _apiClient.downloadFile(
          '/api/provider/transactions/$transactionId/receipt',
        );
        return bytes;
      } catch (e) {
        // Best-effort: failure is intentionally ignored here.
      }

      // ط§ظ„ظ…ط­ط§ظˆظ„ط© 2: endpoint ط§ظ„ط¹ط§ظ…
      try {
        final bytes = await _apiClient.downloadFile(
          '/api/transactions/$transactionId/receipt',
        );
        return bytes;
      } catch (e) {
        // Best-effort: failure is intentionally ignored here.
      }

      throw Exception('ظپط´ظ„ ظپظٹ طھط­ظ…ظٹظ„ ط§ظ„ط¥ظٹطµط§ظ„');
    } catch (e) {
      rethrow;
    }
  }

  // ط·ظ„ط¨ ط³ط­ط¨ ط±طµظٹط¯
  Future<bool> requestWithdrawal(double amount, String bankAccount) async {
    try {
      final response = await _apiClient.post(
        '/api/provider/withdraw-request',
        data: {
          'amount': amount,
          'bank_account': bankAccount,
          'notes': 'ط·ظ„ط¨ ط³ط­ط¨ ط±طµظٹط¯ ظ…ظ† ط§ظ„طھط·ط¨ظٹظ‚',
        },
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true) {
        return true;
      }

      throw Exception(data['message'] ?? 'ظپط´ظ„ ظپظٹ ط·ظ„ط¨ ط§ظ„ط³ط­ط¨');
    } catch (e) {
      rethrow;
    }
  }

  // ط§ظ„ط­طµظˆظ„ ط¹ظ„ظ‰ ط§ظ„ظپظˆط§طھظٹط±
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

  // ط§ظ„ط­طµظˆظ„ ط¹ظ„ظ‰ طھظپط§طµظٹظ„ ظپط§طھظˆط±ط©
  Future<Map<String, dynamic>> getInvoiceDetails(int invoiceId) async {
    try {
      final response = await _apiClient.get(
        ApiEndpoints.invoiceDetails(invoiceId),
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true && data['data'] != null) {
        return Map<String, dynamic>.from(data['data']);
      }

      throw Exception('ظپط´ظ„ ظپظٹ ط¬ظ„ط¨ طھظپط§طµظٹظ„ ط§ظ„ظپط§طھظˆط±ط©');
    } catch (e) {
      rethrow;
    }
  }

  // ط§ظ„ط­طµظˆظ„ ط¹ظ„ظ‰ ط¬ظ…ظٹط¹ ط§ظ„ظ…ط¹ط§ظ…ظ„ط§طھ ظ…ط¹ ظپظ„طھط±ط©
  Future<List<FinancialTransaction>> getAllFinancialTransactions({
    int page = 1,
    int perPage = 20,
    String? type,
    String? status,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    try {
      // ط¨ظ†ط§ط، URL ظ…ط¹ ط§ظ„ظپظ„ط§طھط±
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

  // ط§ظ„ط­طµظˆظ„ ط¹ظ„ظ‰ ط¬ظ…ظٹط¹ ط§ظ„ظپظˆط§طھظٹط±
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

  // ط§ظ„ط­طµظˆظ„ ط¹ظ„ظ‰ ط§ظ„ظ…ط¹ط§ظ…ظ„ط§طھ (طھط­ط§ظˆظ„ endpoint ط§ظ„ط¬ط¯ظٹط¯ ط«ظ… ط§ظ„ظ‚ط¯ظٹظ…)
  Future<List<FinancialTransaction>> getTransactionsUniversal({
    int page = 1,
    int perPage = 20,
    String? type,
    String? status,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    try {
      // ط§ظ„ظ…ط­ط§ظˆظ„ط© 1: endpoint ط§ظ„ط¬ط¯ظٹط¯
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

      // ط§ظ„ظ…ط­ط§ظˆظ„ط© 2: endpoint ط§ظ„ظ‚ط¯ظٹظ…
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

  // ط§ظ„ط­طµظˆظ„ ط¹ظ„ظ‰ طھظپط§طµظٹظ„ ظ…ط¹ط§ظ…ظ„ط©
  Future<FinancialTransaction> getTransactionDetails(int transactionId) async {
    try {
      // ط§ظ„ظ…ط­ط§ظˆظ„ط© 1: endpoint ظ…ط²ظˆط¯ ط§ظ„ط®ط¯ظ…ط©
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

      // ط§ظ„ظ…ط­ط§ظˆظ„ط© 2: endpoint ط§ظ„ط¹ط§ظ…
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

      // ط§ظ„ظ…ط­ط§ظˆظ„ط© 3: ط§ظ„ط¨ط­ط« ظپظٹ ظ‚ط§ط¦ظ…ط© ط§ظ„ظ…ط¹ط§ظ…ظ„ط§طھ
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
          'ظ„ظ… ظٹطھظ… ط§ظ„ط¹ط«ظˆط± ط¹ظ„ظ‰ ط§ظ„ظ…ط¹ط§ظ…ظ„ط© ظپظٹ ط£ظٹ endpoint');
    } catch (e) {
      rethrow;
    }
  }

  // طھط­ظ…ظٹظ„ ط§ظ„ظپط§طھظˆط±ط© ظƒظ€ PDF
  Future<Uint8List> downloadInvoice(int invoiceId) async {
    try {
      final bytes =
          await _apiClient.downloadFile('/api/invoices/$invoiceId/download');
      return bytes;
    } catch (e) {
      rethrow;
    }
  }

  // ط§ظ„ط­طµظˆظ„ ط¹ظ„ظ‰ ط¥ط­طµط§ط¦ظٹط§طھ ط§ظ„ظپظˆط§طھظٹط±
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

  // ط§ظ„ط­طµظˆظ„ ط¹ظ„ظ‰ ط§ظ„ط±طµظٹط¯ ط§ظ„ط­ط§ظ„ظٹ ظ…ط¨ط§ط´ط±ط©
  Future<double> getCurrentBalance() async {
    try {
      // ظ…ط­ط§ظˆظ„ط© ظ…ظ† endpoint ظ…ط®طµطµ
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

      // ط§ظ„ط·ط±ظٹظ‚ط© ط§ظ„ط¨ط¯ظٹظ„ط©: ط­ط³ط§ط¨ ظ…ظ† ط§ظ„ظ…ظ„ط®طµ
      final summary = await getProviderFinancialSummary();
      return summary.availableBalance;
    } catch (e) {
      return 0.0;
    }
  }

  // طھط­ط¯ظٹط« ط§ظ„ط±طµظٹط¯ ط¨ط¹ط¯ ظپظˆط² ط¨ظ…ظ†ط§ظ‚طµط©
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

  // ط¬ظ„ط¨ ط§ظ„ط±طµظٹط¯ ط§ظ„ط­ظ‚ظٹظ‚ظٹ ظ„ظ„ظ…ط²ظˆط¯ ط®ط¯ظ…ط©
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

  // ط¬ظ„ط¨ ظ…ظ„ط®طµ ط§ظ„ظ…ط§ظ„ظٹط© ظ„ظ„ظ…ط²ظˆط¯ ط®ط¯ظ…ط©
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

  // ط§ظ„ط­طµظˆظ„ ط¹ظ„ظ‰ طھظپط§طµظٹظ„ ظ…ط¹ط§ظ…ظ„ط© ظ„ظ„ظ…ط²ظˆط¯ ط®ط¯ظ…ط©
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

      throw Exception(data['message'] ?? 'ظپط´ظ„ ظپظٹ ط¬ظ„ط¨ ط§ظ„ظ…ط¹ط§ظ…ظ„ط©');
    } catch (e) {
      rethrow;
    }
  }
}
