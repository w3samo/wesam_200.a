// lib/shared/models/notification_model.dart
import 'dart:convert';

import 'package:equatable/equatable.dart';

class NotificationModel extends Equatable {
  final int id;
  final String title;
  final String message;
  final String type; // system, alert, reminder, promotion, payment, tender
  final bool isRead;
  final DateTime createdAt;
  final DateTime? readAt;
  final int? userId;
  final int? tenderId;
  final int? bidId;
  final int? paymentId;
  final Map<String, dynamic>? data;
  final String? sentVia; // system, email, push, sms

  const NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    required this.createdAt,
    this.readAt,
    this.userId,
    this.tenderId,
    this.bidId,
    this.paymentId,
    this.data,
    this.sentVia,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    print('📦 بناء NotificationModel من JSON: $json');

    // تحديد id
    final id = json['id'] as int? ?? int.tryParse(json['id']?.toString() ?? '0') ?? 0;

    // تحديد isRead
    final bool isRead;
    if (json['is_read'] != null) {
      isRead = json['is_read'] == true;
    } else if (json['read_at'] != null) {
      isRead = true;
    } else {
      isRead = false;
    }

    // تحديد createdAt
    DateTime createdAt;
    try {
      createdAt = DateTime.parse(json['created_at']?.toString() ??
          json['createdAt']?.toString() ??
          DateTime.now().toIso8601String());
    } catch (e) {
      print('⚠️ خطأ في تحويل التاريخ: $e');
      createdAt = DateTime.now();
    }

    // تحديد readAt
    DateTime? readAt;
    try {
      if (json['read_at'] != null && json['read_at'].toString().isNotEmpty) {
        readAt = DateTime.parse(json['read_at'].toString());
      }
    } catch (e) {
      print('⚠️ خطأ في تحويل read_at: $e');
    }

    // تحديد type
    final type = json['type']?.toString() ?? 'system';

    // تحديد data
    Map<String, dynamic>? data;
    if (json['data'] != null) {
      if (json['data'] is Map<String, dynamic>) {
        data = json['data'] as Map<String, dynamic>;
      } else if (json['data'] is String && json['data'].toString().isNotEmpty) {
        try {
          data = jsonDecode(json['data'].toString());
        } catch (e) {
          data = {'raw': json['data'].toString()};
        }
      }
    }

    // استخراج tenderId, bidId, paymentId من data
    int? tenderId;
    int? bidId;
    int? paymentId;

    if (data != null) {
      tenderId = data['tender_id'] as int?;
      bidId = data['bid_id'] as int?;
      paymentId = data['payment_id'] as int?;
    }

    return NotificationModel(
      id: id,
      title: json['title']?.toString() ?? 'لا عنوان',
      message: json['message']?.toString() ?? json['body']?.toString() ?? '',
      type: type,
      isRead: isRead,
      createdAt: createdAt,
      readAt: readAt,
      userId: json['user_id'] as int?,
      tenderId: tenderId,
      bidId: bidId,
      paymentId: paymentId,
      data: data,
      sentVia: json['sent_via']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'type': type,
      'is_read': isRead,
      'created_at': createdAt.toIso8601String(),
      if (readAt != null) 'read_at': readAt!.toIso8601String(),
      if (userId != null) 'user_id': userId,
      if (tenderId != null) 'tender_id': tenderId,
      if (bidId != null) 'bid_id': bidId,
      if (paymentId != null) 'payment_id': paymentId,
      if (data != null) 'data': data,
      if (sentVia != null) 'sent_via': sentVia,
    };
  }

  NotificationModel copyWith({
    int? id,
    String? title,
    String? message,
    String? type,
    bool? isRead,
    DateTime? createdAt,
    DateTime? readAt,
    int? userId,
    int? tenderId,
    int? bidId,
    int? paymentId,
    Map<String, dynamic>? data,
    String? sentVia,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      readAt: readAt ?? this.readAt,
      userId: userId ?? this.userId,
      tenderId: tenderId ?? this.tenderId,
      bidId: bidId ?? this.bidId,
      paymentId: paymentId ?? this.paymentId,
      data: data ?? this.data,
      sentVia: sentVia ?? this.sentVia,
    );
  }

  String get formattedTime {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inSeconds < 60) {
      return 'الآن';
    } else if (difference.inMinutes < 60) {
      return 'قبل ${difference.inMinutes} دقيقة';
    } else if (difference.inHours < 24) {
      return 'قبل ${difference.inHours} ساعة';
    } else if (difference.inDays < 7) {
      return 'قبل ${difference.inDays} يوم';
    } else {
      return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
    }
  }

  String get typeText {
    switch (type) {
      case 'tender':
        return 'مناقصة';
      case 'bid':
        return 'عرض';
      case 'payment':
        return 'دفع';
      case 'alert':
        return 'تنبيه';
      case 'reminder':
        return 'تذكير';
      case 'promotion':
        return 'ترويج';
      default:
        return 'نظام';
    }
  }

  @override
  List<Object?> get props => [
    id,
    title,
    message,
    type,
    isRead,
    createdAt,
    readAt,
    userId,
    tenderId,
    bidId,
  ];
}