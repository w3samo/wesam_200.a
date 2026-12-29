import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/constants/strings.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';
import 'package:tenders_platform/shared/widgets/empty_state.dart';
import 'package:tenders_platform/shared/widgets/layout/dashboard_page_background.dart';
import 'package:tenders_platform/shared/widgets/loading_screen.dart';

import '../../../../core/services/chat_service.dart';
import '../../../../shared/models/chat_models.dart';
import 'chat_page.dart';

class ConversationsPage extends StatefulWidget {
  const ConversationsPage({Key? key}) : super(key: key);

  @override
  State<ConversationsPage> createState() => _ConversationsPageState();
}

class _ConversationsPageState extends State<ConversationsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ChatService>(context, listen: false).fetchConversations();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: AppStrings.conversations(context),
        showBackButton: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.black),
            onPressed: () {
              Provider.of<ChatService>(context, listen: false)
                  .fetchConversations();
            },
          ),
        ],
      ),
      body: DashboardPageBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: Consumer<ChatService>(
                builder: (context, chatService, _) {
                  if (chatService.isLoading) {
                    return const LoadingScreen();
                  }

                  if (chatService.conversations.isEmpty) {
                    return EmptyState(
                      icon: Icons.chat_bubble_outline,
                      title: AppStrings.noConversations(context),
                      subtitle: AppStrings.noConversationsYet(context),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: chatService.conversations.length,
                    itemBuilder: (context, index) {
                      final conversation = chatService.conversations[index];
                      return ConversationTile(
                        conversation: conversation,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChatPage(
                                conversationId: conversation.id,
                                conversationTitle:
                                    conversation.otherParticipant?.name ??
                                        AppStrings.chat(context),
                              ),
                            ),
                          ).then((_) {
                            if (!context.mounted) return;
                            Provider.of<ChatService>(context, listen: false)
                                .fetchConversations();
                          });
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ConversationTile extends StatelessWidget {
  final Conversation conversation;
  final VoidCallback onTap;

  const ConversationTile({
    Key? key,
    required this.conversation,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DashboardSurfaceCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        onTap: onTap,
        leading: Stack(
          children: [
            CircleAvatar(
              backgroundColor: AppColors.primary.withValues(alpha: 0.12),
              child: Text(
                conversation.otherParticipant?.name[0] ?? '?',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (conversation.unreadCount > 0)
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: AppColors.error,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 20,
                    minHeight: 20,
                  ),
                  child: Center(
                    child: Text(
                      conversation.unreadCount > 99
                          ? '99+'
                          : conversation.unreadCount.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                conversation.otherParticipant?.name ??
                    AppStrings.conversation(context),
                style: TextStyle(
                  fontWeight: conversation.unreadCount > 0
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
            ),
            if (conversation.isMuted)
              const Icon(Icons.volume_off, size: 16, color: AppColors.gray),
          ],
        ),
        subtitle: Text(
          conversation.lastMessage?.body ?? AppStrings.noMessagesYet(context),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: conversation.unreadCount > 0 ? Colors.black : AppColors.gray,
            fontWeight: conversation.unreadCount > 0
                ? FontWeight.w500
                : FontWeight.normal,
          ),
        ),
        trailing: Text(
          _formatTimeString(
            context,
            conversation.lastActivityAt ?? conversation.createdAt,
          ),
          style: const TextStyle(fontSize: 12, color: AppColors.gray),
        ),
      ),
    );
  }

  String _formatTimeString(BuildContext context, dynamic time) {
    if (time is String) {
      return time;
    }

    if (time is DateTime) {
      final now = DateTime.now();
      final difference = now.difference(time);

      if (difference.inDays > 0) {
        return '${difference.inDays}${AppStrings.daysAbbr(context)}';
      } else if (difference.inHours > 0) {
        return '${difference.inHours}${AppStrings.hoursAbbr(context)}';
      } else if (difference.inMinutes > 0) {
        return '${difference.inMinutes}${AppStrings.minutesAbbr(context)}';
      } else {
        return AppStrings.nowAbbr(context);
      }
    }

    return '';
  }
}
