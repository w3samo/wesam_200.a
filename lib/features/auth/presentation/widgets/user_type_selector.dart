import 'package:flutter/material.dart';
import 'package:tenders_platform/core/constants/colors.dart';

class UserTypeSelector extends StatelessWidget {
  final String selectedType;
  final Function(String) onChanged;

  const UserTypeSelector({
    super.key,
    required this.selectedType,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'اختر نوع الحساب',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.gray,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            // Company Option
            Expanded(
              child: InkWell(
                onTap: () => onChanged('company'),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: selectedType == 'company'
                        ? AppColors.primary.withValues(alpha: 0.1)
                        : AppColors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selectedType == 'company'
                          ? AppColors.primary
                          : AppColors.lightGray,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.business_outlined,
                        color: selectedType == 'company'
                            ? AppColors.primary
                            : AppColors.gray,
                        size: 32,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'شركة',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: selectedType == 'company'
                              ? AppColors.primary
                              : AppColors.gray,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'نشر مناقصات',
                        style: TextStyle(
                          fontSize: 12,
                          color: selectedType == 'company'
                              ? AppColors.primary
                              : AppColors.lightGray,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Provider Option
            Expanded(
              child: InkWell(
                onTap: () => onChanged('provider'),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: selectedType == 'provider'
                        ? AppColors.secondary.withValues(alpha: 0.1)
                        : AppColors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selectedType == 'provider'
                          ? AppColors.secondary
                          : AppColors.lightGray,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.handyman_outlined,
                        color: selectedType == 'provider'
                            ? AppColors.secondary
                            : AppColors.gray,
                        size: 32,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'مورد',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: selectedType == 'provider'
                              ? AppColors.secondary
                              : AppColors.gray,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'تقديم عروض',
                        style: TextStyle(
                          fontSize: 12,
                          color: selectedType == 'provider'
                              ? AppColors.secondary
                              : AppColors.lightGray,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
