// E:\last tenders_platform\lib\shared\widgets\badges\notification_badge.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/services/chat_service.dart';

class ChatBadge extends StatelessWidget {
  final Widget child;
  final Color? badgeColor;
  final Color? textColor;
  final double? size;

  const ChatBadge({
    Key? key,
    required this.child,
    this.badgeColor,
    this.textColor,
    this.size,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<ChatService>(
      builder: (context, chatService, _) {
        final unreadCount = chatService.unreadCount;

        return Badge(
          label: Text(
            unreadCount > 99 ? '99+' : unreadCount.toString(),
            style: TextStyle(
              color: textColor ?? Colors.white,
              fontSize: size != null ? size! * 0.6 : 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: badgeColor ?? Colors.red,
          smallSize: size ?? 18,
          largeSize: size ?? 22,
          offset: const Offset(5, -5),
          isLabelVisible: unreadCount > 0,
          child: child,
        );
      },
    );
  }
}

// 🎯 **بادج مخصص للأيقونة في الـ BottomNavigationBar**
class BottomNavChatBadge extends StatelessWidget {
  final bool isSelected;
  final VoidCallback onTap;

  const BottomNavChatBadge({
    Key? key,
    required this.isSelected,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Consumer<ChatService>(
        builder: (context, chatService, _) {
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.chat_bubble_outline,
                    color: isSelected ? const Color(0xFF0F5392) : Colors.grey,
                    size: 26,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'المحادثات',
                    style: TextStyle(
                      color: isSelected ? const Color(0xFF0F5392) : Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              if (chatService.unreadCount > 0)
                Positioned(
                  top: -2,
                  right: -2,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 20,
                      minHeight: 20,
                    ),
                    child: Center(
                      child: Text(
                        chatService.unreadCount > 99
                            ? '99+'
                            : chatService.unreadCount.toString(),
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
          );
        },
      ),
    );
  }
}
