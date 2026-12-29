import 'package:flutter/material.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/services/bid_service.dart';
import 'package:tenders_platform/core/services/tender_service.dart';
import 'package:tenders_platform/features/bids/presentation/pages/bid_details_page.dart';
import 'package:tenders_platform/shared/models/bid_model.dart';
import 'package:tenders_platform/shared/models/tender_model.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';
import 'package:tenders_platform/shared/widgets/empty_state.dart';
import 'package:tenders_platform/shared/widgets/layout/dashboard_page_background.dart';
import 'package:tenders_platform/shared/widgets/loading_screen.dart';

import '../../../financial/presentation/pages/complete_payment_flow.dart';
import '../../../financial/presentation/pages/payment_proof_upload_page.dart'; // ط£ط¶ظپ ظ‡ط°ط§ ط§ظ„ط§ط³طھظٹط±ط§ط¯

class TenderBidsPage extends StatefulWidget {
  final int tenderId;

  const TenderBidsPage({super.key, required this.tenderId});

  @override
  State<TenderBidsPage> createState() => _TenderBidsPageState();
}

class _TenderBidsPageState extends State<TenderBidsPage> {
  final BidService _bidService = BidService();
  final TenderService _tenderService = TenderService();

  List<BidModel> _bids = [];
  TenderModel? _tender;
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';
  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final tender = await _tenderService.getTenderDetails(widget.tenderId);

      final bids = await _tenderService.getTenderBids(widget.tenderId);

      if (!mounted) return;

      setState(() {
        _tender = tender;
        _bids = bids;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _hasError = true;
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _refreshData() async {
    await _loadData();
  }

  Future<void> _selectWinningBid(int bidId) async {
    if (_tender == null) return;

    // تأكيد قبل الاختيار
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('اختيار الفائز'),
            content: const Text(
                'هل أنت متأكد من اختيار هذا العرض كفائز للمناقصة؟\n\nهذا الإجراء لا يمكن التراجع عنه.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                  foregroundColor: AppColors.white,
                ),
                child: const Text('تأكيد الاختيار'),
              ),
            ],
          ),
        ) ??
        false;

    if (!confirmed) return;

    try {
      // استخدام BidService لاختيار الفائز
      final result = await _bidService.selectWinningBid(_tender!.id, bidId);

      // إشعار النجاح
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'تم اختيار العرض الفائز بنجاح'),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 3),
          ),
        );
      }

      // تحديث البيانات
      await _refreshData();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('حدث خطأ: ${e.toString()}'),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  List<BidModel> get _filteredBids {
    switch (_selectedFilter) {
      case 'pending':
        return _bids.where((bid) => bid.isPending).toList();
      case 'accepted':
        return _bids.where((bid) => bid.isAccepted).toList();
      default:
        return _bids;
    }
  }

  // أضف هذه الدالة للملاحة إلى صفحة الدفع
  void _navigateToPaymentFlow(int tenderId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CompletePaymentFlowPage(
          tenderId: tenderId,
          tenderTitle: _tender?.title ?? '',
        ),
      ),
    );
  }

  // أضف هذه الدالة للملاحة إلى صفحة رفع إيصال الدفع
  void _navigateToPaymentProof(int tenderId, String tenderTitle) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PaymentProofUploadPage(
          tenderId: tenderId,
          tenderTitle: tenderTitle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: _tender?.title ?? 'عروض المناقصة',
        showBackButton: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.black),
            onPressed: _refreshData,
            tooltip: 'تحديث',
          ),
        ],
      ),
      body: DashboardPageBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: _buildBody(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingScreen(message: 'جاري تحميل العروض...');
    }

    if (_hasError) {
      return EmptyState(
        icon: Icons.error_outline,
        title: 'حدث خطأ',
        subtitle: _errorMessage,
        actionText: 'إعادة المحاولة',
        onAction: _refreshData,
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshData,
      color: AppColors.primary,
      child: Column(
        children: [
          // معلومات المناقصة
          if (_tender != null) _buildTenderInfo(),

          // الفلاتر
          _buildFilters(),

          // قائمة العروض
          Expanded(
            child: _bids.isEmpty
                ? EmptyState(
                    icon: Icons.request_quote_outlined,
                    title: 'لا توجد عروض',
                    subtitle: 'لم يتم تقديم أي عروض على هذه المناقصة بعد',
                    actionText: 'تحديث',
                    onAction: _refreshData,
                  )
                : ListView.builder(
                    itemCount: _filteredBids.length,
                    padding: const EdgeInsets.all(16),
                    itemBuilder: (context, index) {
                      final bid = _filteredBids[index];
                      return _buildBidCard(bid);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTenderInfo() {
    if (_tender == null) return const SizedBox();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: DashboardSurfaceCard(
        padding: const EdgeInsets.all(16),
        margin: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _tender!.title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.black,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  label: Text(
                    '${_tender!.budget.toStringAsFixed(0)} شيكل',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Chip(
                  backgroundColor: AppColors.success.withValues(alpha: 0.1),
                  label: Text(
                    '${_bids.length} عرض',
                    style: const TextStyle(
                      color: AppColors.success,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Chip(
                  backgroundColor:
                      _getStatusColor(_tender!.status).withValues(alpha: 0.1),
                  label: Text(
                    _getStatusText(_tender!.status),
                    style: TextStyle(
                      color: _getStatusColor(_tender!.status),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            if (_tender!.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                _tender!.description.length > 100
                    ? '${_tender!.description.substring(0, 100)}...'
                    : _tender!.description,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.gray,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFilters() {
    final filters = [
      {'value': 'all', 'label': 'جميع العروض', 'color': AppColors.primary},
      {'value': 'pending', 'label': 'قيد المراجعة', 'color': AppColors.warning},
      {
        'value': 'accepted',
        'label': 'العرض الفائز',
        'color': AppColors.success
      },
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: DashboardSurfaceCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        margin: EdgeInsets.zero,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: filters.map((filter) {
              final isSelected = _selectedFilter == filter['value'];
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _selectedFilter = filter['value'] as String;
                    });
                  },
                  label: Text(
                    filter['label'] as String,
                    style: TextStyle(
                      color: isSelected
                          ? AppColors.white
                          : filter['color'] as Color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  selectedColor: filter['color'] as Color,
                  backgroundColor:
                      (filter['color'] as Color).withValues(alpha: 0.1),
                  checkmarkColor: AppColors.white,
                  side: BorderSide(
                    color: (filter['color'] as Color).withValues(alpha: 0.3),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildBidCard(BidModel bid) {
    final isWinning = bid.isAccepted;
    final canSelectWinning =
        !isWinning && bid.isPending && _tender?.isActive == true;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bid.user?.name ?? 'مزود خدمة',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (bid.user?.email != null)
                        Text(
                          bid.user!.email!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.gray,
                          ),
                        ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${bid.financialAmount.toStringAsFixed(0)} شيكل',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _getBidStatusColor(bid.status),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getBidStatusColor(bid.status)
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _getBidStatusText(bid.status),
                        style: TextStyle(
                          fontSize: 12,
                          color: _getBidStatusColor(bid.status),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 16),

            // ظ…ط¹ظ„ظˆظ…ط§طھ ط¥ط¶ط§ظپظٹط©
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                _buildDetailItem(
                  Icons.calendar_today,
                  '${bid.durationDays} يوم',
                  AppColors.info,
                ),
                _buildDetailItem(
                  Icons.schedule,
                  _formatDate(bid.createdAt),
                  AppColors.secondary,
                ),
                if (isWinning)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.emoji_events,
                            size: 14, color: AppColors.success),
                        SizedBox(width: 4),
                        Text(
                          'فائز',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.success,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 12),

            // ملخص العرض التقني
            if (bid.technicalProposal.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'ملخص العرض:',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    bid.technicalProposal.length > 80
                        ? '${bid.technicalProposal.substring(0, 80)}...'
                        : bid.technicalProposal,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.gray,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),

            const SizedBox(height: 16),

            // زر رفع إيصال الدفع (يظهر فقط للعرض الفائز وعندما تكون المناقصة awarded)
            if (bid.isAccepted &&
                (_tender?.status == 'awarded' || bid.status == 'accepted'))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ElevatedButton(
                  onPressed: () => _navigateToPaymentProof(
                      bid.tenderId, _tender?.title ?? ''),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F5392),
                    minimumSize: const Size(double.infinity, 45),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.receipt_long, size: 20),
                      SizedBox(width: 8),
                      Text('رفع إيصال الدفع'),
                    ],
                  ),
                ),
              ),

            // زر متابعة رحلة الدفع (يظهر فقط للعرض الفائز)
            if (isWinning)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: ElevatedButton(
                  onPressed: () => _navigateToPaymentFlow(bid.tenderId),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: const Text('متابعة رحلة الدفع'),
                ),
              ),

            // الأزرار
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _navigateToBidDetails(bid.id),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('تفاصيل العرض'),
                  ),
                ),

                const SizedBox(width: 8),

                // زر الاختيار كفائز
                if (canSelectWinning)
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _selectWinningBid(bid.id),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                        foregroundColor: AppColors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.emoji_events, size: 16),
                          SizedBox(width: 4),
                          Text('اختيار كفائز'),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String text, Color color) {
    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.gray,
          ),
        ),
      ],
    );
  }

  void _navigateToBidDetails(int bidId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => BidDetailsPage(bidId: bidId),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 30) {
      return '${difference.inDays ~/ 30} شهر';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} يوم';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ساعة';
    } else {
      return 'الآن';
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'open':
      case 'active':
        return AppColors.success;
      case 'pending':
        return AppColors.warning;
      case 'closed':
      case 'completed':
        return AppColors.error;
      case 'awarded':
        return const Color(0xFF0F5392);
      default:
        return AppColors.gray;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'open':
        return 'مفتوحة';
      case 'active':
        return 'نشطة';
      case 'pending':
        return 'قيد المراجعة';
      case 'closed':
        return 'مغلقة';
      case 'completed':
        return 'مكتملة';
      case 'awarded':
        return 'تمت الترسية';
      default:
        return status;
    }
  }

  Color _getBidStatusColor(String status) {
    switch (status.toLowerCase()) {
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

  String _getBidStatusText(String status) {
    switch (status.toLowerCase()) {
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
}
