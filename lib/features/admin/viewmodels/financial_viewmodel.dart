// lib/features/admin/viewmodels/financial_viewmodel.dart
import 'dart:typed_data' as typed_data;
import 'package:flutter/material.dart';
import '../../../core/api/api_response.dart';
import '../services/admin_service.dart';
import '../models/financial_model.dart';

class FinancialViewModel extends ChangeNotifier {
  final AdminService _adminService = AdminService();

  final List<FinancialTransaction> _transactions = [];
  bool _isLoading = false;
  String? _errorMessage;
  int _currentPage = 1;
  bool _hasMore = true;
  String? _currentFilter;

  List<FinancialTransaction> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasMore => _hasMore;

  int get pendingCount =>
      _transactions.where((t) => t.status == TransactionStatus.pending).length;

  int get confirmedCount => _transactions
      .where((t) => t.status == TransactionStatus.confirmed)
      .length;

  int get completedCount => _transactions
      .where((t) => t.status == TransactionStatus.completed)
      .length;

  Future<void> loadTransactions({
    bool refresh = false,
    String? filter,
  }) async {
    if (refresh) {
      _currentPage = 1;
      _transactions.clear();
      _hasMore = true;
      _currentFilter = filter;
    }

    if (!_hasMore && !refresh) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final response = await _adminService.getFinancialTransactions(
      page: _currentPage,
      perPage: 20,
      status: _currentFilter,
    );

    if (response.success) {
      final newTransactions = response.data ?? [];
      _transactions.addAll(newTransactions);
      _hasMore = newTransactions.length >= 20;
      _currentPage++;
    } else {
      _errorMessage = response.message;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> confirmTransaction(int transactionId, {String? notes}) async {
    final response = await _adminService.confirmTransaction(
      transactionId,
      notes: notes,
    );

    if (response.success) {
      // Update local transaction
      final index = _transactions.indexWhere((t) => t.id == transactionId);
      if (index != -1) {
        _transactions.removeAt(index);
        notifyListeners();
      }
    }

    return response.success;
  }

  Future<bool> rejectTransaction(int transactionId, String reason) async {
    final response = await _adminService.rejectTransaction(
      transactionId,
      reason,
    );

    if (response.success) {
      // Update local transaction
      final index = _transactions.indexWhere((t) => t.id == transactionId);
      if (index != -1) {
        _transactions.removeAt(index);
        notifyListeners();
      }
    }

    return response.success;
  }

  // ========== دوال جديدة لعرض الإيصال ==========

  /// جلب رابط إيصال المعاملة
  Future<ApiResponse<String>> getReceiptUrl(int transactionId) async {
    return await _adminService.getTransactionReceiptUrl(transactionId);
  }

  /// تحميل ملف الإيصال
  Future<ApiResponse<typed_data.Uint8List>> downloadReceipt(
      int transactionId) async {
    return await _adminService.downloadReceiptFile(transactionId);
  }

// =============================================
}
