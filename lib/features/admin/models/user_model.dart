// lib/features/admin/models/user_model.dart
import 'package:flutter/material.dart';

enum UserStatus { active, pending, blocked, suspended }

class AdminUser {
  final int id;
  final String name;
  final String email;
  final String phone;
  final String type; // 'admin', 'company', 'provider'
  final bool isVerified;
  final String? verificationToken;
  final DateTime createdAt;
  final DateTime updatedAt;
  final UserStatus status;
  final int tenderCount;
  final int bidCount;
  final double? rating;

  AdminUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.type,
    required this.isVerified,
    this.verificationToken,
    required this.createdAt,
    required this.updatedAt,
    required this.status,
    required this.tenderCount,
    required this.bidCount,
    this.rating,
  });

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    int safeInt(dynamic value) {
      if (value is int) return value;
      if (value is String) {
        final parsed = int.tryParse(value);
        return parsed ?? 0;
      }
      return 0;
    }

    String safeString(dynamic value) {
      if (value == null) return '';
      return value.toString().trim();
    }

    bool safeBool(dynamic value) {
      if (value is bool) return value;
      if (value is int) return value == 1;
      if (value is String) {
        return value.toLowerCase() == 'true' || value == '1';
      }
      return false;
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

    UserStatus safeStatus(dynamic value) {
      final statusStr = safeString(value);
      switch (statusStr) {
        case 'active':
          return UserStatus.active;
        case 'blocked':
          return UserStatus.blocked;
        case 'suspended':
          return UserStatus.suspended;
        default:
          return UserStatus.pending;
      }
    }

    double? safeDouble(dynamic value) {
      if (value == null) return null;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) {
        final parsed = double.tryParse(value);
        return parsed;
      }
      return null;
    }

    // تقدير الحالة من البيانات المتاحة
    bool isActive = json['is_active'] ?? true;
    bool isBlocked = json['is_blocked'] ?? false;

    UserStatus userStatus;
    if (isBlocked) {
      userStatus = UserStatus.blocked;
    } else if (!isActive) {
      userStatus = UserStatus.suspended;
    } else {
      userStatus = UserStatus.active;
    }

    return AdminUser(
      id: safeInt(json['id']),
      name: safeString(json['name']),
      email: safeString(json['email']),
      phone: safeString(json['phone']),
      type: safeString(json['type']),
      isVerified: safeBool(json['is_verified']),
      verificationToken: json['verification_token']?.toString(),
      createdAt: safeDateTime(json['created_at']),
      updatedAt: safeDateTime(json['updated_at']),
      status: userStatus,
      tenderCount: safeInt(json['tender_count'] ?? json['tenders_count'] ?? 0),
      bidCount: safeInt(json['bid_count'] ?? json['bids_count'] ?? 0),
      rating: safeDouble(json['rating']),
    );
  }

  // خصائص مساعدة للعرض
  Color get typeColor {
    switch (type) {
      case 'admin':
        return Colors.purple;
      case 'company':
        return Colors.blue;
      case 'provider':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String get typeText {
    switch (type) {
      case 'admin':
        return 'مدير النظام';
      case 'company':
        return 'شركة';
      case 'provider':
        return 'مزود';
      default:
        return 'مستخدم';
    }
  }

  String get statusText {
    switch (status) {
      case UserStatus.active:
        return 'نشط';
      case UserStatus.pending:
        return 'قيد المراجعة';
      case UserStatus.blocked:
        return 'محظور';
      case UserStatus.suspended:
        return 'موقوف';
    }
  }

  Color get statusColor {
    switch (status) {
      case UserStatus.active:
        return Colors.green;
      case UserStatus.pending:
        return Colors.orange;
      case UserStatus.blocked:
        return Colors.red;
      case UserStatus.suspended:
        return Colors.grey;
    }
  }

  // خصائص للتوافق مع الشاشة
  String? get companyName {
    if (type == 'company') {
      return name;
    }
    return null;
  }

  String? get businessName {
    if (type == 'provider') {
      return name;
    }
    return null;
  }

  bool get hasProfile => true;

  @override
  String toString() {
    return 'AdminUser{id: $id, name: $name, email: $email, type: $type, tenderCount: $tenderCount, bidCount: $bidCount}';
  }
}

// enum لـ UserType للفلترة
enum UserType {
  company,
  provider,
  admin,
  all,
}

class UserFilter {
  final UserType? userType;
  final UserStatus? status;
  final bool? isVerified;
  final String? search;
  final String? dateFrom;
  final String? dateTo;

  UserFilter({
    this.userType,
    this.status,
    this.isVerified,
    this.search,
    this.dateFrom,
    this.dateTo,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};

    if (userType != null && userType != UserType.all) {
      data['type'] = userType!.name;
    }

    if (status != null) {
      data['status'] = status.toString().split('.').last;
    }

    if (isVerified != null) {
      data['is_verified'] = isVerified! ? 1 : 0;
    }

    if (search != null && search!.isNotEmpty) {
      data['search'] = search;
    }

    if (dateFrom != null) {
      data['date_from'] = dateFrom;
    }

    if (dateTo != null) {
      data['date_to'] = dateTo;
    }

    return data;
  }
}