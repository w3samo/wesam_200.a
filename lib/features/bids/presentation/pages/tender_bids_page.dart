import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/constants/strings.dart';
import 'package:tenders_platform/core/services/bid_service.dart';
import 'package:tenders_platform/core/services/tender_service.dart';
import 'package:tenders_platform/features/bids/viewmodels/bids_viewmodel.dart';
import 'package:tenders_platform/shared/models/bid_model.dart';
import 'package:tenders_platform/shared/models/tender_model.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';
import 'package:tenders_platform/shared/widgets/empty_state.dart';
import 'package:tenders_platform/shared/widgets/layout/dashboard_page_background.dart';
import 'package:tenders_platform/shared/widgets/loading_screen.dart';
import 'package:tenders_platform/core/utils/storage.dart';
import 'bid_details_page.dart';

class TenderBidsPage extends StatefulWidget {
  final int tenderId;

  const TenderBidsPage({super.key, required this.tenderId});

  @override
  State<TenderBidsPage> createState() => _TenderBidsPageState();
}

class _TenderBidsPageState extends State<TenderBidsPage> {
  final TenderService _tenderService = TenderService();

  List<BidModel> _bids = [];
  TenderModel? _tender;
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';
  String _selectedFilter = 'all';

  bool _isLoadingData = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bidsVM = Provider.of<BidsViewModel>(context, listen: false);
    bidsVM.getBidsForTender(widget.tenderId).then((bids) {
      if (mounted) {
        setState(() {
          _bids = bids;
        });
      }
    });
  }

  Future<void> _loadData() async {
    if (_isLoadingData) return;

    setState(() {
      _isLoadingData = true;
      _isLoading = true;
      _hasError = false;
    });

    try {
      final tender = await _tenderService.getTenderDetails(widget.tenderId);

      if (!mounted) return;
      final bidsVM = Provider.of<BidsViewModel>(context, listen: false);
      final bids =
          await bidsVM.getBidsForTender(widget.tenderId, forceRefresh: true);

      if (!mounted) return;

      setState(() {
        _tender = tender;
        _bids = bids;
        _isLoading = false;
        _isLoadingData = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _hasError = true;
        _errorMessage = e.toString();
        _isLoading = false;
        _isLoadingData = false;
      });
    }
  }

  Future<void> _refreshData() async {
    await _loadData();
  }

  Future<void> _selectWinningBid(int bidId) async {
    if (_tender == null) return;

    // طھط£ظƒظٹط¯ ظ‚ط¨ظ„ ط§ظ„ط§ط®طھظٹط§ط±
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(AppStrings.selectWinner(context)),
            content: Text(AppStrings.confirmSelectWinner(context)),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(AppStrings.cancel(context)),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                  foregroundColor: AppColors.white,
                ),
                child: Text(AppStrings.confirm(context)),
              ),
            ],
          ),
        ) ??
        false;

    if (!confirmed) return;

    try {
      final bidService = BidService();
      final storage = Storage();

      if (!mounted) return;
      final companyFallback = AppStrings.company(context);
      final bid = await bidService.getBidDetails(bidId);
      final companyName = await storage.getUserName() ?? companyFallback;

      final result = await bidService.selectWinningBidWithNotification(
        _tender!.id,
        bidId,
        _tender!.title,
        companyName,
        bid.financialAmount,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(result['message'] ?? AppStrings.winnerSelected(context)),
                const SizedBox(height: 4),
                Text(
                  AppStrings.notificationSentToProvider(context),
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 3),
          ),
        );
      }

      await _refreshData();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text('${AppStrings.errorOccurred(context)}: ${e.toString()}'),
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
        title: _tender?.title ?? AppStrings.tenderBids(context),
        showBackButton: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.black),
            onPressed: _isLoadingData ? null : _refreshData,
            tooltip: AppStrings.refresh(context),
          ),
        ],
      ),
      body: DashboardPageBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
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
                    title: AppStrings.noBids(context),
                    subtitle: AppStrings.noBidsOnThisTender(context),
                    actionText: AppStrings.refresh(context),
                    onAction: _refreshData,
                  )
                : ListView.builder(
                    key: ValueKey(
                        'bids_list_${_bids.length}'), // ظ…ظپطھط§ط­ ظپط±ظٹط¯ ظ„ظ„طھط­ط¯ظٹط«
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: DashboardSurfaceCard(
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
            Row(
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
                    AppStrings.bidsCountFormat(context, _bids.length),
                    style: const TextStyle(
                      color: AppColors.success,
                      fontWeight: FontWeight.bold,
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

  Widget _buildFilters() {
    final filters = [
      {
        'value': 'all',
        'label': AppStrings.all(context),
        'color': AppColors.primary
      },
      {
        'value': 'pending',
        'label': AppStrings.pendingReview(context),
        'color': AppColors.warning
      },
      {
        'value': 'accepted',
        'label': AppStrings.accepted(context),
        'color': AppColors.success
      },
      {
        'value': 'rejected',
        'label': AppStrings.rejected(context),
        'color': AppColors.error
      },
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: DashboardSurfaceCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
    final isProviderVerified = bid.user?.isVerified == true;
    final canSelectWinning = !isWinning && bid.isPending && isProviderVerified;

    return DashboardSurfaceCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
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
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              bid.user?.name ?? AppStrings.provider(context),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: AppColors.black,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            isProviderVerified
                                ? Icons.verified
                                : Icons.gpp_bad_outlined,
                            size: 17,
                            color: isProviderVerified
                                ? AppColors.success
                                : AppColors.error,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today,
                            size: 14,
                            color: AppColors.gray,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${bid.durationDays} ${AppStrings.days(context)}',
                            style: const TextStyle(
                              fontSize: 11,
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
                      bid.currency != null
                          ? '${bid.financialAmount.toStringAsFixed(0)} ${_getCurrencySymbol(bid.currency)}'
                          : '${bid.financialAmount.toStringAsFixed(0)} شيكل',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: _getBidStatusColor(bid.status)
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _getBidStatusText(bid.status),
                        style: TextStyle(
                          fontSize: 11,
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
                    AppStrings.bidSummary(context),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    bid.technicalProposal.length > 100
                        ? '${bid.technicalProposal.substring(0, 100)}...'
                        : bid.technicalProposal,
                    style: const TextStyle(
                      fontSize: 12,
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
                      side: const BorderSide(color: AppColors.primary),
                      minimumSize: const Size(0, 42),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(AppStrings.details(context)),
                  ),
                ),
                const SizedBox(width: 8),
                if (!isProviderVerified)
                  const Expanded(
                    child: Tooltip(
                      message: 'لا يمكن اختيار فائز من حساب غير موثق',
                      child: Icon(
                        Icons.info_outline,
                        color: AppColors.error,
                      ),
                    ),
                  )
                else if (canSelectWinning)
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _selectWinningBid(bid.id),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                        foregroundColor: AppColors.white,
                        minimumSize: const Size(0, 42),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.emoji_events, size: 16),
                          const SizedBox(width: 4),
                          Text(AppStrings.winner(context)),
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
        return AppStrings.pendingReview(context);
      case 'accepted':
        return AppStrings.accepted(context);
      case 'rejected':
        return AppStrings.rejected(context);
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

  String _getCurrencySymbol(String? currency) {
    if (currency == null || currency.isEmpty) return 'ILS';
    if (currency.toLowerCase().contains('دولار') ||
        currency.toLowerCase().contains('dollar') ||
        currency.toLowerCase().contains('\$') ||
        currency.toUpperCase() == 'USD') {
      return '\$';
    }
    return 'ILS';
  }
}
