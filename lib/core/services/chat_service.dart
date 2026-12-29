// E:\last tenders_platform\lib\core\services\chat_service.dart

import 'package:flutter/material.dart';
import '../api/api_client.dart';
import '../api/api_endpoints.dart';
import '../../shared/models/chat_models.dart';

class ChatService extends ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  // قائمة المحادثات
  List<Conversation> _conversations = [];
  List<Conversation> get conversations => _conversations;

  // عداد الرسائل غير المقروءة
  int _unreadCount = 0;
  int get unreadCount => _unreadCount;

  // الحالة
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  // 🔴 **هون البادج - هذي أهم دالة!**
  Future<void> fetchUnreadCount() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.unreadMessagesCount);
      if (response.statusCode == 200) {
        _unreadCount = response.data['count'] ?? 0;
        notifyListeners();
      }
    } catch (e) {
      // Best-effort: failure is intentionally ignored here.
    }
  }

  // جلب المحادثات
  Future<List<Conversation>> fetchConversations() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiClient.get(ApiEndpoints.conversations);
      if (response.statusCode == 200) {
        List<dynamic> data = response.data['data'] ?? response.data;
        _conversations = data.map((e) => Conversation.fromJson(e)).toList();

        // تحديث العدد الكلي للرسائل غير المقروءة
        _unreadCount =
            _conversations.fold(0, (sum, conv) => sum + (conv.unreadCount));

        _isLoading = false;
        notifyListeners();
        return _conversations;
      }
      _isLoading = false;
      notifyListeners();
      return [];
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
      return [];
    }
  }

  // بدء محادثة استفسار عن مناقصة
// في lib/core/services/chat_service.dart

  Future<Conversation?> startTenderInquiry(int tenderId) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.startTenderInquiry(tenderId),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final conversationData = response.data['conversation'] ?? response.data;
        final conversation = Conversation.fromJson(conversationData);

        // ✅ إضافة للمحادثات في الواجهة
        _conversations.insert(0, conversation);
        notifyListeners();

        return conversation;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // بدء محادثة تفاوض
  Future<Conversation?> startNegotiation(int bidId) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.startNegotiation(bidId),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Conversation.fromJson(
            response.data['conversation'] ?? response.data);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // جلب رسائل محادثة
  Future<List<Message>> fetchMessages(int conversationId,
      {int page = 1}) async {
    try {
      final response = await _apiClient.get(
        '${ApiEndpoints.conversationMessages(conversationId)}?page=$page',
      );

      if (response.statusCode == 200) {
        List<dynamic> data = response.data['data'] ?? response.data;
        return data.map((e) => Message.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // إرسال رسالة
// في lib/core/services/chat_service.dart

  Future<Message?> sendMessage(int conversationId, String body,
      {int? replyToId, List<dynamic>? attachments}) async {
    try {
      final Map<String, dynamic> requestData = {
        'body': body,
        if (replyToId != null) 'reply_to_id': replyToId,
      };

      final response = await _apiClient.post(
        ApiEndpoints.sendMessage(conversationId),
        data: requestData,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        // ✅ الأهم هنا: خذ data من الاستجابة
        final messageData = response.data['data'] ?? response.data;

        final message = Message.fromJson(messageData);

        // تحديث آخر رسالة في المحادثة
        final convIndex =
            _conversations.indexWhere((c) => c.id == conversationId);
        if (convIndex != -1) {
          _conversations[convIndex] = _conversations[convIndex].copyWith(
            lastMessage: message,
            lastActivityAt: DateTime.now().toString(),
          );
          notifyListeners();
        }

        return message;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // تحديث حالة القراءة
  Future<void> markConversationAsRead(int conversationId) async {
    try {
      await _apiClient.post(
        ApiEndpoints.markConversationRead(conversationId),
      );

      // تحديث العداد محلياً
      final convIndex =
          _conversations.indexWhere((c) => c.id == conversationId);
      if (convIndex != -1) {
        _conversations[convIndex] =
            _conversations[convIndex].copyWith(unreadCount: 0);
      }

      // إعادة حساب العدد الكلي
      _unreadCount =
          _conversations.fold(0, (sum, conv) => sum + (conv.unreadCount));
      notifyListeners();
    } catch (e) {
      // Best-effort: failure is intentionally ignored here.
    }
  }

  // كتم المحادثة
  Future<bool> toggleMute(int conversationId) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.toggleMute(conversationId),
      );

      if (response.statusCode == 200) {
        final bool isMuted = response.data['is_muted'] ?? false;

        final convIndex =
            _conversations.indexWhere((c) => c.id == conversationId);
        if (convIndex != -1) {
          _conversations[convIndex] =
              _conversations[convIndex].copyWith(isMuted: isMuted);
          notifyListeners();
        }
        return isMuted;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // مغادرة المحادثة
  Future<bool> leaveConversation(int conversationId) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.leaveConversation(conversationId),
      );

      if (response.statusCode == 200) {
        _conversations.removeWhere((c) => c.id == conversationId);
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // تنظيف
  void clear() {
    _conversations = [];
    _unreadCount = 0;
    _error = null;
    notifyListeners();
  }
}
