// lib/features/financial/presentation/controllers/payment_flow_coordinator.dart
import 'package:flutter/material.dart';

import '../../../../shared/models/tender_model.dart';
import '../../../tenders/presentation/pages/close_tender_page.dart';
import '../pages/payment_proof_upload_page.dart';
import '../pages/transaction_details_page.dart';

class PaymentFlowCoordinator {
  static Future<void> navigateToPaymentProof(
    BuildContext context,
    int tenderId, {
    String tenderTitle = '',
  }) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PaymentProofUploadPage(
          tenderId: tenderId,
          tenderTitle: tenderTitle,
        ),
      ),
    );

    if (result == true) {
      if (!context.mounted) return;
      // تم رفع الإيصال بنجاح، الانتقال للخطوة التالية
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('انتظر تأكيد الإدارة للدفع...'),
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  static Future<void> navigateToCloseTender(
    BuildContext context,
    int tenderId, {
    TenderModel? tender,
  }) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CloseTenderPage(
          tenderId: tenderId,
          tender: tender,
        ),
      ),
    );

    if (result == true) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('سيتم تحويل المبلغ للمزود بعد التأكد من إتمام العمل'),
          duration: Duration(seconds: 4),
        ),
      );
    }
  }

  static Future<void> navigateToTransactionDetails(
    BuildContext context,
    int transactionId,
  ) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => TransactionDetailsPage(
          transactionId: transactionId,
        ),
      ),
    );
  }

  static void showPaymentFlowInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('رحلة الدفع الكاملة'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildFlowStep(
                '1. اختيار الفائز',
                'اختيار أفضل عرض للمناقصة',
                Icons.emoji_events,
              ),
              _buildFlowStep(
                '2. رفع إثبات الدفع',
                'رفع إيصال التحويل البنكي',
                Icons.receipt_long,
              ),
              _buildFlowStep(
                '3. تأكيد الإدارة',
                'مراجعة الإيصال من قبل الإدارة',
                Icons.verified,
              ),
              _buildFlowStep(
                '4. إغلاق المناقصة',
                'تقييم العمل وإغلاق المناقصة',
                Icons.task_alt,
              ),
              _buildFlowStep(
                '5. تحويل المبلغ',
                'تحويل المبلغ للمزود بعد التأكد',
                Icons.payments,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('فهمت'),
          ),
        ],
      ),
    );
  }

  static Widget _buildFlowStep(
      String title, String description, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF0F5392)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
