import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/services/bid_service.dart';
import 'package:tenders_platform/shared/models/bid_model.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';
import 'package:tenders_platform/shared/widgets/empty_state.dart';
import 'package:tenders_platform/shared/widgets/loading_screen.dart';

import 'bid_details_page.dart';

class CompanyBidsPage extends StatefulWidget {
  const CompanyBidsPage({super.key});

  @override
  State<CompanyBidsPage> createState() => _CompanyBidsPageState();
}

class _CompanyBidsPageState extends State<CompanyBidsPage> {
  final BidService _bidService = BidService();

  List<BidModel> _bids = [];
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';
  String _selectedFilter = 'all';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  Map<String, dynamic> _stats = {
    'total': 0,
    'pending': 0,
    'accepted': 0,
    'rejected': 0,
    'tenders': 0,
    'avgAmount': 0.0,
  };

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
      final bids = await _bidService.getCompanyBids(
        status: _selectedFilter == 'all' ? null : _selectedFilter,
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
      );

      if (!mounted) return;

      setState(() {
        _bids = bids;
        _isLoading = false;

        // حساب الإحصائيات محلياً
        _calculateStats();
      });

    } catch (e) {
      print('❌ خطأ في تحميل العروض: $e');

      if (!mounted) return;

      setState(() {
        _hasError = true;
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  void _calculateStats() {
    final total = _bids.length;
    final pending = _bids.where((b) => b.isPending).length;
    final accepted = _bids.where((b) => b.isAccepted).length;
    final rejected = _bids.where((b) => !b.isPending && !b.isAccepted).length;
    final tenders = _bids.map((b) => b.tenderId).toSet().length;
    final avgAmount = total > 0
        ? _bids.fold(0.0, (sum, bid) => sum + bid.financialAmount) / total
        : 0.0;

    setState(() {
      _stats = {
        'total': total,
        'pending': pending,
        'accepted': accepted,
        'rejected': rejected,
        'tenders': tenders,
        'avgAmount': avgAmount,
      };
    });
  }

  Future<void> _refreshData() async {
    await _loadData();
  }

  void _onSearch(String query) {
    setState(() {
      _searchQuery = query;
    });
    Future.delayed(const Duration(milliseconds: 500), () {
      _loadData();
    });
  }

  void _onFilterChanged(String filter) {
    setState(() {
      _selectedFilter = filter;
    });
    _loadData();
  }

  List<BidModel> get _filteredBids {
    return _bids.where((bid) {
      if (_selectedFilter == 'all') return true;
      if (_selectedFilter == 'pending') return bid.isPending;
      if (_selectedFilter == 'accepted') return bid.isAccepted;
      if (_selectedFilter == 'rejected') return !bid.isPending && !bid.isAccepted;
      return true;
    }).toList();
  }

  void _navigateToTenderBids(int tenderId, String tenderTitle) {
    // سنضيف هذا لاحقاً
  }

  void _navigateToBidDetails(int bidId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => BidDetailsPage(bidId: bidId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'عروض مناقصاتي',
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

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchController,
            onChanged: _onSearch,
            decoration: InputDecoration(
              hintText: 'بحث في العروض...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                  _onSearch('');
                },
              )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.lightGray),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
          ),
        ),

        _buildStatsSection(),

        _buildFiltersSection(),

        Expanded(
          child: RefreshIndicator(
            onRefresh: _refreshData,
            color: AppColors.primary,
            child: _bids.isEmpty
                ? EmptyState(
              icon: Icons.request_quote_outlined,
              title: 'لا توجد عروض',
              subtitle: 'لم يتم تقديم أي عروض على مناقصاتك بعد',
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
        ),
      ],
    );
  }

  Widget _buildStatsSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppColors.primary.withOpacity(0.05),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatItem(
                'إجمالي العروض',
                _stats['total'].toString(),
                Icons.list_alt,
                AppColors.primary,
              ),
              _buildStatItem(
                'قيد المراجعة',
                _stats['pending'].toString(),
                Icons.pending,
                AppColors.warning,
              ),
              _buildStatItem(
                'مقبولة',
                _stats['accepted'].toString(),
                Icons.check_circle,
                AppColors.success,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatItem(
                'مناقصات',
                _stats['tenders'].toString(),
                Icons.assignment,
                AppColors.info,
              ),
              _buildStatItem(
                'متوسط السعر',
                '${(_stats['avgAmount'] as double).toStringAsFixed(0)} ₪',
                Icons.attach_money,
                AppColors.secondary,
              ),
              Container(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.black,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: AppColors.gray,
          ),
        ),
      ],
    );
  }

  Widget _buildFiltersSection() {
    final filters = [
      {'value': 'all', 'label': 'الكل', 'color': AppColors.primary},
      {'value': 'pending', 'label': 'قيد المراجعة', 'color': AppColors.warning},
      {'value': 'accepted', 'label': 'مقبول', 'color': AppColors.success},
      {'value': 'rejected', 'label': 'مرفوض', 'color': AppColors.error},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: filters.map((filter) {
          final isSelected = _selectedFilter == filter['value'];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              selected: isSelected,
              onSelected: (selected) => _onFilterChanged(filter['value'] as String),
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
    );
  }

  Widget _buildBidCard(BidModel bid) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () => _navigateToBidDetails(bid.id),
        borderRadius: BorderRadius.circular(12),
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
                          bid.tender?.title ?? 'مناقصة',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.black,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          bid.user?.name ?? 'مورد',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.gray,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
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

              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildDetailItem(
                    Icons.attach_money,
                    '${bid.financialAmount.toStringAsFixed(0)} ₪',
                    AppColors.primary,
                  ),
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
                      child: const Text('تفاصيل العرض'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _navigateToTenderBids(
                        bid.tenderId,
                        bid.tender?.title ?? 'المناقصة',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.secondary,
                        foregroundColor: AppColors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('كل عروض المناقصة'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String text, Color color) {
    return Column(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(height: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: 12,
            color: AppColors.black,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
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