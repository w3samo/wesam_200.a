// lib/shared/models/user_model.dart
import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? companyName;
  final String userType;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.companyName,
    required this.userType,
    this.createdAt,
    this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    int safeInt(dynamic value) =>
        value is int ? value : int.tryParse(value.toString()) ?? 0;

    String safeString(dynamic value) =>
        value?.toString() ?? '';

    return UserModel(
      id: safeInt(json['id']),
      name: safeString(json['name']),
      email: safeString(json['email']),
      phone: json['phone']?.toString(),
      companyName: json['company_name']?.toString(),
      userType: safeString(json['user_type']),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      if (phone != null) 'phone': phone,
      if (companyName != null) 'company_name': companyName,
      'user_type': userType,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }

  bool get isProvider => userType == 'provider';
  bool get isCompany => userType == 'company';
  bool get isAdmin => userType == 'admin';

  @override
  List<Object?> get props => [id, email, userType];
}