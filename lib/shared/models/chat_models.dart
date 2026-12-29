// E:\last tenders_platform\lib\shared\models\chat_models.dart

import 'package:flutter/foundation.dart';
import 'tender_model.dart';
import 'bid_model.dart';

// 📌 **موديل المحادثة**
@immutable
class Conversation {
  final int id;
  final String type;
  final String? title;
  final TenderModel? tender;
  final BidModel? bid;

  // **هذول ما يكونوا final**
  final Message? lastMessage;
  final int unreadCount;
  final bool isMuted;
  final String? lastActivityAt; // 🔴 **غيّر من DateTime إلى String**

  final List<User> participants;
  final User? otherParticipant;
  final String createdAt; // 🔴 **غيّر من DateTime إلى String**

  const Conversation({
    required this.id,
    required this.type,
    this.title,
    this.tender,
    this.bid,
    this.lastMessage,
    this.unreadCount = 0,
    this.isMuted = false,
    this.participants = const [],
    this.otherParticipant,
    this.lastActivityAt,
    required this.createdAt,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    // استيراد الـ Models من ملفاتها
    final tenderModel = TenderModel.fromJson(json['tender'] ?? {});
    final bidModel = BidModel.fromJson(json['bid'] ?? {});
    final userModel = User.fromJson(json['other_participant'] ?? {});

    return Conversation(
      id: json['id'] ?? 0,
      type: json['type'] ?? 'individual',
      title: json['title'],
      tender: json['tender'] != null ? tenderModel : null,
      bid: json['bid'] != null ? bidModel : null,
      lastMessage: json['last_message'] != null
          ? Message.fromJson(json['last_message'])
          : null,
      unreadCount: json['unread_count'] ?? 0,
      isMuted: json['is_muted'] ?? false,
      participants: json['participants'] != null
          ? (json['participants'] as List).map((e) => User.fromJson(e)).toList()
          : [],
      otherParticipant: json['other_participant'] != null ? userModel : null,
      // 🔴 **خليها string عادي بدون parse**
      lastActivityAt: json['last_activity_at'],
      createdAt: json['created_at'] ?? '',
    );
  }

  // **دالة update لتغيير القيم**
  Conversation copyWith({
    int? id,
    String? type,
    String? title,
    TenderModel? tender,
    BidModel? bid,
    Message? lastMessage,
    int? unreadCount,
    bool? isMuted,
    List<User>? participants,
    User? otherParticipant,
    String? lastActivityAt, // 🔴 **غيّر لـ String**
    String? createdAt, // 🔴 **غيّر لـ String**
  }) {
    return Conversation(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      tender: tender ?? this.tender,
      bid: bid ?? this.bid,
      lastMessage: lastMessage ?? this.lastMessage,
      unreadCount: unreadCount ?? this.unreadCount,
      isMuted: isMuted ?? this.isMuted,
      participants: participants ?? this.participants,
      otherParticipant: otherParticipant ?? this.otherParticipant,
      lastActivityAt: lastActivityAt ?? this.lastActivityAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

// 📌 **موديل الرسالة**
@immutable
class Message {
  final int id;
  final String body;
  final String type;
  final String status;
  final bool isRead;
  final bool hasAttachments;
  final List<Attachment> attachments;
  final User sender;
  final bool isMe;
  final Message? replyTo;
  final String createdAt; // 🔴 **غيّر من DateTime إلى String**
  final String createdAtHuman;

  const Message({
    required this.id,
    required this.body,
    required this.type,
    required this.status,
    this.isRead = false,
    this.hasAttachments = false,
    this.attachments = const [],
    required this.sender,
    this.isMe = false,
    this.replyTo,
    required this.createdAt,
    required this.createdAtHuman,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    final userModel = User.fromJson(json['sender'] ?? json['user'] ?? {});

    return Message(
      id: json['id'] ?? 0,
      body: json['body'] ?? '',
      type: json['type'] ?? 'text',
      status: json['status'] ?? 'sent',
      isRead: json['is_read'] ?? false,
      hasAttachments: json['has_attachments'] ?? false,
      attachments: json['attachments'] != null
          ? (json['attachments'] as List)
              .map((e) => Attachment.fromJson(e))
              .toList()
          : [],
      sender: userModel,
      isMe: json['is_me'] ?? false,
      replyTo:
          json['reply_to'] != null ? Message.fromJson(json['reply_to']) : null,
      // 🔴 **خليها string عادي بدون parse**
      createdAt: json['created_at_raw'] ?? json['created_at'] ?? '',
      createdAtHuman: json['created_at'] ?? '',
    );
  }

  Message copyWith({
    int? id,
    String? body,
    String? type,
    String? status,
    bool? isRead,
    bool? hasAttachments,
    List<Attachment>? attachments,
    User? sender,
    bool? isMe,
    Message? replyTo,
    String? createdAt, // 🔴 **غيّر لـ String**
    String? createdAtHuman,
  }) {
    return Message(
      id: id ?? this.id,
      body: body ?? this.body,
      type: type ?? this.type,
      status: status ?? this.status,
      isRead: isRead ?? this.isRead,
      hasAttachments: hasAttachments ?? this.hasAttachments,
      attachments: attachments ?? this.attachments,
      sender: sender ?? this.sender,
      isMe: isMe ?? this.isMe,
      replyTo: replyTo ?? this.replyTo,
      createdAt: createdAt ?? this.createdAt,
      createdAtHuman: createdAtHuman ?? this.createdAtHuman,
    );
  }
}

// 📌 **موديل المرفق**
@immutable
class Attachment {
  final int id;
  final String filePath;
  final String fileName;
  final String fileType;
  final int fileSize;
  final String type;

  const Attachment({
    required this.id,
    required this.filePath,
    required this.fileName,
    required this.fileType,
    required this.fileSize,
    required this.type,
  });

  factory Attachment.fromJson(Map<String, dynamic> json) {
    return Attachment(
      id: json['id'] ?? 0,
      filePath: json['file_path'] ?? '',
      fileName: json['file_name'] ?? '',
      fileType: json['file_type'] ?? '',
      fileSize: json['file_size'] ?? 0,
      type: json['type'] ?? 'chat_attachment',
    );
  }
}
