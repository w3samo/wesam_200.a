import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/services/bid_service.dart';
import 'package:tenders_platform/core/services/tender_service.dart';
import 'package:tenders_platform/shared/models/bid_model.dart';
import 'package:tenders_platform/shared/models/tender_model.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';
import 'package:tenders_platform/shared/widgets/empty_state.dart';
import 'package:tenders_platform/shared/widgets/loading_screen.dart';

// أضف الاستيراد لـ BidDetailsPage
import 'bid_details_page.dart';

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

      // استخدام دالة getTenderBids من TenderService
      final bids = await _tenderService.getTenderBids(widget.tenderId);

      if (!mounted) return;

      setState(() {
        _tender = tender;
        _bids = bids;
        _isLoading = false;
      });

    } catch (e) {
      print('❌ خطأ في تحميل البيانات: $e');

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

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('اختيار الفائز'),
        content: const Text('هل أنت متأكد من اختيار هذا العرض كفائز للمناقصة؟\n\nهذا الإجراء لا يمكن التراجع عنه.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
            ),
            child: const Text('تأكيد'),
          ),
        ],
      ),
    ) ?? false;

    if (!confirmed) return;

    try {
      await _bidService.selectWinningBid(_tender!.id, bidId);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم اختيار العرض الفائز بنجاح'),
          backgroundColor: AppColors.success,
          duration: Duration(seconds: 3),
        ),
      );

      await _refreshData();

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ: ${e.toString()}'),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  List<BidModel> get _filteredBids {
    switch (_selectedFilter) {
      case 'pending':
        return _bids.where((bid) => bid.isPending).toList();
      case 'accepted':
        return _bids.where((bid) => bid.isAccepted).toList();
      case 'rejected':
        return _bids.where((bid) => !bid.isPending && !bid.isAccepted).toList();
      default:
        return _bids;
    }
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
      body: _buildBody(),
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
          if (_tender != null) _buildTenderInfo(),

          _buildFilters(),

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
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppColors.primary.withOpacity(0.05),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _tender!.title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Chip(
                backgroundColor: AppColors.primary.withOpacity(0.1),
                label: Text(
                  '${_tender!.budget.toStringAsFixed(0)} ₪',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Chip(
                backgroundColor: AppColors.success.withOpacity(0.1),
                label: Text(
                  '${_bids.length} عرض',
                  style: TextStyle(
                    color: AppColors.success,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    final filters = [
      {'value': 'all', 'label': 'الكل', 'color': AppColors.primary},
      {'value': 'pending', 'label': 'قيد المراجعة', 'color': AppColors.warning},
      {'value': 'accepted', 'label': 'مقبول', 'color': AppColors.success},
      {'value': 'rejected', 'label': 'مرفوض', 'color': AppColors.error},
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                    color: isSelected ? AppColors.white : filter['color'] as Color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                selectedColor: filter['color'] as Color,
                backgroundColor: (filter['color'] as Color).withOpacity(0.1),
                checkmarkColor: AppColors.white,
                side: BorderSide(
                  color: (filter['color'] as Color).withOpacity(0.3),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildBidCard(BidModel bid) {
    final isWinning = bid.isAccepted;
    final canSelectWinning = !isWinning && bid.isPending;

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
                        bid.user?.name ?? 'مورد',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 14,
                            color: AppColors.gray,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${bid.durationDays} يوم',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.gray,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${bid.financialAmount.toStringAsFixed(0)} ₪',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getBidStatusColor(bid.status).withOpacity(0.1),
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

            if (bid.technicalProposal.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ملخص العرض:',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    bid.technicalProposal.length > 100
                        ? '${bid.technicalProposal.substring(0, 100)}...'
                        : bid.technicalProposal,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.gray,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _navigateToBidDetails(bid.id),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('التفاصيل'),
                  ),
                ),

                const SizedBox(width: 8),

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
                          Text('فائز'),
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

  void _navigateToBidDetails(int bidId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => BidDetailsPage(bidId: bidId),
      ),
    );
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
}