import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/constants/strings.dart';
import 'package:tenders_platform/core/services/bid_service.dart';
import 'package:tenders_platform/shared/models/bid_model.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';
import 'package:tenders_platform/shared/widgets/empty_state.dart';
import 'package:tenders_platform/shared/widgets/layout/dashboard_page_background.dart';
import 'package:tenders_platform/shared/widgets/loading_screen.dart';

class MyBidsPage extends StatefulWidget {
  const MyBidsPage({super.key});

  @override
  State<MyBidsPage> createState() => _MyBidsPageState();
}

class _MyBidsPageState extends State<MyBidsPage> {
  final BidService _bidService = BidService();

  List<BidModel> _bids = [];
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';
  String _selectedStatus = 'all';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  final List<String> _statusFilters = [
    'all',
    'pending',
    'accepted',
    'rejected'
  ];

  Map<String, dynamic> _stats = {
    'total': 0,
    'pending': 0,
    'accepted': 0,
    'rejected': 0,
    'avgAmount': 0.0,
  };

  @override
  void initState() {
    super.initState();
    _loadBids();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // ✅ يمكن إضافة هذا إذا أردت التحديث عند العودة للصفحة
    // لكننا سنستخدم الطريقة الأفضل مع Navigator.pop
  }

  Future<void> _loadBids() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final bids = await _bidService.getProviderBids(
        status: _selectedStatus == 'all' ? null : _selectedStatus,
      );

      if (!mounted) return;

      setState(() {
        _bids = bids;
        _isLoading = false;
        _calculateStats();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
        _errorMessage = e.toString();
      });
    }
  }

  void _calculateStats() {
    final total = _bids.length;
    final pending = _bids.where((b) => b.isPending).length;
    final accepted = _bids.where((b) => b.isAccepted).length;
    final rejected = _bids.where((b) => !b.isPending && !b.isAccepted).length;
    final avgAmount = total > 0
        ? _bids.fold(0.0, (sum, bid) => sum + bid.financialAmount) / total
        : 0.0;

    _stats = {
      'total': total,
      'pending': pending,
      'accepted': accepted,
      'rejected': rejected,
      'avgAmount': avgAmount,
    };
  }

  List<BidModel> get _filteredBids {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return _bids;

    return _bids.where((bid) {
      final title = bid.tender?.title.toLowerCase() ?? '';
      final proposal = bid.technicalProposal.toLowerCase();
      final notes = bid.notes.toLowerCase();
      final amount = bid.financialAmount.toStringAsFixed(0);

      return title.contains(query) ||
          proposal.contains(query) ||
          notes.contains(query) ||
          amount.contains(query);
    }).toList();
  }

  void _onSearch(String query) {
    setState(() {
      _searchQuery = query;
    });
  }

  // ✅ التعديل المهم هنا - انتظار نتيجة العودة من صفحة التفاصيل
  void _navigateToBidDetails(int bidId) async {
    // انتظر نتيجة العودة من صفحة التفاصيل
    final result = await context.push('/provider/bids/$bidId');

    // إذا تم حذف أو تعديل العرض، قم بتحديث القائمة
    if (result == true ||
        result == 'refresh' ||
        result == 'updated' ||
        result == 'deleted') {
      _loadBids();
    }
  }

  void _navigateToTenderDetails(int tenderId) {
    context.push('/provider/tenders/$tenderId');
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return AppStrings.pendingReview(context);
      case 'accepted':
        return AppStrings.accepted(context);
      case 'rejected':
        return AppStrings.rejected(context);
      default:
        return status;
    }
  }

  Color _getStatusColor(String status) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: AppStrings.myBids(context),
        showBackButton: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.black),
            onPressed: _loadBids,
            tooltip: AppStrings.refresh(context),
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
      return LoadingScreen(message: AppStrings.loadingBids(context));
    }

    if (_hasError) {
      return EmptyState(
        icon: Icons.error_outline,
        title: AppStrings.errorOccurred(context),
        subtitle: _errorMessage,
        actionText: AppStrings.retry(context),
        onAction: _loadBids,
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: DashboardSurfaceCard(
            padding: const EdgeInsets.all(14),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearch,
              decoration: InputDecoration(
                hintText: AppStrings.searchBids(context),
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
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.lightGray),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
            ),
          ),
        ),
        _buildStatsSection(),
        _buildFiltersSection(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadBids,
            color: AppColors.primary,
            child: _filteredBids.isEmpty
                ? EmptyState(
                    icon: Icons.request_quote_outlined,
                    title: AppStrings.noBidsFound(context),
                    subtitle: AppStrings.noBidsFound(context),
                    actionText: AppStrings.refresh(context),
                    onAction: _loadBids,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filteredBids.length,
                    itemBuilder: (context, index) {
                      return _buildBidCard(_filteredBids[index]);
                    },
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DashboardSurfaceCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildStatItem(
              AppStrings.totalBids(context),
              _stats['total'].toString(),
              Icons.list_alt,
              AppColors.primary,
            ),
            _buildStatItem(
              AppStrings.pendingReview(context),
              _stats['pending'].toString(),
              Icons.pending,
              AppColors.warning,
            ),
            _buildStatItem(
              AppStrings.accepted(context),
              _stats['accepted'].toString(),
              Icons.check_circle,
              AppColors.success,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(23),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppColors.black,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.gray),
        ),
      ],
    );
  }

  Widget _buildFiltersSection() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: _statusFilters.map((status) {
          final isSelected = _selectedStatus == status;
          final color =
              status == 'all' ? AppColors.primary : _getStatusColor(status);
          final label = status == 'all'
              ? AppStrings.all(context)
              : _getStatusText(status);

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _selectedStatus = status;
                });
                _loadBids();
              },
              label: Text(
                label,
                style: TextStyle(
                  color: isSelected ? AppColors.white : color,
                  fontWeight: FontWeight.w600,
                ),
              ),
              selectedColor: color,
              backgroundColor: color.withValues(alpha: 0.1),
              checkmarkColor: AppColors.white,
              side: BorderSide(color: color.withValues(alpha: 0.3)),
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
                    child: Text(
                      bid.tender?.title ?? AppStrings.unknownTender(context),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getStatusColor(bid.status).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _getStatusText(bid.status),
                      style: TextStyle(
                        color: _getStatusColor(bid.status),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildDetailItem(
                    Icons.attach_money,
                    bid.currency != null
                        ? '${bid.financialAmount.toStringAsFixed(0)} ${_getCurrencySymbol(bid.currency)}'
                        : '${bid.financialAmount.toStringAsFixed(0)} ILS',
                    AppColors.primary,
                  ),
                  _buildDetailItem(
                    Icons.calendar_today,
                    '${bid.durationDays} ${AppStrings.days(context)}',
                    AppColors.info,
                  ),
                  _buildDetailItem(
                    Icons.schedule,
                    _formatDate(bid.createdAt),
                    AppColors.secondary,
                  ),
                ],
              ),
              const SizedBox(height: 14),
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
                      child: Text(AppStrings.bidDetails(context)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _navigateToTenderDetails(bid.tenderId),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.secondary,
                        foregroundColor: AppColors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(AppStrings.tender(context)),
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
          style: const TextStyle(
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
      return '${difference.inDays ~/ 30} ${AppStrings.month(context)}';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} ${AppStrings.day(context)}';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ${AppStrings.hour(context)}';
    } else {
      return AppStrings.now(context);
    }
  }

  String _getCurrencySymbol(String? currency) {
    if (currency == null || currency.isEmpty) return 'ILS';
    if (currency.toLowerCase().contains('dollar') ||
        currency.toUpperCase() == 'USD') {
      return '\$';
    }
    if (currency.toLowerCase().contains('shekel') ||
        currency.toUpperCase() == 'ILS') {
      return 'ILS';
    }
    return 'ILS';
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
