// lib/shared/models/bid_model.dart
import 'package:equatable/equatable.dart';
import 'tender_model.dart';
import 'user_model.dart';

class BidModel extends Equatable {
  final int id;
  final int tenderId;
  final TenderModel? tender;
  final int userId;
  final UserModel? user;
  final double financialAmount;
  final String technicalProposal;
  final int durationDays;
  final String? notes;
  final bool isSelected;
  final DateTime createdAt;
  final DateTime updatedAt;

  const BidModel({
    required this.id,
    required this.tenderId,
    this.tender,
    required this.userId,
    this.user,
    required this.financialAmount,
    required this.technicalProposal,
    required this.durationDays,
    this.notes,
    required this.isSelected,
    required this.createdAt,
    required this.updatedAt,
  });

  // دالة مساعدة للتحويل الآمن إلى int
  static int _safeInt(dynamic value, [int defaultValue = 0]) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    if (value is String) {
      final parsed = int.tryParse(value);
      return parsed ?? defaultValue;
    }
    if (value is double) return value.toInt();
    if (value is num) return value.toInt();
    return defaultValue;
  }

  // دالة مساعدة للتحويل الآمن إلى double
  static double _safeDouble(dynamic value, [double defaultValue = 0.0]) {
    if (value == null) return defaultValue;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      final cleanValue = value.replaceAll(',', '').trim();
      final parsed = double.tryParse(cleanValue);
      return parsed ?? defaultValue;
    }
    if (value is num) return value.toDouble();
    return defaultValue;
  }

  // دالة مساعدة للتحويل الآمن إلى String
  static String _safeString(dynamic value, [String defaultValue = '']) {
    if (value == null) return defaultValue;
    return value.toString();
  }

  // دالة مساعدة للتحويل الآمن إلى bool
  static bool _safeBool(dynamic value, [bool defaultValue = false]) {
    if (value == null) return defaultValue;
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1';
    }
    return defaultValue;
  }

  // دالة مساعدة للتحويل الآمن إلى DateTime
  static DateTime _safeDateTime(dynamic value, [DateTime? defaultValue]) {
    if (value == null) return defaultValue ?? DateTime.now();
    if (value is DateTime) return value;
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      return parsed ?? defaultValue ?? DateTime.now();
    }
    return defaultValue ?? DateTime.now();
  }

  factory BidModel.fromJson(Map<String, dynamic> json) {
    return BidModel(
      id: _safeInt(json['id']),
      tenderId: _safeInt(json['tender_id']),
      tender: json['tender'] != null && json['tender'] is Map<String, dynamic>
          ? TenderModel.fromJson(json['tender'] as Map<String, dynamic>)
          : null,
      userId: _safeInt(json['user_id']),
      user: json['user'] != null && json['user'] is Map<String, dynamic>
          ? UserModel.fromJson(json['user'] as Map<String, dynamic>)
          : null,
      financialAmount: _safeDouble(json['financial_amount']),
      technicalProposal: _safeString(json['technical_proposal']),
      durationDays: _safeInt(json['duration_days']),
      notes: json['notes'] != null ? _safeString(json['notes']) : null,
      isSelected: _safeBool(json['is_selected']),
      createdAt: _safeDateTime(json['created_at']),
      updatedAt: _safeDateTime(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tender_id': tenderId,
      'user_id': userId,
      'financial_amount': financialAmount,
      'technical_proposal': technicalProposal,
      'duration_days': durationDays,
      'notes': notes,
      'is_selected': isSelected,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      if (tender != null) 'tender': tender!.toJson(),
      if (user != null) 'user': user!.toJson(),
    };
  }

  String get status => isSelected ? 'accepted' : 'pending';
  bool get isPending => !isSelected;
  bool get isAccepted => isSelected;

  @override
  List<Object?> get props => [
    id,
    tenderId,
    userId,
    financialAmount,
    isSelected,
    createdAt,
  ];
}