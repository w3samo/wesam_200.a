// financial_model.dart
import 'dart:ui';

import 'package:intl/intl.dart';

class FinancialTransaction {
  final int id;
  final String description;
  final double amount;
  final double? netAmount;
  final double? platformFeeProvider; // ← هذه العمولة التي تدفعها أنت
  final String type; // income, withdrawal, commission, payment
  final String status; // pending, completed, failed, cancelled
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? paymentMethod; // bank_transfer, wallet, cash
  final String? bankReference;
  final String? notes;
  final String? tenderTitle;
  final String? tenderId;
  final String? recipientName;
  final String? senderName;
  final String? transactionNumber;

  FinancialTransaction({
    required this.id,
    required this.description,
    required this.amount,
    this.netAmount,
    this.platformFeeProvider, // ← العمولة التي تدفعها للمنصة
    required this.type,
    required this.status,
    required this.createdAt,
    this.updatedAt,
    this.paymentMethod,
    this.bankReference,
    this.notes,
    this.tenderTitle,
    this.tenderId,
    this.recipientName,
    this.senderName,
    this.transactionNumber,
  });

  factory FinancialTransaction.fromJson(Map<String, dynamic> json) {
    // ===== دالة تحويل amount =====
    double parseAmount(dynamic value) {
      if (value == null) return 0.0;

      try {
        if (value is String) {
          return double.tryParse(value.replaceAll(RegExp(r'[^\d.-]'), '')) ?? 0.0;
        } else if (value is num) {
          return value.toDouble();
        } else {
          return 0.0;
        }
      } catch (e) {
        return 0.0;
      }
    }

    // ===== إنشاء الوصف =====
    String getDescription() {
      if (json['tender'] != null && json['tender']['title'] != null) {
        final tenderTitle = json['tender']['title'] as String;
        return 'دفعة - $tenderTitle';
      }
      if (json['notes'] != null && json['notes'].toString().isNotEmpty) {
        return json['notes'].toString();
      }
      return 'دفعة مناقصة';
    }

    // ===== تحويل الحقول الرقمية =====
    final amountValue = parseAmount(json['amount']);
    final netAmountValue = parseAmount(json['net_amount']);
    final platformFeeProviderValue = parseAmount(json['platform_fee_provider']);

    // ===== تحديد النوع =====
    String getDisplayType() {
      final rawType = json['type']?.toString()?.toLowerCase() ?? 'payment';

      if (rawType == 'commission' || rawType == 'عمولة') {
        return 'commission';
      } else if (rawType == 'withdrawal' || rawType == 'سحب' || rawType == 'withdraw') {
        return 'withdrawal';
      } else if (rawType == 'payment' || rawType == 'دفعة' || rawType == 'income') {
        return 'income'; // كل ما عدا commission و withdrawal هو دخل
      } else {
        // إذا كان النوع غير معروف، نفحص إذا كان المبلغ موجب أم سالب
        if (amountValue >= 0) {
          return 'income';
        } else {
          return 'withdrawal';
        }
      }
    }

    return FinancialTransaction(
      id: (json['id'] as num?)?.toInt() ?? 0,
      description: getDescription(),
      amount: amountValue,
      netAmount: netAmountValue > 0 ? netAmountValue : null,
      platformFeeProvider: platformFeeProviderValue > 0 ? platformFeeProviderValue : null,
      type: getDisplayType(),
      status: (json['status']?.toString()?.toLowerCase() ?? 'pending').replaceAll('_', ''),
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
      paymentMethod: json['payment_method'] ?? 'bank_transfer',
      bankReference: json['bank_reference']?.toString(),
      notes: json['notes']?.toString(),
      tenderTitle: json['tender']?['title']?.toString(),
      tenderId: json['tender_id']?.toString(),
      recipientName: json['to_user']?['name']?.toString(),
      senderName: json['from_user']?['name']?.toString(),
      transactionNumber: json['bank_reference']?.toString(),
    );
  }

  String get formattedAmount {
    return '${amount.toStringAsFixed(0)} ₪';
  }

  String get formattedDate {
    return DateFormat('yyyy-MM-dd HH:mm').format(createdAt);
  }

  bool get isIncome => type == 'income';

  // العمولة التي تدفعها أنت للمنصة
  double get myCommission {
    return platformFeeProvider ?? 0;
  }

  String get formattedMyCommission {
    return '${myCommission.toStringAsFixed(0)} ₪';
  }

  String get arabicType {
    switch (type) {
      case 'income':
        return 'دخل';
      case 'withdrawal':
        return 'سحب';
      case 'commission':
        return 'عمولة';
      default:
        return 'دفعة';
    }
  }

  String get arabicStatus {
    switch (status) {
      case 'pending':
        return 'معلقة';
      case 'completed':
        return 'مكتملة';
      case 'failed':
        return 'فشلت';
      case 'cancelled':
        return 'ملغاة';
      default:
        return status;
    }
  }

  Color get statusColor {
    switch (status) {
      case 'pending':
        return const Color(0xFFFFA726); // Orange
      case 'completed':
        return const Color(0xFF4CAF50); // Green
      case 'failed':
        return const Color(0xFFF44336); // Red
      case 'cancelled':
        return const Color(0xFF9E9E9E); // Grey
      default:
        return const Color(0xFF9E9E9E); // Grey
    }
  }
}

class FinancialSummary {
  final double totalEarnings;
  final double totalWithdrawals;
  final double pendingAmount;
  final double availableBalance;
  final double commissionPaid; // ← هذه العمولة التي دفعتَها أنت للمنصة
  final int transactionsCount;
  final int pendingTransactions;
  final int completedTransactions;

  FinancialSummary({
    required this.totalEarnings,
    required this.totalWithdrawals,
    required this.pendingAmount,
    required this.availableBalance,
    required this.commissionPaid, // ← عمولتك أنت
    required this.transactionsCount,
    required this.pendingTransactions,
    required this.completedTransactions,
  });

  // إنشاء FinancialSummary من قائمة المعاملات (احسب عمولتك أنت فقط)
  factory FinancialSummary.fromTransactions(List<FinancialTransaction> transactions) {
    double totalEarnings = 0;
    double totalEarningsCompleted = 0;
    double pendingAmount = 0;
    double totalWithdrawals = 0;
    double myCommissionPaid = 0; // ← هذا المهم: العمولة التي دفعتَها أنت

    for (var transaction in transactions) {
      final isIncome = transaction.type == 'income';
      final isWithdrawal = transaction.type == 'withdrawal';
      final isMyCommission = transaction.type == 'commission'; // إذا كانت معاملة عمولة منفصلة

      if (isIncome) {
        totalEarnings += transaction.amount;

        // حساب الدخل حسب الحالة
        if (transaction.status == 'completed') {
          totalEarningsCompleted += transaction.netAmount ?? transaction.amount;
        } else if (transaction.status == 'pending') {
          pendingAmount += transaction.netAmount ?? transaction.amount;
        }
      }

      if (isWithdrawal && transaction.status == 'completed') {
        totalWithdrawals += transaction.amount;
      }

      // حساب العمولة التي تدفعها أنت (من platform_fee_provider)
      if (transaction.platformFeeProvider != null && transaction.platformFeeProvider! > 0) {
        myCommissionPaid += transaction.platformFeeProvider!;
      }

      // أو إذا كانت معاملة عمولة منفصلة
      if (isMyCommission) {
        myCommissionPaid += transaction.amount;
      }
    }

    final availableBalance = totalEarningsCompleted - totalWithdrawals;

    return FinancialSummary(
      totalEarnings: totalEarnings,
      totalWithdrawals: totalWithdrawals,
      pendingAmount: pendingAmount,
      availableBalance: availableBalance,
      commissionPaid: myCommissionPaid, // ← هذا هو المبلغ الذي تظهر في العمولة المدفوعة
      transactionsCount: transactions.length,
      pendingTransactions: transactions.where((t) => t.status == 'pending').length,
      completedTransactions: transactions.where((t) => t.status == 'completed').length,
    );
  }

  factory FinancialSummary.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic value) {
      if (value == null) return 0.0;

      try {
        if (value is String) {
          return double.tryParse(value.replaceAll(RegExp(r'[^\d.-]'), '')) ?? 0.0;
        } else if (value is num) {
          return value.toDouble();
        } else {
          return 0.0;
        }
      } catch (e) {
        return 0.0;
      }
    }

    return FinancialSummary(
      totalEarnings: parseDouble(json['total_earnings']),
      totalWithdrawals: parseDouble(json['total_withdrawals']),
      pendingAmount: parseDouble(json['pending_amount']),
      availableBalance: parseDouble(json['available_balance']),
      commissionPaid: parseDouble(json['commission_paid']), // ← عمولتك أنت
      transactionsCount: (json['transactions_count'] as num?)?.toInt() ?? 0,
      pendingTransactions: (json['pending_transactions'] as num?)?.toInt() ?? 0,
      completedTransactions: (json['completed_transactions'] as num?)?.toInt() ?? 0,
    );
  }

  factory FinancialSummary.empty() {
    return FinancialSummary(
      totalEarnings: 0,
      totalWithdrawals: 0,
      pendingAmount: 0,
      availableBalance: 0,
      commissionPaid: 0, // ← صفر
      transactionsCount: 0,
      pendingTransactions: 0,
      completedTransactions: 0,
    );
  }

  // ===== دوال العرض =====
  String get formattedTotalEarnings {
    return '${totalEarnings.toStringAsFixed(0)} ₪';
  }

  String get formattedPendingAmount {
    return '${pendingAmount.toStringAsFixed(0)} ₪';
  }

  String get formattedAvailableBalance {
    return '${availableBalance.toStringAsFixed(0)} ₪';
  }

  // ← هذا المهم: عمولتك أنت التي دفعتَها
  String get formattedCommissionPaid {
    return '${commissionPaid.toStringAsFixed(0)} ₪';
  }

  String get formattedTotalWithdrawals {
    return '${totalWithdrawals.toStringAsFixed(0)} ₪';
  }

  // نسبة عمولتك من إجمالي مكاسبك
  double get myCommissionPercentage {
    if (totalEarnings > 0) {
      return (commissionPaid / totalEarnings) * 100;
    }
    return 0.0;
  }

  String get formattedMyCommissionPercentage {
    return '${myCommissionPercentage.toStringAsFixed(1)}%';
  }

  // صافي ربحك بعد خصم عمولتك
  double get myNetEarnings {
    return totalEarnings - commissionPaid - totalWithdrawals;
  }

  String get formattedMyNetEarnings {
    return '${myNetEarnings.toStringAsFixed(0)} ₪';
  }
}