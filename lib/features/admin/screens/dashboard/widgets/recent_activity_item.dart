// lib/features/admin/screens/dashboard/widgets/recent_activity_item.dart
import 'package:flutter/material.dart';
import 'package:tenders_platform/core/constants/colors.dart';

class RecentActivityItem extends StatelessWidget {
  final String title;
  final String description;
  final String time;
  final String type;
  final VoidCallback? onTap;

  const RecentActivityItem({
    super.key,
    required this.title,
    required this.description,
    required this.time,
    required this.type,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: _buildIcon(type),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(description),
          const SizedBox(height: 4),
          Text(
            time,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }

  Widget _buildIcon(String type) {
    IconData icon;
    Color color;

    switch (type) {
      case 'provider':
        icon = Icons.business;
        color = Colors.orange;
        break;
      case 'tender':
        icon = Icons.gavel;
        color = Colors.green;
        break;
      case 'bid':
        icon = Icons.attach_money;
        color = AppColors.primary;
        break;
      case 'system':
        icon = Icons.settings;
        color = const Color(0xFF0F5392);
        break;
      case 'user':
        icon = Icons.person_add;
        color = Colors.teal;
        break;
      default:
        icon = Icons.notifications;
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 18, color: color),
    );
  }
}
