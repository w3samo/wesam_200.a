// lib/core/services/notification_service.dart
import 'dart:convert';
import 'package:tenders_platform/core/api/api_client.dart';
import 'package:tenders_platform/core/api/api_endpoints.dart';
import 'package:tenders_platform/shared/models/notification_model.dart';

class NotificationService {
  final ApiClient _apiClient = ApiClient();

  // جلب إشعاراتي
  Future<Map<String, dynamic>> getMyNotifications({
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      print('🔔 جلب الإشعارات - صفحة $page');

      final response = await _apiClient.get(
        '/api/notifications/my',
        queryParameters: {
          'page': page,
          'per_page': perPage,
        },
      );

      final data = response.data;

      print('📊 استجابة API: ${jsonEncode(data)}');

      if (data['success'] == true && data['data'] != null) {
        // استخراج قائمة الإشعارات
        List<dynamic> notificationsData;

        if (data['data']['data'] != null) {
          // Laravel pagination يرجع البيانات في ['data']['data']
          notificationsData = data['data']['data'] as List<dynamic>;
        } else {
          // أو قد تكون مباشرة
          notificationsData = data['data'] as List<dynamic>;
        }

        print('✅ تم جلب ${notificationsData.length} إشعار');

        // تحويل البيانات
        final List<NotificationModel> notifications = [];
        for (var json in notificationsData) {
          try {
            if (json is Map<String, dynamic>) {
              print('📝 معالجة إشعار: $json');

              // التأكد من أن الحقول موجودة
              final notificationJson = Map<String, dynamic>.from(json);

              // تحويل الحقول لتناسب الموديل
              notificationJson['is_read'] = json['read_at'] != null;
              notificationJson['created_at'] = json['created_at'] ??
                  json['createdAt'] ?? DateTime.now().toIso8601String();

              // إذا كان هناك data كـ JSON string
              if (json['data'] is String) {
                try {
                  notificationJson['data'] = jsonDecode(json['data']);
                } catch (e) {
                  notificationJson['data'] = {'raw': json['data']};
                }
              }

              final notification = NotificationModel.fromJson(notificationJson);
              notifications.add(notification);
            }
          } catch (e) {
            print('❌ خطأ في تحويل إشعار JSON: $e');
            print('❌ JSON: $json');
          }
        }

        return {
          'success': true,
          'notifications': notifications,
          'unread_count': data['unread_count'] ?? 0,
          'current_page': data['data']['current_page'] ?? page,
          'total_pages': data['data']['last_page'] ?? 1,
          'total': data['data']['total'] ?? notifications.length,
        };
      }

      print('⚠️ API لم يرجع بيانات صحيحة');
      return {
        'success': false,
        'notifications': [],
        'unread_count': 0,
        'message': data['message'] ?? 'فشل في جلب الإشعارات'
      };
    } catch (e) {
      print('❌ خطأ في جلب الإشعارات: $e');
      return {
        'success': false,
        'notifications': [],
        'unread_count': 0,
        'message': 'خطأ في الاتصال: $e'
      };
    }
  }

  // جلب إحصائيات الإشعارات
  Future<Map<String, dynamic>> getNotificationStats() async {
    try {
      print('📊 جلب إحصائيات الإشعارات');

      final response = await _apiClient.get('/api/notifications/stats');
      final data = response.data;

      print('📊 استجابة إحصائيات: ${jsonEncode(data)}');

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
      print('❌ خطأ في جلب إحصائيات الإشعارات: $e');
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
      print('📖 تعليم الإشعار #$notificationId كمقروء');

      final response = await _apiClient.put(
        '/api/notifications/$notificationId/mark-read',
      );

      final data = response.data;

      if (data['success'] == true) {
        return {'success': true, 'message': data['message']};
      }

      return {'success': false, 'message': data['message'] ?? 'فشل'};
    } catch (e) {
      print('❌ خطأ في تعليم الإشعار كمقروء: $e');
      return {'success': false, 'message': 'خطأ: $e'};
    }
  }

  // تعليم جميع الإشعارات كمقروءة
  Future<Map<String, dynamic>> markAllAsRead() async {
    try {
      print('📖 تعليم جميع الإشعارات كمقروءة');

      final response = await _apiClient.put('/api/notifications/mark-all-read');

      final data = response.data;

      if (data['success'] == true) {
        return {'success': true, 'message': data['message']};
      }

      return {'success': false, 'message': data['message'] ?? 'فشل'};
    } catch (e) {
      print('❌ خطأ في تعليم جميع الإشعارات كمقروءة: $e');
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
      print('🧪 إرسال إشعار اختبار: $title');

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
      print('❌ خطأ في إرسال إشعار اختبار: $e');
      return {'success': false, 'message': 'خطأ: $e'};
    }
  }
}