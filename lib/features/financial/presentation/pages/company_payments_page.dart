import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/constants/strings.dart'; // âœ… ط¥ط¶ط§ظپط©
import 'package:tenders_platform/core/services/payment_service.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';
import 'package:tenders_platform/shared/widgets/empty_state.dart';
import 'package:tenders_platform/shared/widgets/layout/dashboard_page_background.dart';
import 'package:tenders_platform/shared/widgets/loading_screen.dart';
import 'package:tenders_platform/core/services/tender_service.dart';

import '../../../../shared/models/tender_model.dart';

class CompanyPaymentsPage extends StatefulWidget {
  const CompanyPaymentsPage({super.key});

  @override
  State<CompanyPaymentsPage> createState() => _CompanyPaymentsPageState();
}

class _CompanyPaymentsPageState extends State<CompanyPaymentsPage> {
  final PaymentService _paymentService = PaymentService();
  final TenderService _tenderService = TenderService();

  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';

  // ط¨ظٹط§ظ†ط§طھ ط§ظ„ط¥ط­طµط§ط¦ظٹط§طھ
  double _totalSpent = 0.0;
  double _pendingPayments = 0.0;
  double _completedPayments = 0.0;
  int _transactionCount = 0;
  double _averageTransaction = 0.0;

  // ط§ظ„ط¨ظٹط§ظ†ط§طھ ط§ظ„ظپط¹ظ„ظٹط© ظ…ظ† API
  List<dynamic> _transactions = [];

  // طھط¨ظˆظٹط¨ط§طھ ط§ظ„طµظپط­ط©
  int _selectedTab =
      0; // 0: ظ†ط¸ط±ط© ط¹ط§ظ…ط©طŒ 1: ط§ظ„ظ…ط¹ط§ظ…ظ„ط§طھطŒ 2: ط§ظ„ظپظˆط§طھظٹط±

  @override
  void initState() {
    super.initState();
    _loadPaymentData();
  }

  Future<void> _loadPaymentData() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      // 1. ط¬ظ„ط¨ ط¥ط­طµط§ط¦ظٹط§طھ ط·ط§ظ„ط¨ ط§ظ„ط®ط¯ظ…ط©
      final statsResponse = await _paymentService.getPaymentStats();

      if (statsResponse['success'] == true && statsResponse['data'] != null) {
        final stats = statsResponse['data'] as Map<String, dynamic>;

        setState(() {
          _totalSpent = (stats['totalSpent'] ?? 0.0).toDouble();
          _pendingPayments = (stats['pendingPayments'] ?? 0.0).toDouble();
          _completedPayments = (stats['completedPayments'] ?? 0.0).toDouble();
          _transactionCount = stats['transactionCount'] ?? 0;
          _averageTransaction = (stats['averageTransaction'] ?? 0.0).toDouble();
        });
      }

      // 2. ط¬ظ„ط¨ ظ…ط¹ط§ظ…ظ„ط§طھ ط·ط§ظ„ط¨ ط§ظ„ط®ط¯ظ…ط© (ط§ظ„طھط­ظˆظٹظ„ط§طھ ط§ظ„ط¨ظ†ظƒظٹط©)
      final transactionsResponse =
          await _paymentService.getFinancialTransactions();
      if (transactionsResponse['success'] == true &&
          transactionsResponse['data'] != null) {
        final transactionsData =
            transactionsResponse['data'] as Map<String, dynamic>;

        // طھط­ظ‚ظ‚ ظ…ظ† ط¨ظ†ظٹط© ط§ظ„ط±ط¯
        if (transactionsData['data'] is List) {
          setState(() {
            _transactions = transactionsData['data'] as List<dynamic>;
          });
        } else if (transactionsData is List) {
          setState(() {
            _transactions = transactionsData as List<dynamic>;
          });
        }
      }

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _hasError = true;
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _refreshData() async {
    await _loadPaymentData();
  }

  // ط¯ط§ظ„ط© ط§ظ„ط­ط§ظ„ط§طھ ط§ظ„ظ…ط­ط¯ط«ط©
  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'paid':
      case 'confirmed':
      case 'payment_confirmed':
        return AppColors.success;
      case 'pending':
      case 'processing':
      case 'payment_pending':
        return AppColors.warning;
      case 'under_review':
        return AppColors.info;
      case 'payment_rejected':
        return AppColors.error;
      case 'upcoming':
      case 'unpaid':
        return AppColors.info;
      case 'failed':
      case 'rejected':
        return AppColors.error;
      default:
        return AppColors.gray;
    }
  }

  // ط¯ط§ظ„ط© ظ†طµ ط§ظ„ط­ط§ظ„ط© ط§ظ„ظ…ط­ط¯ط«ط©
  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'paid':
        return AppStrings.completed(context); // âœ…
      case 'payment_confirmed':
        return AppStrings.paymentConfirmed(context); // âœ…
      case 'under_review':
        return AppStrings.underReview(context); // âœ…
      case 'payment_pending':
        return AppStrings.paymentPending(context); // âœ…
      case 'payment_rejected':
        return AppStrings.paymentRejected(context); // âœ…
      case 'pending':
        return AppStrings.pending(context); // âœ…
      case 'upcoming':
        return AppStrings.upcoming(context); // âœ…
      case 'unpaid':
        return AppStrings.unpaid(context); // âœ…
      case 'confirmed':
        return AppStrings.confirmed(context); // âœ…
      case 'processing':
        return AppStrings.processing(context); // âœ…
      case 'failed':
        return AppStrings.failed(context); // âœ…
      case 'rejected':
        return AppStrings.rejected(context); // âœ…
      default:
        return status;
    }
  }

  String _getTypeText(String type) {
    switch (type.toLowerCase()) {
      case 'payment':
        return AppStrings.payment(context); // âœ…
      case 'deposit':
        return AppStrings.deposit(context); // âœ…
      case 'withdrawal':
        return AppStrings.withdrawal(context); // âœ…
      case 'refund':
        return AppStrings.refund(context); // âœ…
      case 'fee':
        return AppStrings.fee(context); // âœ…
      case 'commission':
        return AppStrings.commission(context); // âœ…
      default:
        return type;
    }
  }

  Widget _getTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'payment':
        return const Icon(Icons.payment_outlined);
      case 'deposit':
        return const Icon(Icons.account_balance_wallet_outlined);
      case 'withdrawal':
        return const Icon(Icons.money_off_outlined);
      case 'refund':
        return const Icon(Icons.refresh_outlined);
      case 'fee':
        return const Icon(Icons.receipt_outlined);
      case 'commission':
        return const Icon(Icons.percent_outlined);
      default:
        return const Icon(Icons.attach_money_outlined);
    }
  }

  // ط¯ط§ظ„ط© ظ„ط¹ط±ط¶ ظ‚ط§ط¦ظ…ط© ط§ظ„ظ…ظ†ط§ظ‚طµط§طھ ط§ظ„طھظٹ طھط­طھط§ط¬ ط±ظپط¹ ط¥ظٹطµط§ظ„
  Future<void> _showTendersForPayment() async {
    try {
      final myTenders = await _tenderService.getMyTenders();
      final pageContext = context;

      final tendersNeedingPayment = myTenders
          .where((tender) =>
              tender.status == TenderModel.paymentPending ||
              tender.status == TenderModel.paymentRejected)
          .toList();

      if (tendersNeedingPayment.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.noTendersForPayment(context)), // âœ…
            backgroundColor: AppColors.info,
          ),
        );
        return;
      }

      if (!pageContext.mounted) return;
      showDialog(
        context: pageContext,
        builder: (dialogContext) => AlertDialog(
          title: Text(AppStrings.selectTenderForReceipt(context)), // âœ…
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: tendersNeedingPayment.length,
              itemBuilder: (context, index) {
                final tender = tendersNeedingPayment[index];
                return ListTile(
                  leading: tender.status == TenderModel.paymentRejected
                      ? const Icon(Icons.warning, color: AppColors.error)
                      : const Icon(Icons.payment, color: AppColors.warning),
                  title: Text(tender.title),
                  subtitle: Text(
                      '${AppStrings.budget(context)}: ${tender.budget.toStringAsFixed(0)} شيكل'), // âœ…
                  trailing: Chip(
                    label: Text(
                      tender.status == TenderModel.paymentRejected
                          ? AppStrings.rejected(context) // âœ…
                          : AppStrings.paymentPending(context), // âœ…
                    ),
                    backgroundColor:
                        tender.status == TenderModel.paymentRejected
                            ? AppColors.error.withValues(alpha: 0.1)
                            : AppColors.warning.withValues(alpha: 0.1),
                    labelStyle: TextStyle(
                      color: tender.status == TenderModel.paymentRejected
                          ? AppColors.error
                          : AppColors.warning,
                    ),
                  ),
                  onTap: () {
                    Navigator.of(dialogContext).pop();
                    pageContext.go(
                      '/company/tenders/${tender.id}/upload-proof',
                      extra: {'tenderTitle': tender.title},
                    );
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(AppStrings.cancel(context)), // âœ…
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppStrings.errorOccurred(context)}: $e'), // âœ…
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: AppStrings.paymentsAndRevenue(context), // âœ…
        showBackButton: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.black),
            onPressed: _refreshData,
            tooltip: AppStrings.refresh(context), // âœ…
          ),
        ],
      ),
      body: DashboardPageBackground(
        child: SafeArea(
          child: _buildBody(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return LoadingScreen(
          message: AppStrings.loadingFinancialData(context)); // âœ…
    }

    if (_hasError) {
      return EmptyState(
        icon: Icons.error_outline,
        title: AppStrings.errorOccurred(context), // âœ…
        subtitle: _errorMessage,
        actionText: AppStrings.retry(context), // âœ…
        onAction: _refreshData,
      );
    }

    return Column(
      children: [
        // طھط¨ظˆظٹط¨ط§طھ ط§ظ„طھظ†ظ‚ظ„
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: DashboardSurfaceCard(
                padding: EdgeInsets.zero,
                child: _buildTabs(),
              ),
            ),
          ),
        ),

        // ظ…ط­طھظˆظ‰ ط§ظ„طھط¨ظˆظٹط¨ ط§ظ„ظ…ط­ط¯ط¯
        Expanded(
          child: RefreshIndicator(
            onRefresh: _refreshData,
            color: AppColors.primary,
            child: _selectedTab == 0
                ? _buildOverviewTab()
                : _buildTransactionsTab(),
          ),
        ),
      ],
    );
  }

  Widget _buildTabs() {
    // ط·ط§ظ„ط¨ ط§ظ„ط®ط¯ظ…ط© ظ„ظٹط³ ظ„ط¯ظٹظ‡ط§ ظپظˆط§طھظٹط±طŒ ظپظ‚ط· طھط¨ظˆظٹط¨ط§ظ†
    final tabs = [
      AppStrings.overview(context),
      AppStrings.transactions(context)
    ]; // âœ…

    return Row(
      children: tabs.asMap().entries.map((entry) {
        final index = entry.key;
        final title = entry.value;
        final isSelected = _selectedTab == index;

        return Expanded(
          child: InkWell(
            onTap: () {
              setState(() {
                _selectedTab = index;
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: isSelected ? AppColors.primary : AppColors.lightGray,
                    width: isSelected ? 3 : 1,
                  ),
                ),
              ),
              child: Center(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? AppColors.primary : AppColors.gray,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildQuickStats(),
                const SizedBox(height: 24),
                _buildPaymentSummary(),
                const SizedBox(height: 24),
                _buildRecentTransactionsPreview(),
                const SizedBox(height: 24),
                _buildQuickActions(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickStats() {
    final stats = [
      (
        AppStrings.totalSpent(context), // âœ…
        '${_totalSpent.toStringAsFixed(0)} شيكل',
        Icons.attach_money_outlined,
        AppColors.primary
      ),
      (
        AppStrings.pendingAmount(context), // âœ…
        '${_pendingPayments.toStringAsFixed(0)} شيكل',
        Icons.pending_actions_outlined,
        AppColors.warning
      ),
      (
        AppStrings.completedPayments(context), // âœ…
        '${_completedPayments.toStringAsFixed(0)} شيكل',
        Icons.check_circle_outline,
        AppColors.success
      ),
      (
        AppStrings.transactions(context), // âœ…
        _transactionCount.toString(),
        Icons.list_alt_outlined,
        AppColors.info
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.quickStats(context), // âœ…
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: AppColors.black,
          ),
        ),
        const SizedBox(height: 16),
        DashboardSurfaceCard(
          padding: const EdgeInsets.all(12),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final crossAxisCount = width >= 920 ? 4 : 2;
              final ratio = width >= 920 ? 2.15 : 2.0;

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: stats.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: ratio,
                ),
                itemBuilder: (context, index) {
                  final stat = stats[index];
                  return _buildStatCard(
                    title: stat.$1,
                    value: stat.$2,
                    icon: stat.$3,
                    color: stat.$4,
                    iconColor: stat.$4,
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.18)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, color: iconColor, size: 17),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.gray,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.black,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentSummary() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.paymentSummary(context), // âœ…
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: 16),

          // ط±ط³ظ… ط¨ظٹط§ظ†ظٹ ظ…ط¨ط³ط·
          _buildPaymentChart(),
          const SizedBox(height: 20),

          // طھظپط§طµظٹظ„ ط§ظ„ظ†ط³ط¨
          Column(
            children: [
              _buildPaymentDetail(
                AppStrings.completed(context), // âœ…
                _completedPayments,
                _totalSpent,
                AppColors.success,
              ),
              _buildPaymentDetail(
                AppStrings.pendingAmount(context), // âœ…
                _pendingPayments,
                _totalSpent,
                AppColors.warning,
              ),
              _buildPaymentDetail(
                AppStrings.averageTransaction(context), // âœ…
                _averageTransaction,
                _totalSpent,
                AppColors.info,
                showPercent: false,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentChart() {
    final total = _totalSpent;
    final completedPercent = total > 0 ? (_completedPayments / total) : 0;
    final pendingPercent = total > 0 ? (_pendingPayments / total) : 0;

    return Column(
      children: [
        // ط§ظ„ط±ط³ظ… ط§ظ„ط¨ظٹط§ظ†ظٹ
        Container(
          height: 20,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: AppColors.lightGray,
          ),
          child: Row(
            children: [
              if (completedPercent > 0)
                Expanded(
                  flex: (completedPercent * 100).toInt(),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: AppColors.success,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(10),
                        bottomLeft: Radius.circular(10),
                      ),
                    ),
                  ),
                ),
              if (pendingPercent > 0)
                Expanded(
                  flex: (pendingPercent * 100).toInt(),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.warning,
                      borderRadius: pendingPercent == 1
                          ? BorderRadius.circular(10)
                          : completedPercent == 0
                              ? const BorderRadius.only(
                                  topLeft: Radius.circular(10),
                                  bottomLeft: Radius.circular(10),
                                )
                              : const BorderRadius.only(
                                  topRight: Radius.circular(10),
                                  bottomRight: Radius.circular(10),
                                ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // ط§ظ„ظ…ظپطھط§ط­
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildChartLegend(
              AppStrings.completed(context), // âœ…
              AppColors.success,
              completedPercent.toDouble(),
            ),
            _buildChartLegend(
              AppStrings.pendingAmount(context), // âœ…
              AppColors.warning,
              pendingPercent.toDouble(),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildChartLegend(String label, Color color, double percent) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '$label (${(percent * 100).toStringAsFixed(1)}%)',
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.gray,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentDetail(
      String label, double amount, double total, Color color,
      {bool showPercent = true}) {
    final percent = total > 0 ? (amount / total * 100) : 0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.black,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${amount.toStringAsFixed(0)} شيكل',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.black,
                ),
              ),
              if (showPercent)
                Text(
                  '${percent.toStringAsFixed(1)}%',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.gray,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecentTransactionsPreview() {
    final recentTransactions = _transactions.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppStrings.recentTransactions(context), // âœ…
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.black,
              ),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _selectedTab = 1;
                });
              },
              child: Text(
                AppStrings.viewAll(context), // âœ…
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (recentTransactions.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                AppStrings.noRecentTransactions(context), // âœ…
                style: const TextStyle(
                  color: AppColors.gray,
                ),
              ),
            ),
          )
        else
          ...recentTransactions.map((transaction) {
            return _buildTransactionCard(transaction, isPreview: true);
          }).toList(),
      ],
    );
  }

  Widget _buildTransactionsTab() {
    return Column(
      children: [
        _buildTransactionFilters(),
        Expanded(
          child: _transactions.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    const SizedBox(height: 32),
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1100),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: EmptyState(
                            icon: Icons.receipt_long_outlined,
                            title: AppStrings.noTransactions(context),
                            subtitle: AppStrings.noTransactionsYet(context),
                            actionText: AppStrings.refresh(context),
                            onAction: _refreshData,
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: _transactions.length,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  itemBuilder: (context, index) {
                    final transaction = _transactions[index];
                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1100),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: _buildTransactionCard(transaction),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildTransactionFilters() {
    return Container(
      color: AppColors.white,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: AppStrings.searchTransactions(context),
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: AppColors.background,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.filter_list),
                  onSelected: (value) {
                    // ï؟½ï؟½ï؟½ï؟½ï؟½ ï؟½ï؟½ï؟½ï؟½ï؟½ï؟½
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'all',
                      child: Text(AppStrings.allTransactions(context)),
                    ),
                    PopupMenuItem(
                      value: 'completed',
                      child: Text(AppStrings.completedOnly(context)),
                    ),
                    PopupMenuItem(
                      value: 'pending',
                      child: Text(AppStrings.pendingOnly(context)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionCard(dynamic transaction, {bool isPreview = false}) {
    final type = transaction['type']?.toString() ?? 'payment';

    // طھط­ظˆظٹظ„ ط§ظ„ظ…ط¨ظ„ط؛ ط¨ط´ظƒظ„ ط¢ظ…ظ† ط¥ظ„ظ‰ double
    double amount = 0.0;
    if (transaction['amount'] != null) {
      if (transaction['amount'] is int) {
        amount = (transaction['amount'] as int).toDouble();
      } else if (transaction['amount'] is double) {
        amount = transaction['amount'] as double;
      } else if (transaction['amount'] is String) {
        amount = double.tryParse(transaction['amount'].toString()) ?? 0.0;
      } else if (transaction['amount'] is num) {
        amount = (transaction['amount'] as num).toDouble();
      }
    }

    final description = transaction['description']?.toString() ??
        AppStrings.transaction(context); // âœ…
    final date = transaction['created_at']?.toString() ??
        AppStrings.unknown(context); // âœ…
    final status = transaction['status']?.toString() ?? 'completed';
    final tenderTitle = transaction['tender_title']?.toString();
    final isPositive = type == 'refund' || type == 'withdrawal';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _getStatusColor(status).withValues(alpha: 0.14),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _getStatusColor(status).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _getStatusColor(status).withValues(alpha: 0.25),
                width: 1.2,
              ),
            ),
            child: _getTypeIcon(type),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.black,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (tenderTitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    tenderTitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.gray,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today,
                      size: 12,
                      color: AppColors.gray,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      date.length > 10 ? date.substring(0, 10) : date,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.gray,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(status).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _getStatusText(status),
                        style: TextStyle(
                          fontSize: 10,
                          color: _getStatusColor(status),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isPositive ? '+' : '-'}${amount.toStringAsFixed(0)} شيكل',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isPositive ? AppColors.success : AppColors.error,
                ),
              ),
              Text(
                _getTypeText(type),
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.gray,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.quickActions(context), // âœ…
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.black,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _buildActionButton(
              text: AppStrings.uploadReceipt(context), // âœ…
              icon: Icons.cloud_upload_outlined,
              color: AppColors.primary,
              onTap: _showTendersForPayment,
            ),
            _buildActionButton(
              text: AppStrings.downloadReport(context), // âœ…
              icon: Icons.download_outlined,
              color: AppColors.secondary,
              onTap: () {
                // طھط­ظ…ظٹظ„ طھظ‚ط±ظٹط± PDF
              },
            ),
            _buildActionButton(
              text: AppStrings.requestInvoice(context), // âœ…
              icon: Icons.receipt_long_outlined,
              color: AppColors.success,
              onTap: () async {
                final invoices = await _paymentService.getMyInvoices();
                if (invoices['success'] == true) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(AppStrings.invoicesFetched(context)), // âœ…
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              },
            ),
            _buildActionButton(
              text: AppStrings.myTransactions(context), // âœ…
              icon: Icons.list_alt_outlined,
              color: AppColors.info,
              onTap: () {
                setState(() {
                  _selectedTab = 1;
                });
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required String text,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: (MediaQuery.of(context).size.width - 56) / 2,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.white,
          foregroundColor: color,
          elevation: 1,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: color.withValues(alpha: 0.2),
              width: 1.5,
            ),
          ),
          shadowColor: color.withValues(alpha: 0.1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.black,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
