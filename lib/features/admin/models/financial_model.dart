// lib/features/admin/models/financial_model.dart

import 'package:flutter/material.dart';

enum TransactionStatus { pending, confirmed, completed, cancelled, rejected }

class FinancialTransaction {
  final int id;
  final int? tenderId;
  final String? tenderTitle;
  final int fromUserId;
  final String fromUserName;
  final int toUserId;
  final String toUserName;
  final double amount;
  final double platformFee;
  final double netAmount;
  final String type;
  final TransactionStatus status;
  final String? bankReference;
  final String? bankReceipt;
  final String? receiptUrl; // ✅ تم إضافة هذا الحقل
  final String? notes;
  final DateTime? confirmedAt;
  final DateTime createdAt;
  final bool hasInvoice;

  FinancialTransaction({
    required this.id,
    this.tenderId,
    this.tenderTitle,
    required this.fromUserId,
    required this.fromUserName,
    required this.toUserId,
    required this.toUserName,
    required this.amount,
    required this.platformFee,
    required this.netAmount,
    required this.type,
    required this.status,
    this.bankReference,
    this.bankReceipt,
    this.receiptUrl, // ✅ تم إضافة هذا الحقل
    this.notes,
    this.confirmedAt,
    required this.createdAt,
    required this.hasInvoice,
  });

  factory FinancialTransaction.fromJson(Map<String, dynamic> json) {
    int safeInt(dynamic value) {
      if (value is int) return value;
      if (value is String) {
        final parsed = int.tryParse(value);
        return parsed ?? 0;
      }
      if (value is double) return value.toInt();
      return 0;
    }

    double safeDouble(dynamic value) {
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) {
        final parsed = double.tryParse(value);
        return parsed ?? 0.0;
      }
      return 0.0;
    }

    String safeString(dynamic value) {
      if (value == null) return '';
      return value.toString().trim();
    }

    DateTime safeDateTime(dynamic value) {
      if (value == null) return DateTime.now();
      try {
        if (value is DateTime) return value;
        if (value is String) {
          final parsed = DateTime.tryParse(value);
          return parsed ?? DateTime.now();
        }
        return DateTime.now();
      } catch (e) {
        return DateTime.now();
      }
    }

    final fromUser =
        json['from_user'] is Map<String, dynamic> ? json['from_user'] : {};
    final toUser =
        json['to_user'] is Map<String, dynamic> ? json['to_user'] : {};
    final tender = json['tender'] is Map<String, dynamic> ? json['tender'] : {};

    // ✅ استخراج رابط الإيصال من عدة مصادر
    String? receiptUrl;
    if (json['receipt_url'] != null) {
      receiptUrl = json['receipt_url'].toString();
    } else if (json['bank_receipt'] != null) {
      receiptUrl = json['bank_receipt'].toString();
    } else if (json['payment_proof'] != null) {
      receiptUrl = json['payment_proof'].toString();
    }

    return FinancialTransaction(
      id: safeInt(json['id']),
      tenderId: safeInt(json['tender_id']),
      tenderTitle:
          tender['title']?.toString() ?? json['tender_title']?.toString(),
      fromUserId: safeInt(json['from_user_id']),
      fromUserName:
          fromUser['name']?.toString() ?? safeString(json['from_user_name']),
      toUserId: safeInt(json['to_user_id']),
      toUserName:
          toUser['name']?.toString() ?? safeString(json['to_user_name']),
      amount: safeDouble(json['amount']),
      platformFee: safeDouble(
          json['platform_fee_company'] ?? json['platform_fee'] ?? 0.0),
      netAmount: safeDouble(json['net_amount'] ?? json['amount']),
      type: safeString(json['type']),
      status: _parseStatus(safeString(json['status'])),
      bankReference: json['bank_reference']?.toString(),
      bankReceipt: json['bank_receipt']?.toString(),
      receiptUrl: receiptUrl, // ✅ تم إضافة هذا الحقل
      notes: json['notes']?.toString(),
      confirmedAt: json['confirmed_at'] != null
          ? safeDateTime(json['confirmed_at'])
          : null,
      createdAt: safeDateTime(json['created_at']),
      hasInvoice: json['has_invoice'] == true ||
          json['has_invoice'] == 1 ||
          json['invoice_id'] != null,
    );
  }

  static TransactionStatus _parseStatus(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return TransactionStatus.confirmed;
      case 'completed':
        return TransactionStatus.completed;
      case 'cancelled':
        return TransactionStatus.cancelled;
      case 'rejected':
        return TransactionStatus.rejected;
      default:
        return TransactionStatus.pending;
    }
  }

  String get statusText {
    switch (status) {
      case TransactionStatus.pending:
        return 'قيد الانتظار';
      case TransactionStatus.confirmed:
        return 'تم التأكيد';
      case TransactionStatus.completed:
        return 'مكتمل';
      case TransactionStatus.cancelled:
        return 'ملغي';
      case TransactionStatus.rejected:
        return 'مرفوض';
    }
  }

  Color get statusColor {
    switch (status) {
      case TransactionStatus.pending:
        return Colors.orange;
      case TransactionStatus.confirmed:
        return const Color(0xFF0F5392);
      case TransactionStatus.completed:
        return Colors.green;
      case TransactionStatus.cancelled:
        return Colors.grey;
      case TransactionStatus.rejected:
        return Colors.red;
    }
  }

  String get typeText {
    switch (type) {
      case 'deposit':
        return 'وديعة مناقصة';
      case 'payment':
        return 'دفعة لمزود';
      case 'refund':
        return 'استرداد';
      case 'commission':
        return 'عمولة المنصة';
      default:
        return 'معاملة';
    }
  }

  @override
  String toString() {
    return 'FinancialTransaction{id: $id, amount: $amount, type: $type, status: $status}';
  }
}
