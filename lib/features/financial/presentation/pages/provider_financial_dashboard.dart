import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/constants/strings.dart'; // âœ… ط¥ط¶ط§ظپط©
import 'package:tenders_platform/core/services/financial_service.dart';
import 'package:tenders_platform/shared/models/financial_model.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';
import 'package:tenders_platform/shared/widgets/layout/dashboard_page_background.dart';

class ProviderFinancialDashboard extends StatefulWidget {
  const ProviderFinancialDashboard({super.key});

  @override
  State<ProviderFinancialDashboard> createState() =>
      _ProviderFinancialDashboardState();
}

class _ProviderFinancialDashboardState
    extends State<ProviderFinancialDashboard> {
  final FinancialService _financialService = FinancialService();

  FinancialSummary _financialSummary = FinancialSummary(
    totalEarnings: 0,
    totalWithdrawals: 0,
    pendingAmount: 0,
    availableBalance: 0,
    commissionPaid: 0,
    transactionsCount: 0,
    pendingTransactions: 0,
    completedTransactions: 0,
  );

  List<FinancialTransaction> _recentTransactions = [];

  bool _isLoading = true;
  bool _hasError = false;

  // طھطµظپظٹط©

  @override
  void initState() {
    super.initState();
    _loadFinancialData();
  }

  Future<void> _loadFinancialData() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      // 1. ط¬ظ„ط¨ ط§ظ„ط±طµظٹط¯ ظ…ط¨ط§ط´ط±ط© ظ…ظ† API ط§ظ„ط¬ط¯ظٹط¯
      final balanceData = await _financialService.getProviderBalance();

      if (balanceData.isNotEmpty) {
        // ط¥ظ†ط´ط§ط، FinancialSummary ظ…ظ† ط§ظ„ط¨ظٹط§ظ†ط§طھ
        _financialSummary = FinancialSummary(
          totalEarnings: (balanceData['total_earnings'] ?? 0).toDouble(),
          totalWithdrawals: (balanceData['total_withdrawals'] ?? 0).toDouble(),
          pendingAmount: (balanceData['pending_amount'] ?? 0).toDouble(),
          availableBalance: (balanceData['available_balance'] ?? 0).toDouble(),
          commissionPaid: (balanceData['commission_paid'] ?? 0).toDouble(),
          transactionsCount: (balanceData['transactions_count'] ?? 0).toInt(),
          pendingTransactions:
              (balanceData['pending_transactions'] ?? 0).toInt(),
          completedTransactions:
              (balanceData['completed_transactions'] ?? 0).toInt(),
        );
      } else {
        _financialSummary =
            await _financialService.getProviderFinancialSummary();
      }

      // 2. ط¬ظ„ط¨ ط§ظ„ظ…ط¹ط§ظ…ظ„ط§طھ ط§ظ„ط£ط®ظٹط±ط©
      _recentTransactions =
          await _financialService.getFinancialTransactions(perPage: 5);

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  Future<void> _refreshData() async {
    await _loadFinancialData();
  }

  void _navigateToTransactions() {
    context.push('/provider/financial/transactions');
  }

  void _navigateToWithdrawalRequest() {
    _showWithdrawalDialog();
  }

  void _navigateToTransactionDetails(int transactionId) {
    context.push('/provider/financial/transactions/$transactionId');
  }

  void _showWithdrawalDialog() {
    final TextEditingController amountController = TextEditingController();
    final TextEditingController bankAccountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(AppStrings.withdrawalRequest(context)), // âœ…
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${AppStrings.availableBalance(context)}: ${_financialSummary.formattedAvailableBalance}', // âœ…
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: amountController,
                  decoration: InputDecoration(
                    labelText: AppStrings.requestedAmount(context), // âœ…
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.attach_money),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: bankAccountController,
                  decoration: InputDecoration(
                    labelText: AppStrings.bankAccountNumber(context), // âœ…
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.account_balance),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppStrings.withdrawalProcessTime(context), // âœ…
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.gray,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppStrings.cancel(context)), // âœ…
            ),
            ElevatedButton(
              onPressed: () async {
                final amount = double.tryParse(amountController.text) ?? 0;
                final bankAccount = bankAccountController.text.trim();

                if (amount <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content:
                          Text(AppStrings.enterValidAmount(context)), // âœ…
                      backgroundColor: AppColors.error,
                    ),
                  );
                  return;
                }

                if (bankAccount.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content:
                          Text(AppStrings.enterBankAccount(context)), // âœ…
                      backgroundColor: AppColors.error,
                    ),
                  );
                  return;
                }

                if (amount > _financialSummary.availableBalance) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content:
                          Text(AppStrings.amountExceedsBalance(context)), // âœ…
                      backgroundColor: AppColors.error,
                    ),
                  );
                  return;
                }

                Navigator.pop(context);

                // ط¥ط±ط³ط§ظ„ ط·ظ„ط¨ ط§ظ„ط³ط­ط¨
                try {
                  final success = await _financialService.requestWithdrawal(
                    amount,
                    bankAccount,
                  );

                  if (success) {
                    if (!context.mounted) return;
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                            AppStrings.withdrawalRequestSent(context)), // âœ…
                        backgroundColor: AppColors.success,
                      ),
                    );
                    await _refreshData();
                  }
                } catch (e) {
                  if (!context.mounted) return;
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          '${AppStrings.withdrawalFailed(context)}: $e'), // âœ…
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              },
              child: Text(AppStrings.confirmRequest(context)), // âœ…
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: AppStrings.financial(context), // âœ…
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
      return _buildLoading();
    }

    if (_hasError) {
      return _buildError();
    }

    return RefreshIndicator(
      onRefresh: _refreshData,
      color: AppColors.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ط§ظ„ظ…ط¨ظ„ط؛ ط§ظ„ظ…طھط§ط­
            _buildAvailableBalanceCard(),
            const SizedBox(height: 20),

            // ط§ظ„ط¥ط­طµط§ط¦ظٹط§طھ ط§ظ„ط³ط±ظٹط¹ط©
            _buildQuickStats(),
            const SizedBox(height: 20),

            // ط§ظ„ط¥ط¬ط±ط§ط،ط§طھ ط§ظ„ط³ط±ظٹط¹ط©
            _buildQuickActions(),
            const SizedBox(height: 20),

            // ط§ظ„ظ…ط¹ط§ظ…ظ„ط§طھ ط§ظ„ط£ط®ظٹط±ط©
            _buildRecentTransactions(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 20),
          Text(
            AppStrings.loadingFinancialData(context), // âœ…
            style: const TextStyle(
              color: AppColors.gray,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 80,
              color: AppColors.error,
            ),
            const SizedBox(height: 20),
            Text(
              AppStrings.errorOccurred(context), // âœ…
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              AppStrings.loadDataFailed(context), // âœ…
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: _refreshData,
              icon: const Icon(Icons.refresh),
              label: Text(AppStrings.retry(context)), // âœ…
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvailableBalanceCard() {
    // ط­ط³ط§ط¨ ط§ظ„ط±طµظٹط¯ ط§ظ„ظƒظ„ظٹ (ط§ظ„ظ…ظƒطھظ…ظ„ + ط§ظ„ظ…ط¹ظ„ظ‚)
    final totalBalance =
        _financialSummary.availableBalance + _financialSummary.pendingAmount;

    // طھط­ط¯ظٹط¯ ظ†ظˆط¹ ط§ظ„ظ…ط­طھظˆظ‰
    bool hasCompleted = _financialSummary.availableBalance > 0;
    bool hasPending = _financialSummary.pendingAmount > 0;

    // طھط­ط¯ظٹط¯ ط¹ظ†ظˆط§ظ† ط§ظ„ط¨ط·ط§ظ‚ط©
    String getCardTitle() {
      if (hasCompleted && hasPending) {
        return AppStrings.totalBalance(context); // âœ…
      } else if (hasCompleted) {
        return AppStrings.availableBalance(context); // âœ…
      } else if (hasPending) {
        return AppStrings.pendingAmount(context); // âœ…
      } else {
        return AppStrings.noTransactions(context); // âœ…
      }
    }

    // طھط­ط¯ظٹط¯ ط§ظ„ط£ظ„ظˆط§ظ†
    Color getCardColor() {
      if (hasCompleted && hasPending) {
        return const Color(0xFF0F5392); // ط£ط²ط±ظ‚ - ظ…ط®طھظ„ط·
      } else if (hasCompleted) {
        return const Color(0xFF4CAF50); // ط£ط®ط¶ط± - ظ…ظƒطھظ…ظ„ ظپظ‚ط·
      } else if (hasPending) {
        return const Color(0xFFFF9800); // ط¨ط±طھظ‚ط§ظ„ظٹ - ظ…ط¹ظ„ظ‚ ظپظ‚ط·
      } else {
        return const Color(0xFF9E9E9E); // ط±ظ…ط§ط¯ظٹ
      }
    }

    // ط§ط®طھظٹط§ط± ط§ظ„ظ…ط¨ظ„ط؛ ظ„ظ„ط¹ط±ط¶ ط§ظ„ط±ط¦ظٹط³ظٹ
    final displayBalance = totalBalance > 0 ? totalBalance : 0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            getCardColor(),
            getCardColor().withValues(alpha: 0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: getCardColor().withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            getCardTitle(),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${displayBalance.toStringAsFixed(0)} شيكل',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // ط§ظ„ظ…ظƒط§ط³ط¨ ط§ظ„ط¥ط¬ظ…ط§ظ„ظٹط© (ظƒظ„ ط§ظ„ط¯ط®ظ„)
              _buildBalanceInfo(
                AppStrings.totalEarnings(context), // âœ…
                '${_financialSummary.totalEarnings.toStringAsFixed(0)} شيكل',
                Icons.attach_money,
              ),

              // ط¹ط±ط¶ ط­ط³ط¨ ط§ظ„ط­ط§ظ„ط©
              if (hasPending)
                _buildBalanceInfo(
                  AppStrings.pendingApproval(context), // âœ…
                  '${_financialSummary.pendingAmount.toStringAsFixed(0)} شيكل',
                  Icons.pending,
                ),

              if (hasCompleted)
                _buildBalanceInfo(
                  AppStrings.completedEarnings(context), // âœ…
                  '${_financialSummary.availableBalance.toStringAsFixed(0)} شيكل',
                  Icons.check_circle,
                ),

              // ط¥ط°ط§ ظ„ط§ ظٹظˆط¬ط¯ ظ…ط¹ظ„ظ‚ ظˆظ„ط§ ظ…ظƒطھظ…ظ„
              if (!hasPending && !hasCompleted)
                _buildBalanceInfo(
                  AppStrings.transactionsCount(context), // âœ…
                  '${_financialSummary.transactionsCount}',
                  Icons.list,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceInfo(String title, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 18),
        const SizedBox(height: 3),
        Text(
          title,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.8),
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickStats() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.quickStats(context), // âœ…
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final crossAxisCount = width >= 960 ? 4 : 2;
            final ratio = width >= 960 ? 1.35 : 1.25;

            return GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: ratio,
              children: [
                _buildStatCard(
                  title: AppStrings.totalEarnings(context), // âœ…
                  value: _financialSummary.formattedTotalEarnings,
                  icon: Icons.attach_money_outlined,
                  color: AppColors.success,
                  iconColor: AppColors.success,
                ),
                _buildStatCard(
                  title: AppStrings.withdrawals(context), // âœ…
                  value:
                      '${_financialSummary.totalWithdrawals.toStringAsFixed(0)} شيكل',
                  icon: Icons.account_balance_wallet_outlined,
                  color: AppColors.secondary,
                  iconColor: AppColors.secondary,
                ),
                _buildStatCard(
                  title: AppStrings.commissionPaid(context), // âœ…
                  value:
                      '${_financialSummary.commissionPaid.toStringAsFixed(0)} شيكل',
                  icon: Icons.percent_outlined,
                  color: AppColors.warning,
                  iconColor: AppColors.warning,
                ),
                _buildStatCard(
                  title: AppStrings.transactionsCount(context), // âœ…
                  value: _financialSummary.transactionsCount.toString(),
                  icon: Icons.receipt_long_outlined,
                  color: AppColors.info,
                  iconColor: AppColors.info,
                ),
              ],
            );
          },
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
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: color.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.08),
                shape: BoxShape.circle,
                border: Border.all(
                  color: color.withValues(alpha: 0.15),
                  width: 1.5,
                ),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.gray,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ],
        ),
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
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _buildActionButton(
              text: AppStrings.withdrawalRequest(context), // âœ…
              icon: Icons.account_balance_wallet,
              color: AppColors.primary,
              onTap: _navigateToWithdrawalRequest,
            ),
            _buildActionButton(
              text: AppStrings.allTransactions(context), // âœ…
              icon: Icons.list_alt,
              color: AppColors.secondary,
              onTap: _navigateToTransactions,
            ),
            _buildActionButton(
              text: AppStrings.statement(context), // âœ…
              icon: Icons.description,
              color: AppColors.info,
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(AppStrings.comingSoon(context)), // âœ…
                  ),
                );
              },
            ),
            _buildActionButton(
              text: AppStrings.invoices(context), // âœ…
              icon: Icons.receipt,
              color: AppColors.warning,
              onTap: () {
                context.push('/provider/financial/invoices');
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

  Widget _buildRecentTransactions() {
    if (_recentTransactions.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.lightGray),
        ),
        child: Column(
          children: [
            Icon(
              Icons.account_balance_wallet_outlined,
              size: 60,
              color: AppColors.gray.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              AppStrings.noTransactionsYet(context), // âœ…
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              AppStrings.transactionsWillAppearHere(context), // âœ…
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.gray,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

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
              ),
            ),
            TextButton(
              onPressed: _navigateToTransactions,
              style: TextButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppStrings.viewAll(context), // âœ…
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.arrow_back_ios_new, size: 14),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ..._recentTransactions.map((transaction) {
          return _buildTransactionCard(transaction);
        }).toList(),
      ],
    );
  }

  Widget _buildTransactionCard(FinancialTransaction transaction) {
    return GestureDetector(
      onTap: () => _navigateToTransactionDetails(transaction.id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: AppColors.lightGray.withValues(alpha: 0.5),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: transaction.statusColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: transaction.statusColor.withValues(alpha: 0.2),
                  width: 1.5,
                ),
              ),
              child: Icon(
                transaction.isIncome
                    ? Icons.arrow_downward
                    : Icons.arrow_upward,
                color: transaction.statusColor,
                size: 22,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.description,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined,
                          size: 14, color: AppColors.gray),
                      const SizedBox(width: 4),
                      Text(
                        transaction.formattedDate,
                        style: const TextStyle(
                          fontSize: 13,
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
                  transaction.formattedAmount,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: transaction.isIncome
                        ? AppColors.success
                        : AppColors.error,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: transaction.statusColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: transaction.statusColor.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Text(
                    transaction.arabicStatus,
                    style: TextStyle(
                      fontSize: 11,
                      color: transaction.statusColor,
                      fontWeight: FontWeight.w600,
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
}
