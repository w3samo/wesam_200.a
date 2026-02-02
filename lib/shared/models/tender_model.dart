import 'package:equatable/equatable.dart';

class TenderModel extends Equatable {
  final int id;
  final String title;
  final String description;
  final int categoryId;
  final String? categoryName;
  final double budget;
  final String location;
  final String status;
  final int companyId;
  final String? companyName;
  final DateTime closingDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? bidsCount;
  final String? closingDateString;

  const TenderModel({
    required this.id,
    required this.title,
    required this.description,
    required this.categoryId,
    this.categoryName,
    required this.budget,
    required this.location,
    required this.status,
    required this.companyId,
    this.companyName,
    required this.closingDate,
    this.createdAt,
    this.updatedAt,
    this.bidsCount,
    this.closingDateString,
  });

  factory TenderModel.fromJson(Map<String, dynamic> json) {
    try {
      // معالجة تاريخ الإغلاق
      DateTime closingDate;
      try {
        closingDate = DateTime.parse(json['closing_date']?.toString() ??
            DateTime.now().add(const Duration(days: 30)).toString());
      } catch (e) {
        closingDate = DateTime.now().add(const Duration(days: 30));
      }

      // معالجة الميزانية
      double budget;
      if (json['budget'] is String) {
        budget = double.tryParse(json['budget']) ?? 0.0;
      } else {
        budget = (json['budget'] ?? 0).toDouble();
      }

      // الحصول على اسم التصنيف
      String? categoryName;
      if (json['category'] is Map) {
        categoryName = json['category']['name_ar'] ??
            json['category']['name'] ??
            json['category']['name_en'];
      } else {
        categoryName = json['category_name']?.toString();
      }

      // الحصول على اسم الشركة
      String? companyName;
      if (json['company'] is Map) {
        companyName = json['company']['name']?.toString();
      } else {
        companyName = json['company_name']?.toString();
      }

      return TenderModel(
        id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
        title: json['title']?.toString() ?? 'بدون عنوان',
        description: json['description']?.toString() ?? '',
        categoryId: json['category_id'] is int ?
        json['category_id'] :
        int.tryParse(json['category_id']?.toString() ?? '0') ?? 0,
        categoryName: categoryName,
        budget: budget,
        location: json['location']?.toString() ?? 'غير محدد',
        status: (json['status']?.toString() ?? 'open').toLowerCase(),
        companyId: json['company_id'] is int ?
        json['company_id'] :
        int.tryParse(json['company_id']?.toString() ?? '0') ?? 0,
        companyName: companyName,
        closingDate: closingDate,
        createdAt: json['created_at'] != null ?
        DateTime.tryParse(json['created_at'].toString()) :
        null,
        updatedAt: json['updated_at'] != null ?
        DateTime.tryParse(json['updated_at'].toString()) :
        null,
        bidsCount: json['bids_count'] is int ?
        json['bids_count'] :
        int.tryParse(json['bids_count']?.toString() ?? '0') ?? 0,
        closingDateString: json['closing_date']?.toString(),
      );
    } catch (e) {
      print('❌ خطأ في TenderModel.fromJson: $e');
      print('📄 JSON المسبب: $json');

      // إرجاع نموذج افتراضي في حالة الخطأ
      return TenderModel(
        id: 0,
        title: 'خطأ في تحميل البيانات',
        description: 'تعذر تحميل بيانات المناقصة',
        categoryId: 1,
        budget: 0.0,
        location: 'غير محدد',
        status: 'error',
        companyId: 0,
        closingDate: DateTime.now(),
      );
    }
  }
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category_id': categoryId,
      'budget': budget,
      'location': location,
      'status': status,
      'company_id': companyId,
      'closing_date': closingDate.toIso8601String(),
      'bids_count': bidsCount,
    };
  }

  bool get isOpen => status == 'open';
  bool get isClosed => status == 'closed';
  bool get isInProgress => status == 'in_progress';
  bool get isCompleted => status == 'completed';
  bool get isActive => status == 'active' || status == 'open';

  int get daysLeft {
    final now = DateTime.now();
    final difference = closingDate.difference(now);
    return difference.inDays.clamp(0, 999);
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        categoryId,
        budget,
        location,
        status,
        companyId,
        closingDate,
        bidsCount,
      ];
}