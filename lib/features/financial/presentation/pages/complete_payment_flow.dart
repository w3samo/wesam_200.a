import 'package:flutter/material.dart';
import 'package:tenders_platform/core/constants/strings.dart'; // ✅ إضافة
import 'package:tenders_platform/features/financial/presentation/controllers/payment_flow_coordinator.dart';

class CompletePaymentFlowPage extends StatelessWidget {
  final int tenderId;
  final String tenderTitle;

  const CompletePaymentFlowPage({
    super.key,
    required this.tenderId,
    required this.tenderTitle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${AppStrings.paymentFlow(context)} - $tenderTitle'), // ✅
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // خطوات الرحلة
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      AppStrings.paymentSteps(context), // ✅
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildFlowStep(
                        AppStrings.step1UploadProof(context), 1, true), // ✅
                    _buildFlowStep(
                        AppStrings.step2WaitForAdmin(context), 2, false), // ✅
                    _buildFlowStep(
                        AppStrings.step3CloseTender(context), 3, false), // ✅
                    _buildFlowStep(AppStrings.step4TransferToProvider(context),
                        4, false), // ✅
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // الأزرار الرئيسية
            ElevatedButton(
              onPressed: () => PaymentFlowCoordinator.navigateToPaymentProof(
                context,
                tenderId,
              ),
              child: Text(AppStrings.startUploadReceipt(context)), // ✅
            ),

            const SizedBox(height: 12),

            OutlinedButton(
              onPressed: () =>
                  PaymentFlowCoordinator.showPaymentFlowInfo(context),
              child: Text(AppStrings.viewFlowInfo(context)), // ✅
            ),

            const SizedBox(height: 12),

            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(AppStrings.goBack(context)), // ✅
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFlowStep(String title, int stepNumber, bool isActive) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: isActive ? const Color(0xFF0F5392) : Colors.grey[300],
        child: Text(
          '$stepNumber',
          style: TextStyle(
            color: isActive ? Colors.white : Colors.grey[700],
          ),
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          color: isActive ? Colors.black : Colors.grey[600],
        ),
      ),
      trailing: isActive
          ? const Icon(Icons.arrow_forward, color: Color(0xFF0F5392))
          : const Icon(Icons.lock, color: Colors.grey),
    );
  }
}
