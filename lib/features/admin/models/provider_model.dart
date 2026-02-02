// في lib/features/admin/models/provider_model.dart
class PendingProvider {
  final int id;
  final String name;
  final String email;
  final String phone;
  final String businessName;
  final String? specialization;
  final DateTime createdAt;
  final int userId;
  final bool isCertified;
  final String? rating;
  final int totalProjects;
  final Map<String, dynamic>? userData;
  final int documentCount;

  PendingProvider({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.businessName,
    this.specialization,
    required this.createdAt,
    required this.userId,
    this.isCertified = false,
    this.rating,
    this.totalProjects = 0,
    this.userData,
    required this.documentCount,
  });

  factory PendingProvider.fromJson(Map<String, dynamic> json) {
    // طباعة JSON الكامل لفهم الهيكل
    print('\n📋 =========== JSON للتحقق ===========');
    json.forEach((key, value) {
      if (value != null) {
        print('   $key: $value (${value.runtimeType})');
      }
    });
    print('====================================\n');

    int safeInt(dynamic value) {
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      if (value is double) return value.toInt();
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

    // استخراج بيانات المستخدم
    final Map<String, dynamic>? userData =
    (json['user'] is Map<String, dynamic>)
        ? Map<String, dynamic>.from(json['user'] as Map<String, dynamic>)
        : null;

    // البحث البسيط عن عدد المستندات
    int documentsCount = 0;

    // طريقة بسيطة للبحث في جميع المستويات
    dynamic findDocumentsCount(Map<String, dynamic> data) {
      // قائمة بأسماء الحقول المحتملة
      final possibleFields = [
        'documents_count',
        'documentsCount',
        'document_count',
        'documentCount',
        'total_documents',
        'totalDocuments',
        'docs_count',
        'docsCount'
      ];

      for (final field in possibleFields) {
        if (data.containsKey(field) && data[field] != null) {
          print('✅ وجدت حقل $field: ${data[field]}');
          return data[field];
        }
      }

      // البحث في مصفوفة documents
      if (data.containsKey('documents') && data['documents'] is List) {
        final count = (data['documents'] as List).length;
        print('✅ وجدت مصفوفة documents بطول: $count');
        return count;
      }

      return null;
    }

    // البحث في json الرئيسي
    final countFromJson = findDocumentsCount(json);
    if (countFromJson != null) {
      documentsCount = safeInt(countFromJson);
    } else if (userData != null) {
      // البحث في userData
      final countFromUserData = findDocumentsCount(userData);
      if (countFromUserData != null) {
        documentsCount = safeInt(countFromUserData);
      }
    }

    print('🎯 القيمة النهائية لـ documentCount: $documentsCount');

    return PendingProvider(
      id: safeInt(json['id'] ?? json['user_id'] ?? 0),
      name: safeString(json['name'] ?? userData?['name'] ?? 'غير معروف'),
      email: safeString(json['email'] ?? userData?['email'] ?? ''),
      phone: safeString(json['phone'] ?? userData?['phone'] ?? ''),
      businessName: safeString(json['business_name'] ?? 'بدون اسم'),
      specialization: json['specialization']?.toString(),
      createdAt: safeDateTime(json['created_at'] ?? DateTime.now().toString()),
      userId: safeInt(json['user_id'] ?? userData?['id'] ?? 0),
      isCertified: safeBool(json['is_certified'] ?? false),
      rating: json['rating']?.toString(),
      totalProjects: safeInt(json['total_projects'] ?? 0),
      userData: userData,
      documentCount: documentsCount,
    );
  }
  bool get hasCertificationRequest => !isCertified;

  @override
  String toString() {
    return 'PendingProvider{id: $id, name: "$name", businessName: "$businessName", documentCount: $documentCount}';
  }
}// تحديث نموذج ProviderDocument أيضاً
class ProviderDocument {
  final int id;
  final String type;
  final String documentType;
  final String fileName;
  final String filePath;
  final int fileSize;
  final String status;
  final String? notes;
  final DateTime createdAt;
  final int userId;

  ProviderDocument({
    required this.id,
    required this.type,
    required this.documentType,
    required this.fileName,
    required this.filePath,
    required this.fileSize,
    required this.status,
    this.notes,
    required this.createdAt,
    required this.userId,
  });

  factory ProviderDocument.fromJson(Map<String, dynamic> json) {
    int safeInt(dynamic value) {
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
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

    return ProviderDocument(
      id: safeInt(json['id']),
      type: safeString(json['type'] ?? 'certification'),
      documentType: safeString(json['document_type'] ?? 'unknown'),
      fileName: safeString(json['file_name']),
      filePath: safeString(json['file_path']),
      fileSize: safeInt(json['file_size']),
      status: safeString(json['status'] ?? 'pending'),
      notes: json['notes']?.toString(),
      createdAt: safeDateTime(json['created_at']),
      userId: safeInt(json['user_id']),
    );
  }

  String get documentTypeText {
    switch (documentType) {
      case 'id_card': return 'بطاقة هوية';
      case 'commercial_license': return 'سجل تجاري';
      case 'tax_card': return 'بطاقة ضريبية';
      case 'bank_statement': return 'كشف حساب بنكي';
      case 'certificate': return 'شهادة مهنية';
      default: return 'مستند آخر';
    }
  }
}
