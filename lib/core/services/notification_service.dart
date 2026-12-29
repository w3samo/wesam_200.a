// lib/core/services/notification_service.dart
import 'dart:async';
import 'dart:convert';
import 'package:tenders_platform/core/api/api_client.dart';
import 'package:tenders_platform/core/api/api_endpoints.dart';
import 'package:tenders_platform/shared/models/notification_model.dart';

import '../utils/storage.dart';

class NotificationService {
  final ApiClient _apiClient = ApiClient();
// إضافة إشعارات تجريبية للمستخدم الحالي
  Future<void> addTestNotifications() async {
    try {
      final storage = Storage();
      final userId = await storage.getUserId();
      await storage.getUserName();
      final userType = await storage.getUserType();

      if (userId == null) {
        return;
      }

      // إضافة إشعارات تجريبية
      final testNotifications = [
        {
          'title': 'مرحباً بك في المنصة! 🎉',
          'message':
              'نتمنى لك تجربة ممتازة مع منصة المناقصات',
          'type': 'system',
        },
        {
          'title': 'مناقصة جديدة في البناء 🏗️',
          'message':
              'تم نشر مناقصة جديدة: "توريد مواد بناء"',
          'type': 'tender',
        },
      ];

      // إضافة إشعار خاص حسب نوع المستخدم
      if (userType == 'company') {
        testNotifications.add({
          'title': 'عرض جديد على مناقصتك 📋',
          'message':
              'قدم مزود "طالب خدمة البناء الحديث" عرضًا على مناقصتك "توريد أجهزة حاسوب"',
          'type': 'bid_submitted',
        });
      } else if (userType == 'provider') {
        testNotifications.add({
          'title': 'مبروك! فزت بالمناقصة 🏆',
          'message':
              'ظ„ظ‚ط¯ ظپط²طھ ط¨ظ…ظ†ط§ظ‚طµط© "تنظيف منازل رفح" ط¨ظ‚ظٹظ…ط© 90,000 شيكل',
          'type': 'bid_won',
        });
      }

      for (var notification in testNotifications) {
        final result = await createNotification(
          userId: int.parse(userId),
          title: notification['title'] as String,
          message: notification['message'] as String,
          type: notification['type'] as String,
        );

        if (result['success'] == true) {}
      }
    } catch (e) {
      // Best-effort: failure is intentionally ignored here.
    }
  }

  // جلب إشعاراتي
  Future<Map<String, dynamic>> getMyNotifications({
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final response = await _apiClient.get(
        '/api/notifications/my',
        queryParameters: {
          'page': page,
          'per_page': perPage,
        },
      );

      final data = response.data;

      if (data['success'] == true && data['data'] != null) {
        // ⚠️ التصحيح هنا: البيانات تأتي في data['data']['notifications']['data']
        List<dynamic> notificationsData;

        // الحالة 1: بناء JSON الجديد (كما يظهر في الكونسول)
        if (data['data'] is Map &&
            data['data']['notifications'] is Map &&
            data['data']['notifications']['data'] is List) {
          notificationsData =
              data['data']['notifications']['data'] as List<dynamic>;
        }
        // الحالة 2: بناء JSON القديم
        else if (data['data']['data'] is List) {
          notificationsData = data['data']['data'] as List<dynamic>;
        }
        // الحالة 3: البيانات مباشرة
        else if (data['data'] is List) {
          notificationsData = data['data'] as List<dynamic>;
        } else {
          notificationsData = [];
        }

        // تحويل البيانات
        final List<NotificationModel> notifications = [];
        for (var json in notificationsData) {
          try {
            if (json is Map<String, dynamic>) {
              // التأكد من أن الحقول موجودة
              final notificationJson = Map<String, dynamic>.from(json);

              // تحويل الحقول لتناسب الموديل
              notificationJson['is_read'] =
                  json['read_at'] != null || json['is_read'] == 1;
              notificationJson['created_at'] = json['created_at'] ??
                  json['createdAt'] ??
                  DateTime.now().toIso8601String();

              // إذا كان هناك data كـ JSON string
              if (json['data'] is String &&
                  (json['data'] as String).isNotEmpty) {
                try {
                  notificationJson['data'] = jsonDecode(json['data']);
                } catch (e) {
                  notificationJson['data'] = {'raw': json['data']};
                }
              } else if (json['data'] is Map) {
                notificationJson['data'] = json['data'];
              }

              final notification = NotificationModel.fromJson(notificationJson);
              notifications.add(notification);
            }
          } catch (e) {
            // Best-effort: failure is intentionally ignored here.
          }
        }

        // استخراج الإحصائيات من JSON الجديد
        final unreadCount = (data['data']['stats']?['unread_count'] as int?) ??
            (data['unread_count'] as int?) ??
            0;

        final total = (data['data']['notifications']?['total'] as int?) ??
            (data['data']['total'] as int?) ??
            notifications.length;

        return {
          'success': true,
          'notifications': notifications,
          'unread_count': unreadCount,
          'current_page':
              data['data']['notifications']?['current_page'] ?? page,
          'total_pages': data['data']['notifications']?['last_page'] ?? 1,
          'total': total,
        };
      }

      return {
        'success': false,
        'notifications': [],
        'unread_count': 0,
        'message': data['message'] ?? 'فشل في جلب الإشعارات'
      };
    } catch (e) {
      return {
        'success': false,
        'notifications': [],
        'unread_count': 0,
        'message': 'خطأ في الاتصال: $e'
      };
    }
  }
// في notification_service.dart - أضف هذه الدوال بعد الدوال الموجودة:

// إنشاء إشعار عام
  Future<Map<String, dynamic>> createNotification({
    required int userId,
    required String title,
    required String message,
    required String type,
    int? tenderId,
    int? bidId,
    int? paymentId,
    Map<String, dynamic>? data,
  }) async {
    try {
      final notificationData = {
        'user_id': userId,
        'title': title,
        'message': message,
        'type': type,
        if (tenderId != null) 'tender_id': tenderId,
        if (bidId != null) 'bid_id': bidId,
        if (paymentId != null) 'payment_id': paymentId,
        if (data != null) 'data': data,
      };

      final response = await _apiClient.post(
        ApiEndpoints.createNotification,
        data: notificationData,
      );

      final responseData = response.data;
      return {
        'success': responseData['success'] == true,
        'message': responseData['message'] ?? 'تم إنشاء الإشعار',
        'notification_id': responseData['notification_id'] ?? 0,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'خطأ: $e',
      };
    }
  }

// جلب عدد الإشعارات غير المقروءة
  Future<int> getUnreadCount() async {
    try {
      final response = await _apiClient.get('/api/notifications/unread-count');
      final data = response.data;

      if (data['success'] == true) {
        return data['unread_count'] ?? 0;
      }

      return 0;
    } catch (e) {
      return 0;
    }
  }

// تحديث وظيفة إرسال إشعار تقديم العرض لاستخدام الـ endpoint الصحيح
  Future<Map<String, dynamic>> sendBidSubmittedNotificationV2({
    required int tenderId,
    required int bidId,
    required String tenderTitle,
    required String providerName,
    required int companyUserId,
  }) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.sendBidSubmittedNotification,
        data: {
          'tender_id': tenderId,
          'bid_id': bidId,
          'tender_title': tenderTitle,
          'provider_name': providerName,
          // لا ترسل company_user_id - سيأخذه الـ Laravel من المناقصة
        },
      );

      final data = response.data;
      return {
        'success': data['success'] == true,
        'message': data['message'] ?? 'تم إرسال الإشعار',
        'notification_id': data['notification_id'] ?? 0,
      };
    } catch (e) {
      // ✅ الطريقة البديلة المحسنة
      try {
        // الحصول على token والمعلومات
        final storage = Storage();
        final token = await storage.getToken();

        if (token == null) {
          return {
            'success': false,
            'message': 'غير مصرح - يجب تسجيل الدخول',
          };
        }

        // إنشاء إشعار مباشر باستخدام API
        return await createNotification(
          userId: companyUserId,
          title: 'عرض جديد على مناقصتك 📋',
          message:
              'قدم $providerName عرضًا على مناقصتك "$tenderTitle"',
          type: 'bid_submitted',
          tenderId: tenderId,
          bidId: bidId,
          data: {
            'tender_id': tenderId,
            'bid_id': bidId,
            'tender_title': tenderTitle,
            'provider_name': providerName,
            'action': 'view_bids',
          },
        );
      } catch (e2) {
        return {
          'success': false,
          'message': 'خطأ: $e',
        };
      }
    }
  }

// تحديث وظيفة إرسال إشعار الفوز لاستخدام الـ endpoint الصحيح
  Future<Map<String, dynamic>> sendBidWonNotificationV2({
    required int tenderId,
    required int bidId,
    required String tenderTitle,
    required String companyName,
    required int providerUserId,
    required double winningAmount,
  }) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.sendBidWonNotification,
        data: {
          'tender_id': tenderId,
          'bid_id': bidId,
          'tender_title': tenderTitle,
          'company_name': companyName,
          'provider_user_id': providerUserId,
          'winning_amount': winningAmount,
        },
      );

      final data = response.data;
      return {
        'success': data['success'] == true,
        'message': data['message'] ?? 'تم إرسال الإشعار',
        'notification_id': data['notification_id'] ?? 0,
      };
    } catch (e) {
      // الطريقة البديلة: إنشاء إشعار مباشر
      return await createNotification(
        userId: providerUserId,
        title: 'مبروك! فزت بالمناقصة 🏆',
        message:
            'لقد فزت بمناقصة "$tenderTitle" من $companyName '
            'ط¨ظ‚ظٹظ…ط© ${winningAmount.toStringAsFixed(0)} شيكل',
        type: 'bid_won',
        tenderId: tenderId,
        bidId: bidId,
        data: {
          'tender_id': tenderId,
          'bid_id': bidId,
          'tender_title': tenderTitle,
          'company_name': companyName,
          'winning_amount': winningAmount,
          'action': 'view_tender',
        },
      );
    }
  }

// دالة للحصول على الإشعارات مع التحديث التلقائي
  Stream<List<NotificationModel>> getNotificationsStream() {
    final streamController = StreamController<List<NotificationModel>>();

    // محاكاة تحديث دوري كل 30 ثانية
    Timer.periodic(const Duration(seconds: 30), (timer) async {
      try {
        final notifications = await getMyNotifications(page: 1, perPage: 10);
        if (notifications['success'] == true) {
          streamController
              .add(notifications['notifications'] as List<NotificationModel>);
        }
      } catch (e) {
        // Best-effort: failure is intentionally ignored here.
      }
    });

    return streamController.stream;
  }

  // جلب إحصائيات الإشعارات
  Future<Map<String, dynamic>> getNotificationStats() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.notificationStats);
      final data = response.data;

      if (data['success'] == true && data['data'] != null) {
        final stats = data['data'];
        return {
          'success': true,
          'total': stats['total'] ?? 0,
          'unread': stats['unread'] ?? 0,
          'read': stats['read'] ?? 0,
          'today': stats['recent_7_days'] ?? 0,
          'by_type': stats['by_type'] ?? [],
        };
      }

      return {
        'success': false,
        'total': 0,
        'unread': 0,
        'read': 0,
        'today': 0,
        'message': data['message'] ?? 'فشل في جلب الإحصائيات'
      };
    } catch (e) {
      return {
        'success': false,
        'total': 0,
        'unread': 0,
        'read': 0,
        'today': 0,
        'message': 'خطأ في الاتصال: $e'
      };
    }
  }

  // تعليم إشعار كمقروء
  Future<Map<String, dynamic>> markAsRead(int notificationId) async {
    try {
      final response = await _apiClient.put(
        '/api/notifications/$notificationId/mark-read',
      );

      final data = response.data;

      if (data['success'] == true) {
        return {'success': true, 'message': data['message']};
      }

      return {'success': false, 'message': data['message'] ?? 'فشل'};
    } catch (e) {
      return {'success': false, 'message': 'خطأ: $e'};
    }
  }

  // تعليم جميع الإشعارات كمقروءة
  Future<Map<String, dynamic>> markAllAsRead() async {
    try {
      final response = await _apiClient.put('/api/notifications/mark-all-read');

      final data = response.data;

      if (data['success'] == true) {
        return {'success': true, 'message': data['message']};
      }

      return {'success': false, 'message': data['message'] ?? 'فشل'};
    } catch (e) {
      return {'success': false, 'message': 'خطأ: $e'};
    }
  }

  // إرسال إشعار اختبار (للأدمن فقط)
  Future<Map<String, dynamic>> sendTestNotification({
    required String title,
    required String message,
    String type = 'system',
    int? userId,
    int? categoryId,
  }) async {
    try {
      final response = await _apiClient.post(
        '/api/notifications/send',
        data: {
          'title': title,
          'message': message,
          'type': type,
          if (userId != null) 'user_id': userId,
          if (categoryId != null) 'category_id': categoryId,
        },
      );

      final data = response.data;
      return {
        'success': data['success'] == true,
        'message': data['message'],
        'sent_count': data['sent_count'] ?? 0,
      };
    } catch (e) {
      return {'success': false, 'message': 'خطأ: $e'};
    }
  }
  // في lib/core/services/notification_service.dart - إضافة هذه الدوال:

  // إرسال إشعار عند تقديم عرض جديد
  Future<Map<String, dynamic>> sendBidSubmittedNotification({
    required int tenderId,
    required int bidId,
    required String tenderTitle,
    required String providerName,
    required int companyUserId,
  }) async {
    try {
      final response = await _apiClient.post(
        '/api/notifications/send-bid-submitted',
        data: {
          'tender_id': tenderId,
          'bid_id': bidId,
          'tender_title': tenderTitle,
          'provider_name': providerName,
          'company_user_id': companyUserId,
          'title': 'عرض جديد على مناقصتك 📋',
          'message':
              'قدم $providerName عرضًا على مناقصتك "$tenderTitle"',
          'type': 'bid_submitted',
        },
      );

      final data = response.data;
      return {
        'success': data['success'] == true,
        'message': data['message'] ?? 'تم إرسال الإشعار',
        'notification_id': data['notification_id'] ?? 0,
      };
    } catch (e) {
      return {'success': false, 'message': 'خطأ: $e'};
    }
  }

  // إرسال إشعار عند فوز مزود بالمناقصة
  Future<Map<String, dynamic>> sendBidWonNotification({
    required int tenderId,
    required int bidId,
    required String tenderTitle,
    required String companyName,
    required int providerUserId,
    required double winningAmount,
  }) async {
    try {
      final response = await _apiClient.post(
        '/api/notifications/send-bid-won',
        data: {
          'tender_id': tenderId,
          'bid_id': bidId,
          'tender_title': tenderTitle,
          'company_name': companyName,
          'provider_user_id': providerUserId,
          'winning_amount': winningAmount,
          'title': 'مبروك! فزت بالمناقصة 🏆',
          'message':
              'لقد فزت بمناقصة "$tenderTitle" من $companyName '
                  'ط¨ظ‚ظٹظ…ط© ${winningAmount.toStringAsFixed(0)} شيكل',
          'type': 'bid_won',
        },
      );

      final data = response.data;
      return {
        'success': data['success'] == true,
        'message': data['message'] ?? 'تم إرسال الإشعار',
        'notification_id': data['notification_id'] ?? 0,
      };
    } catch (e) {
      return {'success': false, 'message': 'خطأ: $e'};
    }
  }

  // إضافة دالة حذف إشعار واحد
  Future<bool> deleteNotification(int notificationId) async {
    try {
      await _apiClient.delete(
        ApiEndpoints.deleteNotification(notificationId),
      );
      return true;
    } catch (e) {
      return false;
    }
  }

// إضافة دالة حذف جميع الإشعارات
  Future<bool> clearAllNotifications() async {
    try {
      await _apiClient.delete(
        ApiEndpoints.clearAllNotifications, // ✅ تأكد ما في id
      );

      return true;
    } catch (e) {
      return false;
    }
  }
}
