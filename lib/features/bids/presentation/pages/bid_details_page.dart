// lib/features/bids/presentation/pages/bid_details_page.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/services/bid_service.dart';
import 'package:tenders_platform/shared/models/bid_model.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';

import '../../../../core/utils/storage.dart';

class BidDetailsPage extends StatefulWidget {
  final int bidId;

  const BidDetailsPage({
    super.key,
    required this.bidId,
  });

  @override
  State<BidDetailsPage> createState() => _BidDetailsPageState();
}

class _BidDetailsPageState extends State<BidDetailsPage> {
  final BidService _bidService = BidService();

  BidModel? _bid;
  bool _isLoading = true;
  bool _isProcessing = false;
  bool _isCompany = false;

  /* ===================== Lifecycle ===================== */

  @override
  void initState() {
    super.initState();
    _checkUserType();
    _loadBidDetails();
  }

  /* ===================== Data ===================== */

  Future<void> _checkUserType() async {
    try {
      final storage = Storage();
      final userData = await storage.getUserData();

      if (userData != null) {
        final user = jsonDecode(userData);
        setState(() {
          _isCompany = user['type'] == 'company';
        });
      }
    } catch (e) {
      debugPrint('Error checking user type: $e');
    }
  }

  Future<void> _loadBidDetails() async {
    try {
      final bid = await _bidService.getBidDetails(widget.bidId);
      setState(() {
        _bid = bid;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading bid details: $e');
      setState(() => _isLoading = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('حدث خطأ: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  /* ===================== Helpers ===================== */

  String _getStatusText(String status) {
    switch (status) {
      case 'pending':
        return 'قيد المراجعة';
      case 'accepted':
        return 'مقبول';
      case 'rejected':
        return 'مرفوض';
      default:
        return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return AppColors.warning;
      case 'accepted':
        return AppColors.success;
      case 'rejected':
        return AppColors.error;
      default:
        return AppColors.gray;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.pending;
      case 'accepted':
        return Icons.check_circle;
      case 'rejected':
        return Icons.cancel;
      default:
        return Icons.help_outline;
    }
  }

  /* ===================== UI ===================== */

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(
        title: 'تفاصيل العرض',
        showBackButton: true,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_bid == null) {
      return const Center(child: Text('لم يتم العثور على العرض'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStatusCard(),
          const SizedBox(height: 24),

          if (_bid!.tender != null) ...[
            _buildSectionTitle('المناقصة'),
            Card(
              child: ListTile(
                title: Text(_bid!.tender!.title),
                subtitle: Text(
                  '${_bid!.tender!.budget.toStringAsFixed(0)} ₪',
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],

          _buildSectionTitle('التفاصيل المالية'),
          _buildFinancialCard(),
          const SizedBox(height: 24),

          _buildSectionTitle('العرض التقني'),
          _buildTextCard(_bid!.technicalProposal),
          const SizedBox(height: 24),

          if (_bid!.notes != null && _bid!.notes!.isNotEmpty) ...[
            _buildSectionTitle('ملاحظات'),
            _buildTextCard(_bid!.notes!),
            const SizedBox(height: 24),
          ],

          /// زر اختيار العرض الفائز (للشركة فقط)
          if (_isCompany && _bid!.status == 'pending')
            _buildAcceptBidButton(),
        ],
      ),
    );
  }

  /* ===================== Components ===================== */

  Widget _buildStatusCard() {
    return Card(
      color: _getStatusColor(_bid!.status).withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              _getStatusIcon(_bid!.status),
              color: _getStatusColor(_bid!.status),
              size: 30,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                _getStatusText(_bid!.status),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _getStatusColor(_bid!.status),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFinancialCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildDetailRow(
              'القيمة المالية',
              '${_bid!.financialAmount.toStringAsFixed(0)} ₪',
            ),
            const Divider(),
            _buildDetailRow(
              'مدة التنفيذ',
              '${_bid!.durationDays} يوم',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextCard(String text) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(text),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: AppColors.gray)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildAcceptBidButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isProcessing ? null : () {},
        child: _isProcessing
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text('اختيار هذا العرض كفائز'),
      ),
    );
  }
}
