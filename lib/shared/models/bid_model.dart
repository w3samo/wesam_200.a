import 'package:equatable/equatable.dart';
import 'tender_model.dart'; // استيراد TenderModel

class User {
  final int id;
  final String name;
  final String? email;
  final String? phone;
  final String? companyName;
  final bool isVerified;

  User({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    this.companyName,
    this.isVerified = false,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    final certificationStatus =
        json['certification_status']?.toString().toLowerCase();
    final verifiedRaw = json['is_verified'];
    final certifiedRaw = json['is_certified'];
    final isVerified = verifiedRaw == true ||
        verifiedRaw == 1 ||
        certifiedRaw == true ||
        certifiedRaw == 1 ||
        certificationStatus == 'approved' ||
        certificationStatus == 'verified';

    return User(
      id: json['id'] as int? ?? 0,
      name: json['name']?.toString() ?? 'غير معروف',
      email: json['email']?.toString(),
      phone: json['phone']?.toString(),
      companyName: json['company_name']?.toString(),
      isVerified: isVerified,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'company_name': companyName,
        'is_verified': isVerified,
      };
}

class BidModel extends Equatable {
  final int id;
  final int tenderId;
  final int userId;
  final double financialAmount;
  final int durationDays;
  final String proposal;
  final String technicalProposal;
  final String notes;
  final String status;
  final String? currency;
  final DateTime createdAt;
  final DateTime updatedAt;
  final User? user;
  final TenderModel? tender;
  final bool? isSelected;
  final bool? isWinning;

  const BidModel({
    required this.id,
    required this.tenderId,
    required this.userId,
    required this.financialAmount,
    required this.durationDays,
    required this.proposal,
    required this.technicalProposal,
    required this.notes,
    required this.status,
    this.currency,
    required this.createdAt,
    required this.updatedAt,
    this.user,
    this.tender,
    this.isSelected,
    this.isWinning,
  });
// أضف هذه الدالة داخل class BidModel
  BidModel copyWith({
    int? id,
    int? tenderId,
    int? userId,
    double? financialAmount,
    int? durationDays,
    String? proposal,
    String? technicalProposal,
    String? notes,
    String? status,
    String? currency,
    DateTime? createdAt,
    DateTime? updatedAt,
    User? user,
    TenderModel? tender,
    bool? isSelected,
    bool? isWinning,
  }) {
    return BidModel(
      id: id ?? this.id,
      tenderId: tenderId ?? this.tenderId,
      userId: userId ?? this.userId,
      financialAmount: financialAmount ?? this.financialAmount,
      durationDays: durationDays ?? this.durationDays,
      proposal: proposal ?? this.proposal,
      technicalProposal: technicalProposal ?? this.technicalProposal,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      currency: currency ?? this.currency,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      user: user ?? this.user,
      tender: tender ?? this.tender,
      isSelected: isSelected ?? this.isSelected,
      isWinning: isWinning ?? this.isWinning,
    );
  }

  factory BidModel.fromJson(Map<String, dynamic> json) {
    // دوال مساعدة
    int safeInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is double) return value.toInt();
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    double safeDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    DateTime safeDateTime(dynamic value) {
      if (value == null) return DateTime.now();
      if (value is DateTime) return value;
      if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
      return DateTime.now();
    }

    return BidModel(
      id: safeInt(json['id']),
      tenderId: safeInt(json['tender_id']),
      userId: safeInt(json['user_id']),
      financialAmount: safeDouble(json['financial_amount']),
      durationDays: safeInt(json['duration_days']),
      proposal: json['proposal']?.toString() ?? '',
      technicalProposal: json['technical_proposal']?.toString() ??
          json['proposal']?.toString() ??
          '',
      notes: json['notes']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      currency:
          json['currency']?.toString() ?? json['currency_type']?.toString(),
      createdAt: safeDateTime(json['created_at']),
      updatedAt: safeDateTime(json['updated_at']),
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      tender:
          json['tender'] != null ? TenderModel.fromJson(json['tender']) : null,
      isSelected: json['is_selected'] as bool? ?? false,
      isWinning: json['is_winning'] as bool? ??
          json['status'] == 'accepted' || json['status'] == 'awarded',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'tender_id': tenderId,
        'user_id': userId,
        'financial_amount': financialAmount,
        'duration_days': durationDays,
        'proposal': proposal,
        'technical_proposal': technicalProposal,
        'notes': notes,
        'status': status,
        'currency': currency,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
        'user': user?.toJson(),
        'tender': tender?.toJson(),
        'is_selected': isSelected,
        'is_winning': isWinning,
      };

  // Getters للتحقق من الحالة
  bool get isPending => status == 'pending';
  bool get isAccepted => status == 'accepted';
  bool get isRejected => status == 'rejected';
  bool get isAwarded => status == 'awarded';
  bool get isWinningBid => isWinning == true || status == 'awarded';

  @override
  List<Object?> get props => [
        id,
        tenderId,
        userId,
        financialAmount,
        durationDays,
        proposal,
        technicalProposal,
        notes,
        status,
        currency,
        createdAt,
        updatedAt,
        user,
        tender,
        isSelected,
        isWinning,
      ];
}
