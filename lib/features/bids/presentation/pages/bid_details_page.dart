import 'dart:convert';
import 'package:flutter/material.dart';

import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/constants/strings.dart';
import 'package:tenders_platform/core/services/bid_service.dart';
import 'package:tenders_platform/shared/models/bid_model.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';
import 'package:tenders_platform/shared/widgets/empty_state.dart';
import 'package:tenders_platform/shared/widgets/layout/dashboard_page_background.dart';
import 'package:tenders_platform/shared/widgets/loading_screen.dart';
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

  @override
  void initState() {
    super.initState();
    _checkUserType();
    _loadBidDetails();
  }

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
      // تم التصحيح
    }
  }

  // في دالة _loadBidDetails
  Future<void> _loadBidDetails() async {
    try {
      final bid = await _bidService.getBidDetails(widget.bidId);

      if (mounted) {
        setState(() {
          _bid = bid;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);

        String errorMessage = e.toString().replaceAll('Exception: ', '');

        // رسائل مخصصة
        if (errorMessage.contains('غير موجود في مناقصاتك')) {
          errorMessage = 'هذا العرض ليس ضمن مناقصاتك';
        } else if (errorMessage.contains('لا توجد عروض')) {
          errorMessage = 'لا توجد عروض في مناقصاتك بعد';
        } else if (errorMessage.contains('لست مزود خدمة')) {
          errorMessage =
              'عذراً، لا يمكنك مشاهدة تفاصيل هذا العرض لأنك لست مزود خدمة';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'pending':
        return AppStrings.pending(context);
      case 'accepted':
        return AppStrings.accepted(context);
      case 'rejected':
        return AppStrings.rejected(context);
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

  Future<void> _acceptBid() async {
    final bid = _bid;
    if (bid == null) return;
    setState(() => _isProcessing = true);
    try {
      final result = await _bidService.selectWinningBid(bid.tenderId, bid.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                result['message']?.toString() ?? 'تم اختيار العرض الفائز')),
      );
      await _loadBidDetails();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('فشل اختيار العرض الفائز: $e')),
      );
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: AppStrings.bidDetails(context),
        showBackButton: true,
      ),
      body: DashboardPageBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: _buildBody(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return LoadingScreen(message: AppStrings.loading(context));
    }

    if (_bid == null) {
      return EmptyState(
        icon: Icons.request_quote_outlined,
        title: AppStrings.bidNotFound(context),
        subtitle: AppStrings.errorOccurred(context),
        actionText: AppStrings.back(context),
        onAction: () => Navigator.pop(context),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStatusCard(),
          const SizedBox(height: 24),
          if (_bid!.tender != null) ...[
            _buildSectionTitle(AppStrings.tender(context)),
            DashboardSurfaceCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(_bid!.tender!.title),
                subtitle: Text(
                  '${AppStrings.budget(context)}: ${_bid!.tender!.budget.toStringAsFixed(0)} ILS',
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
          _buildSectionTitle(AppStrings.financialDetails(context)),
          _buildFinancialCard(),
          const SizedBox(height: 24),
          _buildSectionTitle(AppStrings.technicalProposal(context)),
          _buildTextCard(_bid!.technicalProposal),
          const SizedBox(height: 24),
          if (_bid!.notes.isNotEmpty) ...[
            _buildSectionTitle(AppStrings.notes(context)),
            _buildTextCard(_bid!.notes),
            const SizedBox(height: 24),
          ],
          // أزرار الإجراءات
          if (_isCompany && _bid!.status == 'pending')
            _buildAcceptBidButton()
          else if (!_isCompany && _bid!.status == 'pending')
            _buildProviderActionButtons(),
        ],
      ),
    );
  }

  Widget _buildStatusCard() {
    return DashboardSurfaceCard(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _getStatusColor(_bid!.status).withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _getStatusColor(_bid!.status).withValues(alpha: 0.18),
          ),
        ),
        child: Row(
          children: [
            Icon(
              _getStatusIcon(_bid!.status),
              color: _getStatusColor(_bid!.status),
              size: 26,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _getStatusText(_bid!.status),
                style: TextStyle(
                  fontSize: 17,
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
    return DashboardSurfaceCard(
      child: Column(
        children: [
          _buildDetailRow(
            AppStrings.financialAmount(context),
            _bid!.currency != null
                ? '${_bid!.financialAmount.toStringAsFixed(0)} ${_getCurrencySymbol(_bid!.currency)}'
                : '${_bid!.financialAmount.toStringAsFixed(0)} ILS',
          ),
          const Divider(),
          _buildDetailRow(
            AppStrings.executionDuration(context),
            '${_bid!.durationDays} ${AppStrings.days(context)}',
          ),
        ],
      ),
    );
  }

  Widget _buildTextCard(String text) {
    return DashboardSurfaceCard(
      child: Text(
        text,
        style: const TextStyle(height: 1.5),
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
          color: AppColors.black,
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.gray)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildAcceptBidButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isProcessing ? null : _acceptBid,
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isProcessing
            ? const CircularProgressIndicator(color: Colors.white)
            : Text(AppStrings.selectAsWinner(context)),
      ),
    );
  }

  Widget _buildProviderActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _isProcessing ? null : _editBid,
            icon: const Icon(Icons.edit),
            label: Text(AppStrings.edit(context)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.warning,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _isProcessing ? null : _deleteBid,
            icon: const Icon(Icons.delete),
            label: Text(AppStrings.delete(context)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _editBid() async {
    if (_bid == null) return;

    final amountController =
        TextEditingController(text: _bid!.financialAmount.toStringAsFixed(0));
    final durationController =
        TextEditingController(text: _bid!.durationDays.toString());
    final proposalController =
        TextEditingController(text: _bid!.technicalProposal);
    final notesController = TextEditingController(text: _bid!.notes);
    String selectedCurrency =
        _bid!.currency?.toUpperCase() == 'USD' ? 'USD' : 'ILS';

    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setInnerState) => AlertDialog(
          title: Text(AppStrings.edit(context)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: AppStrings.financialAmount(context),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: durationController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: AppStrings.executionDuration(context),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: selectedCurrency,
                  items: const [
                    DropdownMenuItem(value: 'ILS', child: Text('ILS شيكل')),
                    DropdownMenuItem(value: 'USD', child: Text('\$ دولار')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setInnerState(() => selectedCurrency = value);
                    }
                  },
                  decoration: const InputDecoration(
                    labelText: 'العملة',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: proposalController,
                  minLines: 3,
                  maxLines: 5,
                  decoration: InputDecoration(
                    labelText: AppStrings.technicalProposal(context),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: notesController,
                  minLines: 2,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: AppStrings.notes(context),
                    border: const OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(AppStrings.cancel(context)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(AppStrings.saveChanges(context)),
            ),
          ],
        ),
      ),
    );

    if (shouldSave != true) return;

    final amount = double.tryParse(amountController.text.trim());
    final duration = int.tryParse(durationController.text.trim());
    final proposal = proposalController.text.trim();
    if (amount == null ||
        amount <= 0 ||
        duration == null ||
        duration <= 0 ||
        proposal.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى إدخال بيانات صحيحة قبل الحفظ'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isProcessing = true);
    try {
      final updated = await _bidService.updateBid(
        bidId: _bid!.id,
        financialAmount: amount,
        durationDays: duration,
        technicalProposal: proposal,
        notes: notesController.text.trim(),
        currency: selectedCurrency,
      );
      if (!mounted) return;
      setState(() => _bid = updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم تعديل العرض بنجاح'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppStrings.error(context)}: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<void> _deleteBid() async {
    if (_bid == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.confirmDelete(context)),
        content: const Text('هل أنت متأكد من حذف هذا العرض؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppStrings.cancel(context)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: Text(AppStrings.delete(context)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isProcessing = true);

      try {
        await _bidService.deleteBid(_bid!.id);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم حذف العرض بنجاح'),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.pop(context, true);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${AppStrings.error(context)}: $e'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isProcessing = false);
        }
      }
    }
  }

  // دالة مساعدة لتحويل اسم العملة إلى رمز
  String _getCurrencySymbol(String? currency) {
    if (currency == null || currency.isEmpty) return 'ILS';
    if (currency.toLowerCase().contains('دولار') ||
        currency.toLowerCase().contains('dollar') ||
        currency.toLowerCase().contains('\$') ||
        currency.toUpperCase() == 'USD') {
      return '\$';
    }
    if (currency.toLowerCase().contains('شيكل') ||
        currency.toLowerCase().contains('shekel') ||
        currency.toUpperCase() == 'ILS') {
      return 'ILS';
    }
    return 'ILS';
  }
}
