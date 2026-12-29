// lib/core/services/notification_service.dart
import 'dart:async';
import 'dart:convert';
import 'package:tenders_platform/core/api/api_client.dart';
import 'package:tenders_platform/core/api/api_endpoints.dart';
import 'package:tenders_platform/shared/models/notification_model.dart';

import '../utils/storage.dart';

class NotificationService {
  final ApiClient _apiClient = ApiClient();
// ط¥ط¶ط§ظپط© ط¥ط´ط¹ط§ط±ط§طھ طھط¬ط±ظٹط¨ظٹط© ظ„ظ„ظ…ط³طھط®ط¯ظ… ط§ظ„ط­ط§ظ„ظٹ
  Future<void> addTestNotifications() async {
    try {
      final storage = Storage();
      final userId = await storage.getUserId();
      await storage.getUserName();
      final userType = await storage.getUserType();

      if (userId == null) {
        return;
      }

      // ط¥ط¶ط§ظپط© ط¥ط´ط¹ط§ط±ط§طھ طھط¬ط±ظٹط¨ظٹط©
      final testNotifications = [
        {
          'title': 'ظ…ط±ط­ط¨ط§ظ‹ ط¨ظƒ ظپظٹ ط§ظ„ظ…ظ†طµط©! ًںژ‰',
          'message':
              'ظ†طھظ…ظ†ظ‰ ظ„ظƒ طھط¬ط±ط¨ط© ظ…ظ…طھط§ط²ط© ظ…ط¹ ظ…ظ†طµط© ط§ظ„ظ…ظ†ط§ظ‚طµط§طھ',
          'type': 'system',
        },
        {
          'title': 'ظ…ظ†ط§ظ‚طµط© ط¬ط¯ظٹط¯ط© ظپظٹ ط§ظ„ط¨ظ†ط§ط، ًںڈ—ï¸ڈ',
          'message':
              'طھظ… ظ†ط´ط± ظ…ظ†ط§ظ‚طµط© ط¬ط¯ظٹط¯ط©: "طھظˆط±ظٹط¯ ظ…ظˆط§ط¯ ط¨ظ†ط§ط،"',
          'type': 'tender',
        },
      ];

      // ط¥ط¶ط§ظپط© ط¥ط´ط¹ط§ط± ط®ط§طµ ط­ط³ط¨ ظ†ظˆط¹ ط§ظ„ظ…ط³طھط®ط¯ظ…
      if (userType == 'company') {
        testNotifications.add({
          'title': 'ط¹ط±ط¶ ط¬ط¯ظٹط¯ ط¹ظ„ظ‰ ظ…ظ†ط§ظ‚طµطھظƒ ًں“‹',
          'message':
              'ظ‚ط¯ظ… ظ…ط²ظˆط¯ "ط·ط§ظ„ط¨ ط®ط¯ظ…ط© ط§ظ„ط¨ظ†ط§ط، ط§ظ„ط­ط¯ظٹط«" ط¹ط±ط¶ظ‹ط§ ط¹ظ„ظ‰ ظ…ظ†ط§ظ‚طµطھظƒ "طھظˆط±ظٹط¯ ط£ط¬ظ‡ط²ط© ط­ط§ط³ظˆط¨"',
          'type': 'bid_submitted',
        });
      } else if (userType == 'provider') {
        testNotifications.add({
          'title': 'ظ…ط¨ط±ظˆظƒ! ظپط²طھ ط¨ط§ظ„ظ…ظ†ط§ظ‚طµط© ًںڈ†',
          'message':
              'ظ„ظ‚ط¯ ظپط²طھ ط¨ظ…ظ†ط§ظ‚طµط© "طھظ†ط¸ظٹظپ ظ…ظ†ط§ط²ظ„ ط±ظپط­" ط¨ظ‚ظٹظ…ط© 90,000 شيكل',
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

  // ط¬ظ„ط¨ ط¥ط´ط¹ط§ط±ط§طھظٹ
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
        // âڑ ï¸ڈ ط§ظ„طھطµط­ظٹط­ ظ‡ظ†ط§: ط§ظ„ط¨ظٹط§ظ†ط§طھ طھط£طھظٹ ظپظٹ data['data']['notifications']['data']
        List<dynamic> notificationsData;

        // ط§ظ„ط­ط§ظ„ط© 1: ط¨ظ†ط§ط، JSON ط§ظ„ط¬ط¯ظٹط¯ (ظƒظ…ط§ ظٹط¸ظ‡ط± ظپظٹ ط§ظ„ظƒظˆظ†ط³ظˆظ„)
        if (data['data'] is Map &&
            data['data']['notifications'] is Map &&
            data['data']['notifications']['data'] is List) {
          notificationsData =
              data['data']['notifications']['data'] as List<dynamic>;
        }
        // ط§ظ„ط­ط§ظ„ط© 2: ط¨ظ†ط§ط، JSON ط§ظ„ظ‚ط¯ظٹظ…
        else if (data['data']['data'] is List) {
          notificationsData = data['data']['data'] as List<dynamic>;
        }
        // ط§ظ„ط­ط§ظ„ط© 3: ط§ظ„ط¨ظٹط§ظ†ط§طھ ظ…ط¨ط§ط´ط±ط©
        else if (data['data'] is List) {
          notificationsData = data['data'] as List<dynamic>;
        } else {
          notificationsData = [];
        }

        // طھط­ظˆظٹظ„ ط§ظ„ط¨ظٹط§ظ†ط§طھ
        final List<NotificationModel> notifications = [];
        for (var json in notificationsData) {
          try {
            if (json is Map<String, dynamic>) {
              // ط§ظ„طھط£ظƒط¯ ظ…ظ† ط£ظ† ط§ظ„ط­ظ‚ظˆظ„ ظ…ظˆط¬ظˆط¯ط©
              final notificationJson = Map<String, dynamic>.from(json);

              // طھط­ظˆظٹظ„ ط§ظ„ط­ظ‚ظˆظ„ ظ„طھظ†ط§ط³ط¨ ط§ظ„ظ…ظˆط¯ظٹظ„
              notificationJson['is_read'] =
                  json['read_at'] != null || json['is_read'] == 1;
              notificationJson['created_at'] = json['created_at'] ??
                  json['createdAt'] ??
                  DateTime.now().toIso8601String();

              // ط¥ط°ط§ ظƒط§ظ† ظ‡ظ†ط§ظƒ data ظƒظ€ JSON string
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

        // ط§ط³طھط®ط±ط§ط¬ ط§ظ„ط¥ط­طµط§ط¦ظٹط§طھ ظ…ظ† JSON ط§ظ„ط¬ط¯ظٹط¯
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
        'message': data['message'] ?? 'ظپط´ظ„ ظپظٹ ط¬ظ„ط¨ ط§ظ„ط¥ط´ط¹ط§ط±ط§طھ'
      };
    } catch (e) {
      return {
        'success': false,
        'notifications': [],
        'unread_count': 0,
        'message': 'ط®ط·ط£ ظپظٹ ط§ظ„ط§طھطµط§ظ„: $e'
      };
    }
  }
// ظپظٹ notification_service.dart - ط£ط¶ظپ ظ‡ط°ظ‡ ط§ظ„ط¯ظˆط§ظ„ ط¨ط¹ط¯ ط§ظ„ط¯ظˆط§ظ„ ط§ظ„ظ…ظˆط¬ظˆط¯ط©:

// ط¥ظ†ط´ط§ط، ط¥ط´ط¹ط§ط± ط¹ط§ظ…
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
        'message': responseData['message'] ?? 'طھظ… ط¥ظ†ط´ط§ط، ط§ظ„ط¥ط´ط¹ط§ط±',
        'notification_id': responseData['notification_id'] ?? 0,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'ط®ط·ط£: $e',
      };
    }
  }

// ط¬ظ„ط¨ ط¹ط¯ط¯ ط§ظ„ط¥ط´ط¹ط§ط±ط§طھ ط؛ظٹط± ط§ظ„ظ…ظ‚ط±ظˆط،ط©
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

// طھط­ط¯ظٹط« ظˆط¸ظٹظپط© ط¥ط±ط³ط§ظ„ ط¥ط´ط¹ط§ط± طھظ‚ط¯ظٹظ… ط§ظ„ط¹ط±ط¶ ظ„ط§ط³طھط®ط¯ط§ظ… ط§ظ„ظ€ endpoint ط§ظ„طµط­ظٹط­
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
          // ظ„ط§ طھط±ط³ظ„ company_user_id - ط³ظٹط£ط®ط°ظ‡ ط§ظ„ظ€ Laravel ظ…ظ† ط§ظ„ظ…ظ†ط§ظ‚طµط©
        },
      );

      final data = response.data;
      return {
        'success': data['success'] == true,
        'message': data['message'] ?? 'طھظ… ط¥ط±ط³ط§ظ„ ط§ظ„ط¥ط´ط¹ط§ط±',
        'notification_id': data['notification_id'] ?? 0,
      };
    } catch (e) {
      // âœ… ط§ظ„ط·ط±ظٹظ‚ط© ط§ظ„ط¨ط¯ظٹظ„ط© ط§ظ„ظ…ط­ط³ظ†ط©
      try {
        // ط§ظ„ط­طµظˆظ„ ط¹ظ„ظ‰ token ظˆط§ظ„ظ…ط¹ظ„ظˆظ…ط§طھ
        final storage = Storage();
        final token = await storage.getToken();

        if (token == null) {
          return {
            'success': false,
            'message': 'ط؛ظٹط± ظ…طµط±ط­ - ظٹط¬ط¨ طھط³ط¬ظٹظ„ ط§ظ„ط¯ط®ظˆظ„',
          };
        }

        // ط¥ظ†ط´ط§ط، ط¥ط´ط¹ط§ط± ظ…ط¨ط§ط´ط± ط¨ط§ط³طھط®ط¯ط§ظ… API
        return await createNotification(
          userId: companyUserId,
          title: 'ط¹ط±ط¶ ط¬ط¯ظٹط¯ ط¹ظ„ظ‰ ظ…ظ†ط§ظ‚طµطھظƒ ًں“‹',
          message:
              'ظ‚ط¯ظ… $providerName ط¹ط±ط¶ظ‹ط§ ط¹ظ„ظ‰ ظ…ظ†ط§ظ‚طµطھظƒ "$tenderTitle"',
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
          'message': 'ط®ط·ط£: $e',
        };
      }
    }
  }

// طھط­ط¯ظٹط« ظˆط¸ظٹظپط© ط¥ط±ط³ط§ظ„ ط¥ط´ط¹ط§ط± ط§ظ„ظپظˆط² ظ„ط§ط³طھط®ط¯ط§ظ… ط§ظ„ظ€ endpoint ط§ظ„طµط­ظٹط­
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
        'message': data['message'] ?? 'طھظ… ط¥ط±ط³ط§ظ„ ط§ظ„ط¥ط´ط¹ط§ط±',
        'notification_id': data['notification_id'] ?? 0,
      };
    } catch (e) {
      // ط§ظ„ط·ط±ظٹظ‚ط© ط§ظ„ط¨ط¯ظٹظ„ط©: ط¥ظ†ط´ط§ط، ط¥ط´ط¹ط§ط± ظ…ط¨ط§ط´ط±
      return await createNotification(
        userId: providerUserId,
        title: 'ظ…ط¨ط±ظˆظƒ! ظپط²طھ ط¨ط§ظ„ظ…ظ†ط§ظ‚طµط© ًںڈ†',
        message:
            'ظ„ظ‚ط¯ ظپط²طھ ط¨ظ…ظ†ط§ظ‚طµط© "$tenderTitle" ظ…ظ† $companyName '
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

// ط¯ط§ظ„ط© ظ„ظ„ط­طµظˆظ„ ط¹ظ„ظ‰ ط§ظ„ط¥ط´ط¹ط§ط±ط§طھ ظ…ط¹ ط§ظ„طھط­ط¯ظٹط« ط§ظ„طھظ„ظ‚ط§ط¦ظٹ
  Stream<List<NotificationModel>> getNotificationsStream() {
    final streamController = StreamController<List<NotificationModel>>();

    // ظ…ط­ط§ظƒط§ط© طھط­ط¯ظٹط« ط¯ظˆط±ظٹ ظƒظ„ 30 ط«ط§ظ†ظٹط©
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

  // ط¬ظ„ط¨ ط¥ط­طµط§ط¦ظٹط§طھ ط§ظ„ط¥ط´ط¹ط§ط±ط§طھ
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
        'message': data['message'] ?? 'ظپط´ظ„ ظپظٹ ط¬ظ„ط¨ ط§ظ„ط¥ط­طµط§ط¦ظٹط§طھ'
      };
    } catch (e) {
      return {
        'success': false,
        'total': 0,
        'unread': 0,
        'read': 0,
        'today': 0,
        'message': 'ط®ط·ط£ ظپظٹ ط§ظ„ط§طھطµط§ظ„: $e'
      };
    }
  }

  // طھط¹ظ„ظٹظ… ط¥ط´ط¹ط§ط± ظƒظ…ظ‚ط±ظˆط،
  Future<Map<String, dynamic>> markAsRead(int notificationId) async {
    try {
      final response = await _apiClient.put(
        '/api/notifications/$notificationId/mark-read',
      );

      final data = response.data;

      if (data['success'] == true) {
        return {'success': true, 'message': data['message']};
      }

      return {'success': false, 'message': data['message'] ?? 'ظپط´ظ„'};
    } catch (e) {
      return {'success': false, 'message': 'ط®ط·ط£: $e'};
    }
  }

  // طھط¹ظ„ظٹظ… ط¬ظ…ظٹط¹ ط§ظ„ط¥ط´ط¹ط§ط±ط§طھ ظƒظ…ظ‚ط±ظˆط،ط©
  Future<Map<String, dynamic>> markAllAsRead() async {
    try {
      final response = await _apiClient.put('/api/notifications/mark-all-read');

      final data = response.data;

      if (data['success'] == true) {
        return {'success': true, 'message': data['message']};
      }

      return {'success': false, 'message': data['message'] ?? 'ظپط´ظ„'};
    } catch (e) {
      return {'success': false, 'message': 'ط®ط·ط£: $e'};
    }
  }

  // ط¥ط±ط³ط§ظ„ ط¥ط´ط¹ط§ط± ط§ط®طھط¨ط§ط± (ظ„ظ„ط£ط¯ظ…ظ† ظپظ‚ط·)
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
      return {'success': false, 'message': 'ط®ط·ط£: $e'};
    }
  }
  // ظپظٹ lib/core/services/notification_service.dart - ط¥ط¶ط§ظپط© ظ‡ط°ظ‡ ط§ظ„ط¯ظˆط§ظ„:

  // ط¥ط±ط³ط§ظ„ ط¥ط´ط¹ط§ط± ط¹ظ†ط¯ طھظ‚ط¯ظٹظ… ط¹ط±ط¶ ط¬ط¯ظٹط¯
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
          'title': 'ط¹ط±ط¶ ط¬ط¯ظٹط¯ ط¹ظ„ظ‰ ظ…ظ†ط§ظ‚طµطھظƒ ًں“‹',
          'message':
              'ظ‚ط¯ظ… $providerName ط¹ط±ط¶ظ‹ط§ ط¹ظ„ظ‰ ظ…ظ†ط§ظ‚طµطھظƒ "$tenderTitle"',
          'type': 'bid_submitted',
        },
      );

      final data = response.data;
      return {
        'success': data['success'] == true,
        'message': data['message'] ?? 'طھظ… ط¥ط±ط³ط§ظ„ ط§ظ„ط¥ط´ط¹ط§ط±',
        'notification_id': data['notification_id'] ?? 0,
      };
    } catch (e) {
      return {'success': false, 'message': 'ط®ط·ط£: $e'};
    }
  }

  // ط¥ط±ط³ط§ظ„ ط¥ط´ط¹ط§ط± ط¹ظ†ط¯ ظپظˆط² ظ…ط²ظˆط¯ ط¨ط§ظ„ظ…ظ†ط§ظ‚طµط©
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
          'title': 'ظ…ط¨ط±ظˆظƒ! ظپط²طھ ط¨ط§ظ„ظ…ظ†ط§ظ‚طµط© ًںڈ†',
          'message':
              'ظ„ظ‚ط¯ ظپط²طھ ط¨ظ…ظ†ط§ظ‚طµط© "$tenderTitle" ظ…ظ† $companyName '
                  'ط¨ظ‚ظٹظ…ط© ${winningAmount.toStringAsFixed(0)} شيكل',
          'type': 'bid_won',
        },
      );

      final data = response.data;
      return {
        'success': data['success'] == true,
        'message': data['message'] ?? 'طھظ… ط¥ط±ط³ط§ظ„ ط§ظ„ط¥ط´ط¹ط§ط±',
        'notification_id': data['notification_id'] ?? 0,
      };
    } catch (e) {
      return {'success': false, 'message': 'ط®ط·ط£: $e'};
    }
  }

  // ط¥ط¶ط§ظپط© ط¯ط§ظ„ط© ط­ط°ظپ ط¥ط´ط¹ط§ط± ظˆط§ط­ط¯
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

// ط¥ط¶ط§ظپط© ط¯ط§ظ„ط© ط­ط°ظپ ط¬ظ…ظٹط¹ ط§ظ„ط¥ط´ط¹ط§ط±ط§طھ
  Future<bool> clearAllNotifications() async {
    try {
      await _apiClient.delete(
        ApiEndpoints.clearAllNotifications, // âœ… طھط£ظƒط¯ ظ…ط§ ظپظٹ id
      );

      return true;
    } catch (e) {
      return false;
    }
  }
}
