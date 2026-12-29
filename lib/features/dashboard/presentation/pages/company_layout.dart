import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/constants/strings.dart';
import 'package:tenders_platform/core/services/chat_service.dart';

class CompanyLayout extends StatefulWidget {
  const CompanyLayout({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  @override
  State<CompanyLayout> createState() => _CompanyLayoutState();
}

class _CompanyLayoutState extends State<CompanyLayout> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.navigationShell.currentIndex;
  }

  void _onItemTapped(int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: widget.navigationShell,
      bottomNavigationBar: Consumer<ChatService>(
        builder: (context, chatService, _) {
          return Container(
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.95),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFDDE8FF)),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: BottomNavigationBar(
                currentIndex: _selectedIndex,
                onTap: _onItemTapped,
                type: BottomNavigationBarType.fixed,
                backgroundColor: Colors.transparent,
                selectedItemColor: AppColors.primary,
                unselectedItemColor: AppColors.gray,
                selectedLabelStyle: const TextStyle(
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.w700,
                  fontSize: 10.5,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.w500,
                  fontSize: 10.5,
                ),
                items: [
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.dashboard_outlined),
                    activeIcon: const Icon(Icons.dashboard),
                    label: AppStrings.home(context),
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.note_add_outlined),
                    activeIcon: const Icon(Icons.note_add),
                    label: AppStrings.tenders(context),
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.gavel_outlined),
                    activeIcon: const Icon(Icons.gavel),
                    label: AppStrings.bids(context),
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.payments_outlined),
                    activeIcon: const Icon(Icons.payments),
                    label: AppStrings.payments(context),
                  ),
                  BottomNavigationBarItem(
                    icon: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const Icon(Icons.chat_bubble_outline),
                        if (chatService.unreadCount > 0)
                          Positioned(
                            top: -8,
                            right: -8,
                            child: _buildUnreadBadge(chatService.unreadCount),
                          ),
                      ],
                    ),
                    activeIcon: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const Icon(Icons.chat_bubble),
                        if (chatService.unreadCount > 0)
                          Positioned(
                            top: -8,
                            right: -8,
                            child: _buildUnreadBadge(chatService.unreadCount),
                          ),
                      ],
                    ),
                    label: AppStrings.chat(context),
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.person_outline),
                    activeIcon: const Icon(Icons.person),
                    label: AppStrings.profile(context),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildUnreadBadge(int count) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: const BoxDecoration(
        color: Colors.red,
        shape: BoxShape.circle,
      ),
      constraints: const BoxConstraints(
        minWidth: 18,
        minHeight: 18,
      ),
      child: Center(
        child: Text(
          count > 99 ? '99+' : count.toString(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
