import 'package:flutter/material.dart';
import 'package:tenders_platform/core/constants/colors.dart';

class LogoHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const LogoHeader({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        // Logo
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(
            Icons.gavel_rounded,
            color: AppColors.white,
            size: 32,
          ),
        ),
        const SizedBox(height: 20),
        // Title
        Text(
          title,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 8),
        // Subtitle
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 16,
            color: AppColors.gray,
          ),
        ),
      ],
    );
  }
}