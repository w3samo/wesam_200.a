// lib/features/tenders/presentation/pages/tender_details_page.dart
import 'package:flutter/material.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/services/tender_service.dart';
import 'package:tenders_platform/shared/models/tender_model.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';

class TenderDetailsPage extends StatefulWidget {
  final int tenderId;

  const TenderDetailsPage({super.key, required this.tenderId});

  @override
  State<TenderDetailsPage> createState() => _TenderDetailsPageState();
}

class _TenderDetailsPageState extends State<TenderDetailsPage> {
  final TenderService _tenderService = TenderService();
  TenderModel? _tender;
  bool _isLoading = true;
  List<dynamic> _attachments = [];

  @override
  void initState() {
    super.initState();
    _loadTenderDetails();
  }

  Future<void> _loadTenderDetails() async {
    try {
      final tender = await _tenderService.getTenderDetails(widget.tenderId);
      final attachments = await _tenderService.getTenderAttachments(widget.tenderId);

      setState(() {
        _tender = tender;
        _attachments = attachments;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading tender details: $e');
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('حدث خطأ في تحميل تفاصيل المناقصة'),
        ),
      );
    }
  }

  void _navigateToSubmitBid() {
    Navigator.pushNamed(
      context,
      '/provider/tenders/${widget.tenderId}/submit-bid',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'تفاصيل المناقصة',
        showBackButton: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _tender == null
          ? const Center(child: Text('لم يتم العثور على المناقصة'))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              _tender!.title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),

            // Company & Category
            Row(
              children: [
                _buildDetailItem(
                  Icons.business,
                  'الشركة: ${_tender!.companyName ?? "غير معروف"}',
                ),
                const SizedBox(width: 16),
                _buildDetailItem(
                  Icons.category,
                  'التصنيف: ${_tender!.categoryName ?? "غير معروف"}',
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Budget & Location
            Row(
              children: [
                _buildDetailItem(
                  Icons.attach_money,
                  'الميزانية: ${_tender!.budget.toStringAsFixed(0)} ₪',
                ),
                const SizedBox(width: 16),
                _buildDetailItem(
                  Icons.location_on,
                  'المكان: ${_tender!.location}',
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Closing Date
            _buildDetailItem(
              Icons.calendar_today,
              'تاريخ الإغلاق: ${_tender!.closingDate.toString().split(' ')[0]}',
            ),
            const SizedBox(height: 16),

            // Days Left
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _tender!.daysLeft <= 3
                    ? AppColors.error.withOpacity(0.1)
                    : AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.timer,
                    color: _tender!.daysLeft <= 3
                        ? AppColors.error
                        : AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${_tender!.daysLeft} يوم متبقي',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _tender!.daysLeft <= 3
                          ? AppColors.error
                          : AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Description
            const Text(
              'الوصف',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _tender!.description,
              style: TextStyle(
                fontSize: 16,
                color: AppColors.darkGray,
              ),
            ),
            const SizedBox(height: 24),

            // Attachments
            if (_attachments.isNotEmpty) ...[
              const Text(
                'المرفقات',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              ..._attachments.map((attachment) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.attach_file),
                    title: Text(attachment['name'] ?? 'ملف'),
                    subtitle: Text(attachment['type'] ?? ''),
                    trailing: IconButton(
                      icon: const Icon(Icons.download),
                      onPressed: () {
                        // TODO: تنزيل المرفق
                      },
                    ),
                  ),
                );
              }).toList(),
            ],

            const SizedBox(height: 32),

            // Submit Bid Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _navigateToSubmitBid,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('تقديم عرض'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 8),
        Text(text),
      ],
    );
  }
}