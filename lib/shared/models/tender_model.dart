import 'package:equatable/equatable.dart';
import 'bid_model.dart';

class TenderModel extends Equatable {
  final int id;
  final String title;
  final String description;
  final int categoryId;
  final String? categoryName;
  final double budget;
  final String currency;
  final String location;
  final String status;
  final int companyId;
  final String? companyName;
  final DateTime closingDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int? bidsCount;
  final int? views;
  final String? closingDateString;
  final List<dynamic>? attachments;
  final String? awardedTo;
  final DateTime? awardedAt;
  final DateTime? completedAt;
  final String? completionNotes;
  final List<BidModel>? bids;
  final BidModel? winningBid;
  final bool? isOwner; // ✅ إضافة خاصية المالك
  bool get active =>
      isActive ||
      isOpen ||
      isInProgress ||
      isPaymentConfirmed ||
      isReadyForExecution;
  // Enum للحالات المحدثة حسب التسلسل الجديد
  static const String draft = 'draft';
  static const String open = 'open';
  static const String paymentPending = 'payment_pending';
  static const String paymentRejected = 'payment_rejected';
  static const String underReview = 'under_review';
  static const String paymentConfirmed = 'payment_confirmed';
  static const String readyForExecution = 'ready_for_execution';
  static const String inProgress = 'in_progress';
  static const String completed = 'completed';
  static const String cancelled = 'cancelled';
  static const String awarded = 'awarded';
  static const String closed = 'closed';

  const TenderModel({
    required this.id,
    required this.title,
    required this.description,
    required this.categoryId,
    this.categoryName,
    required this.budget,
    this.currency = 'ILS',
    required this.location,
    required this.status,
    required this.companyId,
    this.companyName,
    required this.closingDate,
    required this.createdAt,
    required this.updatedAt,
    this.bidsCount,
    this.views,
    this.closingDateString,
    this.attachments,
    this.awardedTo,
    this.awardedAt,
    this.completedAt,
    this.completionNotes,
    this.bids,
    this.winningBid,
    this.isOwner,
  });

  // دالة مساعدة لتحويل النص العربي إلى حالة مناسبة
  static String _normalizeStatus(dynamic status) {
    if (status == null) return open;
    final statusStr = status.toString().toLowerCase();

    // معالجة الحالات العربية
    final Map<String, String> arabicStatusMap = {
      'مسودة': draft,
      'مفتوحة': open,
      'بانتظار الدفع': paymentPending,
      'رفض الإيصال': paymentRejected,
      'قيد المراجعة': underReview,
      'دفع مؤكد': paymentConfirmed,
      'جاهزة للتنفيذ': readyForExecution,
      'قيد التنفيذ': inProgress,
      'مكتملة': completed,
      'ملغية': cancelled,
      'ممنوحة': awarded,
      'مغلقة': closed,
    };

    // إذا كانت الحالة بالعربية، ترجمها
    if (arabicStatusMap.containsKey(statusStr)) {
      return arabicStatusMap[statusStr]!;
    }

    // إذا كانت باللغة الإنجليزية، تحقق من كونها من الحالات المدعومة
    final List<String> validStatuses = [
      draft,
      open,
      paymentPending,
      paymentRejected,
      underReview,
      paymentConfirmed,
      readyForExecution,
      inProgress,
      completed,
      cancelled,
      awarded,
      closed,
      'active', // للتوافق مع النظام القديم
    ];

    if (validStatuses.contains(statusStr)) {
      return statusStr;
    }

    return open; // حالة افتراضية
  }

  factory TenderModel.fromJson(Map<String, dynamic> json) {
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

    DateTime? parseDateTime(dynamic value) {
      if (value == null) return null;
      if (value is DateTime) return value;
      if (value is String) return DateTime.tryParse(value);
      return null;
    }

    // استخراج قائمة العروض
    List<BidModel>? parseBids(dynamic value) {
      if (value == null) return null;
      if (value is List) {
        return value
            .whereType<Map<String, dynamic>>()
            .map((bid) => BidModel.fromJson(bid))
            .toList();
      }
      return null;
    }

    // استخراج العرض الفائز
    BidModel? parseWinningBid(dynamic value, List<BidModel>? bids) {
      if (value != null) {
        if (value is Map<String, dynamic>) {
          return BidModel.fromJson(value);
        }
      }

      // البحث في العروض عن العرض الفائز
      if (bids != null) {
        for (var bid in bids) {
          if (bid.isWinning == true ||
              bid.status == 'accepted' ||
              bid.status == 'awarded') {
            return bid;
          }
        }
      }

      return null;
    }

    try {
      final List<BidModel>? bids = parseBids(json['bids']);
      final BidModel? winningBid = parseWinningBid(json['winning_bid'], bids);

      // 🔥 تحديث: استخدام دالة normalizeStatus
      final rawStatus = json['status']?.toString() ?? 'open';
      final normalizedStatus = _normalizeStatus(rawStatus);

      return TenderModel(
        id: safeInt(json['id']),
        views: safeInt(json['views']),
        title: json['title']?.toString() ?? 'بدون عنوان',
        description: json['description']?.toString() ?? '',
        categoryId: safeInt(json['category_id']),
        categoryName: json['category']?['name_ar']?.toString() ??
            json['category']?['name_en']?.toString() ??
            json['category']?['name']?.toString(),
        budget: safeDouble(json['budget']),
        currency: (json['currency']?.toString() ??
                json['currency_type']?.toString() ??
                'ILS')
            .toUpperCase(),
        location: json['location']?.toString() ?? 'غير محدد',
        status: normalizedStatus, // ✅ استخدام الحالة المنسقة
        companyId: safeInt(json['user_id'] ?? json['company_id']),
        companyName: json['user']?['name']?.toString() ??
            json['user']?['company_name']?.toString() ??
            json['company_name']?.toString(),
        closingDate: parseDateTime(json['closing_date']) ??
            DateTime.now().add(const Duration(days: 30)),
        createdAt: safeDateTime(json['created_at']),
        updatedAt: safeDateTime(json['updated_at']),
        bidsCount: safeInt(json['bids_count']),
        closingDateString: json['closing_date']?.toString(),
        attachments: json['attachments'] as List<dynamic>?,
        awardedTo: json['awarded_to']?.toString(),
        awardedAt: parseDateTime(json['awarded_at']),
        completedAt: parseDateTime(json['completed_at']),
        completionNotes: json['completion_notes']?.toString(),
        bids: bids,
        winningBid: winningBid,
        isOwner: json['is_owner'] as bool?,
      );
    } catch (e) {
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category_id': categoryId,
      'category_name': categoryName,
      'budget': budget,
      'currency': currency,
      'location': location,
      'status': status,
      'company_id': companyId,
      'company_name': companyName,
      'closing_date': closingDate.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'bids_count': bidsCount,
      'views': views,
      'attachments': attachments,
      'awarded_to': awardedTo,
      'awarded_at': awardedAt?.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
      'completion_notes': completionNotes,
      'bids': bids?.map((bid) => bid.toJson()).toList(),
      'winning_bid': winningBid?.toJson(),
    };
  }

  // إضافة دوال مساعدة للحالات الجديدة
  bool get isDraft => status == draft;
  bool get isOpen => status == open;
  bool get isPaymentPending => status == paymentPending;
  bool get isPaymentRejected => status == paymentRejected;
  bool get isUnderReview => status == underReview;
  bool get isPaymentConfirmed => status == paymentConfirmed;
  bool get isReadyForExecution => status == readyForExecution;
  bool get isInProgress => status == inProgress;
  bool get isCompleted => status == completed;
  bool get isCancelled => status == cancelled;
  bool get isAwarded => status == awarded;
  bool get isClosed => status == closed;

  // للحفاظ على التوافق مع الكود القديم
  bool get isActive => status == 'active' || status == open;
  bool get hasWinner => winningBid != null || awardedTo != null;

  // دالة لتحديد إذا كانت المناقصة قابلة لرفع الإيصال
  bool get canUploadPaymentProof => isPaymentPending || isPaymentRejected;

  // دالة لتحديد إذا كانت المناقصة قابلة للبدء في التنفيذ
  bool get canStartExecution => isPaymentConfirmed;

  // دالة لتحديد إذا كانت المناقصة قابلة للإغلاق
  bool get canCloseTender => isInProgress || isPaymentConfirmed;

  int get daysLeft {
    final now = DateTime.now();
    return closingDate.difference(now).inDays.clamp(0, 999);
  }

  String get currencySymbol {
    switch (currency.toUpperCase()) {
      case 'USD':
        return r'$';
      case 'ILS':
      default:
        return 'شيكل';
    }
  }

  String get formattedBudget => '${budget.toStringAsFixed(0)} $currencySymbol';

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        categoryId,
        categoryName,
        budget,
        currency,
        location,
        status,
        companyId,
        companyName,
        closingDate,
        createdAt,
        updatedAt,
        bidsCount,
        views,
        attachments,
        awardedTo,
        awardedAt,
        completedAt,
        completionNotes,
        bids,
        winningBid,
        isOwner,
      ];
}
