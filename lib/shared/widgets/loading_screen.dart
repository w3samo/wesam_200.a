import 'package:flutter/material.dart';
import 'package:tenders_platform/core/constants/colors.dart';

class LoadingScreen extends StatelessWidget {
  final String? message;
  final Color? color;

  const LoadingScreen({
    super.key,
    this.message,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 50,
            height: 50,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: AppColors.primary,
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: 20),
            Text(
              message!,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.gray,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
