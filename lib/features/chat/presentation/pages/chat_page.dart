import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/constants/strings.dart';
import 'package:tenders_platform/shared/widgets/layout/dashboard_page_background.dart';

import '../../../../core/services/chat_service.dart';
import '../../../../shared/models/chat_models.dart';
import '../../../../shared/widgets/loading_screen.dart';

class ChatPage extends StatefulWidget {
  final int conversationId;
  final String conversationTitle;

  const ChatPage({
    Key? key,
    required this.conversationId,
    required this.conversationTitle,
  }) : super(key: key);

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Message> _messages = [];
  bool _isLoading = false;
  int _currentPage = 1;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _loadMessages();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChatService>().markConversationAsRead(widget.conversationId);
    });
  }

  Future<void> _loadMessages() async {
    if (!_hasMore || _isLoading) return;

    setState(() => _isLoading = true);

    try {
      final chatService = context.read<ChatService>();
      final messages = await chatService.fetchMessages(
        widget.conversationId,
        page: _currentPage,
      );

      if (messages.isNotEmpty) {
        setState(() {
          _messages.insertAll(0, messages.reversed.toList());
          _currentPage++;
          _hasMore = messages.length >= 30;
        });

        if (_currentPage == 2) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _scrollController
                .jumpTo(_scrollController.position.maxScrollExtent);
          });
        }
      } else {
        setState(() => _hasMore = false);
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    _messageController.clear();

    try {
      final chatService = context.read<ChatService>();
      final message = await chatService.sendMessage(
        widget.conversationId,
        text,
      );

      if (message != null) {
        setState(() {
          _messages.add(message);
        });

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        });
      }
    } catch (e) {
      // يمكن إظهار SnackBar للمستخدم هنا
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.conversationTitle),
            Text(
              AppStrings.online(context),
              style:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) async {
              final chatService = context.read<ChatService>();
              if (value == 'mute') {
                await chatService.toggleMute(widget.conversationId);
              } else if (value == 'leave') {
                final left =
                    await chatService.leaveConversation(widget.conversationId);
                if (left && mounted) {
                  if (!context.mounted) return;
                  Navigator.pop(context);
                }
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'mute',
                child: Text(AppStrings.muteConversation(context)),
              ),
              PopupMenuItem(
                value: 'leave',
                child: Text(AppStrings.leaveConversation(context)),
              ),
            ],
          ),
        ],
      ),
      body: DashboardPageBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: Column(
                children: [
                  Expanded(
                    child: _messages.isEmpty && _isLoading
                        ? const LoadingScreen()
                        : ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                            reverse: true,
                            itemCount: _messages.length + (_hasMore ? 1 : 0),
                            itemBuilder: (context, index) {
                              if (index == _messages.length) {
                                return const Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(8),
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2),
                                  ),
                                );
                              }
                              final message =
                                  _messages[_messages.length - 1 - index];
                              return MessageBubble(message: message);
                            },
                          ),
                  ),
                  _buildMessageInput(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 0, 10, 12),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.lightGray.withValues(alpha: 0.55)),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, -2),
            blurRadius: 4,
            color: Colors.black.withValues(alpha: 0.05),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.attach_file, size: 20),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('إرفاق الملفات غير مفعّل بعد من الخادم'),
                ),
              );
            },
          ),
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: AppStrings.typeMessage(context),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send, color: AppColors.primary, size: 20),
            onPressed: _sendMessage,
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}

class MessageBubble extends StatelessWidget {
  final Message message;

  const MessageBubble({Key? key, required this.message}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isMe = message.isMe;

    // ✅ تأكد من أن الـ body موجود
    final messageBody = message.body.isNotEmpty ? message.body : '...';

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (!isMe)
              Padding(
                padding: const EdgeInsets.only(left: 8, bottom: 4),
                child: Text(
                  message.sender.name,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F5392),
                  ),
                ),
              ),

            // فقاعة الرسالة
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isMe ? const Color(0xFF0F5392) : Colors.grey.shade100,
                border: Border.all(
                  color: isMe
                      ? AppColors.primary.withValues(alpha: 0.2)
                      : AppColors.lightGray.withValues(alpha: 0.6),
                ),
                borderRadius: BorderRadius.circular(20).copyWith(
                  bottomRight: isMe ? const Radius.circular(4) : null,
                  bottomLeft: !isMe ? const Radius.circular(4) : null,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ✅ نص الرسالة الرئيسي
                  Text(
                    messageBody,
                    style: TextStyle(
                      color: isMe ? Colors.white : Colors.black87,
                      fontSize: 15,
                      height: 1.3,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // ✅ وقت الرسالة
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        message.createdAtHuman,
                        style: TextStyle(
                          fontSize: 11,
                          color: isMe ? Colors.white70 : Colors.grey.shade600,
                        ),
                      ),

                      // ✅ حالة الرسالة للمرسل
                      if (isMe) ...[
                        const SizedBox(width: 4),
                        Icon(
                          _getStatusIcon(message.status),
                          size: 14,
                          color: message.status == 'read'
                              ? Colors.white
                              : Colors.white70,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'read':
        return Icons.done_all;
      case 'delivered':
        return Icons.done_all;
      case 'sent':
        return Icons.done;
      default:
        return Icons.done;
    }
  }
}
