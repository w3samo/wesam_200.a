import 'package:tenders_platform/core/constants/app_constants.dart';

// lib/shared/models/document_model.dart

import 'package:flutter/material.dart';

class Document {
  final int id;
  final int userId;
  final String type;
  final String documentType;
  final String filePath;
  final String fileName;
  final int fileSize;
  final String status;
  final String? notes;
  final DateTime? reviewDate;
  final String? reviewerName;
  final DateTime createdAt;
  final DateTime updatedAt;

  Document({
    required this.id,
    required this.userId,
    required this.type,
    required this.documentType,
    required this.filePath,
    required this.fileName,
    required this.fileSize,
    required this.status,
    this.notes,
    this.reviewDate,
    this.reviewerName,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Document.fromJson(Map<String, dynamic> json) {
    return Document(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      type: json['type'] as String,
      documentType: json['document_type'] as String,
      filePath: json['file_path'] as String,
      fileName: json['file_name'] as String,
      fileSize: json['file_size'] as int,
      status: json['status'] as String,
      notes: json['notes'],
      reviewDate: json['reviewed_at'] != null
          ? DateTime.parse(json['reviewed_at'])
          : null,
      reviewerName: json['reviewed_by_name'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'type': type,
      'document_type': documentType,
      'file_path': filePath,
      'file_name': fileName,
      'file_size': fileSize,
      'status': status,
      'notes': notes,
      'reviewed_at': reviewDate?.toIso8601String(),
      'reviewed_by_name': reviewerName,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // خصائص مساعدة
  String get fileSizeFormatted {
    if (fileSize < 1024) {
      return '$fileSize B';
    } else if (fileSize < 1024 * 1024) {
      return '${(fileSize / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
  }

  String get formattedDate {
    return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
  }

  String get statusText {
    switch (status) {
      case 'pending':
        return 'قيد المراجعة';
      case 'approved':
        return 'مقبول';
      case 'rejected':
        return 'مرفوض';
      default:
        return status;
    }
  }

  Color get statusColor {
    switch (status) {
      case 'approved':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData get statusIcon {
    switch (status) {
      case 'approved':
        return Icons.check_circle;
      case 'pending':
        return Icons.pending;
      case 'rejected':
        return Icons.cancel;
      default:
        return Icons.description;
    }
  }

  String get typeText {
    switch (type) {
      case 'certification':
        return 'وثائق تصديق';
      case 'legal':
        return 'وثائق قانونية';
      case 'financial':
        return 'وثائق مالية';
      case 'identity':
        return 'وثائق هوية';
      default:
        return type;
    }
  }

  String get documentTypeText {
    switch (documentType) {
      case 'id_card':
        return 'بطاقة هوية';
      case 'commercial_license':
        return 'رخصة تجارية';
      case 'tax_card':
        return 'بطاقة ضريبية';
      case 'certificate':
        return 'شهادة';
      case 'bank_statement':
        return 'كشف حساب بنكي';
      case 'company_registration':
        return 'سجل تجاري';
      case 'experience_certificate':
        return 'شهادة خبرة';
      default:
        return documentType;
    }
  }

  // التحقق مما إذا كان الملف صورة
  bool get isImage {
    final ext = fileName.toLowerCase().split('.').last;
    return ['jpg', 'jpeg', 'png', 'gif', 'bmp'].contains(ext);
  }

  // التحقق مما إذا كان الملف PDF
  bool get isPdf {
    return fileName.toLowerCase().endsWith('.pdf');
  }

  // الحصول على رابط العرض
  String get displayUrl {
    if (filePath.startsWith('http')) return filePath;
    final clean = filePath.startsWith('/') ? filePath.substring(1) : filePath;
    return '${AppConstants.baseUrl}/storage/$clean';
  }
}
