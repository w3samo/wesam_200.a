// shared/models/invoice_model.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Invoice {
  final int id;
  final String invoiceNumber;
  final int tenderId;
  final String tenderTitle;
  final String providerName;
  final String companyName;
  final double amount;
  final double commission;
  final double netAmount;
  final String status; // pending, paid, cancelled
  final DateTime? dueDate;
  final DateTime? paidAt;
  final DateTime createdAt;

  Invoice({
    required this.id,
    required this.invoiceNumber,
    required this.tenderId,
    required this.tenderTitle,
    required this.providerName,
    required this.companyName,
    required this.amount,
    required this.commission,
    required this.netAmount,
    required this.status,
    this.dueDate,
    this.paidAt,
    required this.createdAt,
  });

  factory Invoice.fromJson(Map<String, dynamic> json) {
    return Invoice(
      id: json['id'],
      invoiceNumber: json['invoice_number'] ?? 'INV-${json['id']}',
      tenderId: json['tender_id'],
      tenderTitle: json['tender_title'] ?? 'ظ…ظ†ط§ظ‚طµط© #${json['tender_id']}',
      providerName: json['provider_name'] ?? 'ظ…ط²ظˆط¯',
      companyName: json['company_name'] ?? 'ط·ط§ظ„ط¨ ط®ط¯ظ…ط©',
      amount: (json['amount'] ?? 0).toDouble(),
      commission: (json['commission'] ?? 0).toDouble(),
      netAmount: (json['net_amount'] ?? 0).toDouble(),
      status: json['status'] ?? 'pending',
      dueDate:
          json['due_date'] != null ? DateTime.parse(json['due_date']) : null,
      paidAt: json['paid_at'] != null ? DateTime.parse(json['paid_at']) : null,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  String get formattedAmount => '${amount.toStringAsFixed(0)} شيكل';
  String get formattedCommission => '${commission.toStringAsFixed(0)} شيكل';
  String get formattedNetAmount => '${netAmount.toStringAsFixed(0)} شيكل';
  String get formattedDueDate => dueDate != null
      ? DateFormat('yyyy-MM-dd').format(dueDate!)
      : 'ط؛ظٹط± ظ…ط­ط¯ط¯';
  String get formattedCreatedAt => DateFormat('yyyy-MM-dd').format(createdAt);
  String get formattedPaidAt =>
      paidAt != null ? DateFormat('yyyy-MM-dd HH:mm').format(paidAt!) : '-';

  String get arabicStatus {
    switch (status) {
      case 'pending':
        return 'ظ…ط¹ظ„ظ‚ط©';
      case 'paid':
        return 'ظ…ط¯ظپظˆط¹ط©';
      case 'cancelled':
        return 'ظ…ظ„ط؛ط§ط©';
      default:
        return 'ط؛ظٹط± ظ…ط¹ط±ظˆظپ';
    }
  }

  Color get statusColor {
    switch (status) {
      case 'pending':
        return const Color(0xFFFFA726); // Orange
      case 'paid':
        return const Color(0xFF4CAF50); // Green
      case 'cancelled':
        return const Color(0xFFF44336); // Red
      default:
        return const Color(0xFF9E9E9E); // Grey
    }
  }
}
