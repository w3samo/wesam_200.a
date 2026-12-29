import 'package:flutter/material.dart';
import 'package:tenders_platform/core/constants/colors.dart';

class LogoHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final String logoAssetPath;

  const LogoHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.logoAssetPath = 'assets/images/logo.png',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 8),
          Image.asset(
            logoAssetPath,
            width: 168,
            height: 168,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.image_not_supported_outlined,
              color: AppColors.primary,
              size: 56,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              color: AppColors.gray,
            ),
          ),
        ],
      ),
    );
  }
}
