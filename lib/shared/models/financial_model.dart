import 'dart:ui';
import 'package:intl/intl.dart';

class FinancialTransaction {
  final int id;
  final String description;
  final double amount;
  final double? netAmount;
  final double? platformFeeProvider;
  final String type;
  final String status;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? paymentMethod;
  final String? bankReference;
  final String? notes;
  final String? tenderTitle;
  final String? tenderId;
  final String? recipientName;
  final String? senderName;
  final String? transactionNumber;

  // âœ… ط¥ط¶ط§ظپط© ط§ظ„ط­ظ‚ظˆظ„ ط§ظ„ظ…ظپظ‚ظˆط¯ط©
  final String? fromUserName;
  final String? toUserName;
  final bool canDownloadReceipt;

  FinancialTransaction({
    required this.id,
    required this.description,
    required this.amount,
    this.netAmount,
    this.platformFeeProvider,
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
    // âœ… طھط¹ظٹظٹظ† ط§ظ„ظ‚ظٹظ… ط§ظ„ط¬ط¯ظٹط¯ط©
    this.fromUserName,
    this.toUserName,
    this.canDownloadReceipt = false,
  });

  factory FinancialTransaction.fromJson(Map<String, dynamic> json) {
    // ===== ط¯ط§ظ„ط© طھط­ظˆظٹظ„ amount =====
    double parseAmount(dynamic value) {
      if (value == null) return 0.0;

      try {
        if (value is String) {
          return double.tryParse(value.replaceAll(RegExp(r'[^\d.-]'), '')) ??
              0.0;
        } else if (value is num) {
          return value.toDouble();
        } else {
          return 0.0;
        }
      } catch (e) {
        return 0.0;
      }
    }

    // ===== ط¥ظ†ط´ط§ط، ط§ظ„ظˆطµظپ =====
    String getDescription() {
      if (json['tender'] != null && json['tender']['title'] != null) {
        final tenderTitle = json['tender']['title'] as String;
        return 'ط¯ظپط¹ط© - $tenderTitle';
      }
      if (json['notes'] != null && json['notes'].toString().isNotEmpty) {
        return json['notes'].toString();
      }
      return 'ط¯ظپط¹ط© ظ…ظ†ط§ظ‚طµط©';
    }

    // ===== طھط­ظˆظٹظ„ ط§ظ„ط­ظ‚ظˆظ„ ط§ظ„ط±ظ‚ظ…ظٹط© =====
    final amountValue = parseAmount(json['amount']);
    final netAmountValue = parseAmount(json['net_amount']);
    final platformFeeProviderValue = parseAmount(json['platform_fee_provider']);

    // ===== طھط­ط¯ظٹط¯ ط§ظ„ظ†ظˆط¹ =====
    String getDisplayType() {
      final rawType = json['type']?.toString().toLowerCase() ?? 'payment';

      if (rawType == 'commission' || rawType == 'ط¹ظ…ظˆظ„ط©') {
        return 'commission';
      } else if (rawType == 'withdrawal' ||
          rawType == 'ط³ط­ط¨' ||
          rawType == 'withdraw') {
        return 'withdrawal';
      } else if (rawType == 'payment' ||
          rawType == 'ط¯ظپط¹ط©' ||
          rawType == 'income') {
        return 'income';
      } else {
        if (amountValue >= 0) {
          return 'income';
        } else {
          return 'withdrawal';
        }
      }
    }

    // âœ… ط§ظ„ط­طµظˆظ„ ط¹ظ„ظ‰ from_user ظˆ to_user ظ…ظ† JSON
    final fromUser = json['from_user'] is Map ? json['from_user'] : null;
    final toUser = json['to_user'] is Map ? json['to_user'] : null;

    return FinancialTransaction(
      id: (json['id'] as num?)?.toInt() ?? 0,
      description: getDescription(),
      amount: amountValue,
      netAmount: netAmountValue > 0 ? netAmountValue : null,
      platformFeeProvider:
          platformFeeProviderValue > 0 ? platformFeeProviderValue : null,
      type: getDisplayType(),
      status: (json['status']?.toString().toLowerCase() ?? 'pending')
          .replaceAll('_', ''),
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
      paymentMethod: json['payment_method'] ?? 'bank_transfer',
      bankReference: json['bank_reference']?.toString(),
      notes: json['notes']?.toString(),
      tenderTitle: json['tender']?['title']?.toString(),
      tenderId: json['tender_id']?.toString(),
      recipientName: json['to_user']?['name']?.toString(),
      senderName: json['from_user']?['name']?.toString(),
      transactionNumber: json['bank_reference']?.toString(),
      // âœ… طھط¹ظٹظٹظ† ط§ظ„ظ‚ظٹظ… ط§ظ„ط¬ط¯ظٹط¯ط©
      fromUserName: fromUser?['name']?.toString() ??
          fromUser?['company_name']?.toString(),
      toUserName:
          toUser?['name']?.toString() ?? toUser?['company_name']?.toString(),
      canDownloadReceipt:
          json['can_download_receipt'] == true || json['receipt_url'] != null,
    );
  }

  String get formattedAmount {
    return '${amount.toStringAsFixed(0)} شيكل';
  }

  String get formattedDate {
    return DateFormat('yyyy-MM-dd HH:mm').format(createdAt);
  }

  bool get isIncome => type == 'income';

  // ط§ظ„ط¹ظ…ظˆظ„ط© ط§ظ„طھظٹ طھط¯ظپط¹ظ‡ط§ ط£ظ†طھ ظ„ظ„ظ…ظ†طµط©
  double get myCommission {
    return platformFeeProvider ?? 0;
  }

  String get formattedMyCommission {
    return '${myCommission.toStringAsFixed(0)} شيكل';
  }

  String get arabicType {
    switch (type) {
      case 'income':
        return 'ط¯ط®ظ„';
      case 'withdrawal':
        return 'ط³ط­ط¨';
      case 'commission':
        return 'ط¹ظ…ظˆظ„ط©';
      default:
        return 'ط¯ظپط¹ط©';
    }
  }

  String get arabicStatus {
    switch (status) {
      case 'pending':
        return 'ظ…ط¹ظ„ظ‚ط©';
      case 'completed':
        return 'ظ…ظƒطھظ…ظ„ط©';
      case 'failed':
        return 'ظپط´ظ„طھ';
      case 'cancelled':
        return 'ظ…ظ„ط؛ط§ط©';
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
  final double commissionPaid;
  final int transactionsCount;
  final int pendingTransactions;
  final int completedTransactions;

  FinancialSummary({
    required this.totalEarnings,
    required this.totalWithdrawals,
    required this.pendingAmount,
    required this.availableBalance,
    required this.commissionPaid,
    required this.transactionsCount,
    required this.pendingTransactions,
    required this.completedTransactions,
  });

  // ط¥ظ†ط´ط§ط، FinancialSummary ظ…ظ† ظ‚ط§ط¦ظ…ط© ط§ظ„ظ…ط¹ط§ظ…ظ„ط§طھ
  factory FinancialSummary.fromTransactions(
      List<FinancialTransaction> transactions) {
    double totalEarnings = 0;
    double totalEarningsCompleted = 0;
    double pendingAmount = 0;
    double totalWithdrawals = 0;
    double myCommissionPaid = 0;

    for (var transaction in transactions) {
      final isIncome = transaction.type == 'income';
      final isWithdrawal = transaction.type == 'withdrawal';
      final isMyCommission = transaction.type == 'commission';

      if (isIncome) {
        totalEarnings += transaction.amount;

        if (transaction.status == 'completed') {
          totalEarningsCompleted += transaction.netAmount ?? transaction.amount;
        } else if (transaction.status == 'pending') {
          pendingAmount += transaction.netAmount ?? transaction.amount;
        }
      }

      if (isWithdrawal && transaction.status == 'completed') {
        totalWithdrawals += transaction.amount;
      }

      if (transaction.platformFeeProvider != null &&
          transaction.platformFeeProvider! > 0) {
        myCommissionPaid += transaction.platformFeeProvider!;
      }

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
      commissionPaid: myCommissionPaid,
      transactionsCount: transactions.length,
      pendingTransactions:
          transactions.where((t) => t.status == 'pending').length,
      completedTransactions:
          transactions.where((t) => t.status == 'completed').length,
    );
  }

  factory FinancialSummary.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic value) {
      if (value == null) return 0.0;

      try {
        if (value is String) {
          return double.tryParse(value.replaceAll(RegExp(r'[^\d.-]'), '')) ??
              0.0;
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
      commissionPaid: parseDouble(json['commission_paid']),
      transactionsCount: (json['transactions_count'] as num?)?.toInt() ?? 0,
      pendingTransactions: (json['pending_transactions'] as num?)?.toInt() ?? 0,
      completedTransactions:
          (json['completed_transactions'] as num?)?.toInt() ?? 0,
    );
  }

  factory FinancialSummary.empty() {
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

  // ===== ط¯ظˆط§ظ„ ط§ظ„ط¹ط±ط¶ =====
  String get formattedTotalEarnings {
    return '${totalEarnings.toStringAsFixed(0)} شيكل';
  }

  String get formattedPendingAmount {
    return '${pendingAmount.toStringAsFixed(0)} شيكل';
  }

  String get formattedAvailableBalance {
    return '${availableBalance.toStringAsFixed(0)} شيكل';
  }

  String get formattedCommissionPaid {
    return '${commissionPaid.toStringAsFixed(0)} شيكل';
  }

  String get formattedTotalWithdrawals {
    return '${totalWithdrawals.toStringAsFixed(0)} شيكل';
  }

  // ظ†ط³ط¨ط© ط¹ظ…ظˆظ„طھظƒ ظ…ظ† ط¥ط¬ظ…ط§ظ„ظٹ ظ…ظƒط§ط³ط¨ظƒ
  double get myCommissionPercentage {
    if (totalEarnings > 0) {
      return (commissionPaid / totalEarnings) * 100;
    }
    return 0.0;
  }

  String get formattedMyCommissionPercentage {
    return '${myCommissionPercentage.toStringAsFixed(1)}%';
  }

  // طµط§ظپظٹ ط±ط¨ط­ظƒ ط¨ط¹ط¯ ط®طµظ… ط¹ظ…ظˆظ„طھظƒ
  double get myNetEarnings {
    return totalEarnings - commissionPaid - totalWithdrawals;
  }

  String get formattedMyNetEarnings {
    return '${myNetEarnings.toStringAsFixed(0)} شيكل';
  }
}
