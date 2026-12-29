import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/strings.dart'; // âœ… ط¥ط¶ط§ظپط©
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/utils/storage.dart';
import 'package:tenders_platform/features/admin/services/admin_service.dart';
import 'package:tenders_platform/shared/widgets/loading_screen.dart';
import 'package:tenders_platform/shared/widgets/layout/dashboard_page_background.dart';

class FinancialOverviewScreen extends StatefulWidget {
  const FinancialOverviewScreen({super.key});

  @override
  State<FinancialOverviewScreen> createState() =>
      _FinancialOverviewScreenState();
}

class _FinancialOverviewScreenState extends State<FinancialOverviewScreen> {
  late FinancialOverviewViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = FinancialOverviewViewModel();
    _loadFinancialOverview();
  }

  Future<void> _loadFinancialOverview() async {
    await _viewModel.loadFinancialOverview(context);
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: Scaffold(
        backgroundColor: Colors.transparent, // âœ… ط¥ط¶ط§ظپط© ظ‡ط°ط§ ط§ظ„ط³ط·ط±
        appBar: AppBar(
          title: Text(AppStrings.financialOverview(context)), // âœ…
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => _loadFinancialOverview(),
              tooltip: AppStrings.refresh(context), // âœ…
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () => _confirmLogout(context),
              tooltip: AppStrings.logout(context), // âœ…
            ),
          ],
        ),
        body: DashboardPageBackground(
          maxWidth: 1200,
          child: Consumer<FinancialOverviewViewModel>(
            builder: (context, viewModel, child) {
              if (viewModel.isLoading) {
                return const LoadingScreen();
              }

              if (viewModel.errorMessage != null) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(
                        viewModel.errorMessage!,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => _loadFinancialOverview(),
                        child: Text(AppStrings.retry(context)), // âœ…
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () async => await _loadFinancialOverview(),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Summary Card
                      _buildSummaryCard(viewModel),

                      const SizedBox(height: 20),

                      // Statistics Cards
                      _buildStatisticsCards(viewModel),

                      const SizedBox(height: 20),

                      // Recent Payments
                      _buildRecentPayments(viewModel),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(FinancialOverviewViewModel viewModel) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F5392), Color(0xFF0F5392)],
          ),
          borderRadius: BorderRadius.circular(15),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              AppStrings.financialTotals(context), // âœ…
              style: const TextStyle(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${viewModel.totalCommission.toStringAsFixed(2)} شيكل',
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  icon: Icons.pending_actions,
                  title: AppStrings.pending(context), // âœ…
                  value: '${viewModel.pendingPayments} شيكل',
                  color: Colors.orange[300]!,
                ),
                _buildStatItem(
                  icon: Icons.check_circle,
                  title: AppStrings.completed(context), // âœ…
                  value: '${viewModel.completedPayments} شيكل',
                  color: Colors.green[300]!,
                ),
                _buildStatItem(
                  icon: Icons.list,
                  title: AppStrings.count(context), // âœ…
                  value: '${viewModel.totalTransactions}',
                  color: AppColors.primary.withValues(alpha: 0.6),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 20, color: Colors.white),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildStatisticsCards(FinancialOverviewViewModel viewModel) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _buildStatCard(
          title: AppStrings.totalTransactions(context), // âœ…
          value: '${viewModel.totalTransactions}',
          icon: Icons.swap_horiz,
          color: const Color(0xFF0F5392),
        ),
        _buildStatCard(
          title: AppStrings.totalCommission(context), // âœ…
          value: '${viewModel.totalCommission.toStringAsFixed(2)} شيكل',
          icon: Icons.bar_chart,
          color: AppColors.primary,
        ),
        _buildStatCard(
          title: AppStrings.pendingPayments(context), // âœ…
          value: '${viewModel.pendingPayments} شيكل',
          icon: Icons.pending,
          color: Colors.orange,
        ),
        _buildStatCard(
          title: AppStrings.completedPayments(context), // âœ…
          value: '${viewModel.completedPayments} شيكل',
          icon: Icons.check_circle,
          color: Colors.green,
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentPayments(FinancialOverviewViewModel viewModel) {
    if (viewModel.recentPayments.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: Text(
              AppStrings.noRecentPayments(context), // âœ…
              style: const TextStyle(color: Colors.grey),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.recentPayments(context), // âœ…
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 3,
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: viewModel.recentPayments.length,
            separatorBuilder: (context, index) =>
                Divider(height: 1, color: Colors.grey[200]),
            itemBuilder: (context, index) {
              final payment = viewModel.recentPayments[index];
              return _buildPaymentItem(payment);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentItem(Map<String, dynamic> payment) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: CircleAvatar(
        backgroundColor: Colors.green[50],
        child: const Icon(Icons.payment, color: Colors.green),
      ),
      title: Text(
        '${AppStrings.transaction(context)} #${payment['id']}', // âœ…
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${AppStrings.from(context)}: ${payment['from_user']['name']}', // âœ…
            style: const TextStyle(fontSize: 12),
          ),
          Text(
            '${AppStrings.to(context)}: ${payment['to_user']['name']}', // âœ…
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '${payment['amount']} شيكل',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            payment['created_at'].toString().substring(0, 10),
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
      onTap: () => _showPaymentDetails(payment),
    );
  }

  void _showPaymentDetails(Map<String, dynamic> payment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.transactionDetails(context)), // âœ…
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow(AppStrings.transactionNumber(context),
                  '#${payment['id']}'), // âœ…
              _buildDetailRow(AppStrings.amount(context),
                  '${payment['amount']} شيكل'), // âœ…
              _buildDetailRow(AppStrings.commission(context),
                  '${(double.parse(payment['platform_fee_company'] ?? '0') + double.parse(payment['platform_fee_provider'] ?? '0')).toStringAsFixed(2)} شيكل'), // âœ…
              _buildDetailRow(AppStrings.netAmount(context),
                  '${payment['net_amount']} شيكل'), // âœ…
              _buildDetailRow(AppStrings.sender(context),
                  payment['from_user']['name']), // âœ…
              _buildDetailRow(AppStrings.recipient(context),
                  payment['to_user']['name']), // âœ…
              _buildDetailRow(AppStrings.date(context),
                  payment['created_at'].toString().substring(0, 16)), // âœ…
              _buildDetailRow(
                  AppStrings.status(context), payment['status']), // âœ…
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppStrings.close(context)), // âœ…
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext parentContext) {
    showDialog(
      context: parentContext,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppStrings.confirmLogout(context)), // âœ…
        content: Text(AppStrings.confirmLogoutMessage(context)), // âœ…
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(AppStrings.cancel(context)), // âœ…
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await Storage().clearAll();
              if (!parentContext.mounted) return;
              parentContext.go('/login');
            },
            child: Text(
              AppStrings.logout(context), // âœ…
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

// ViewModel for Financial Overview
class FinancialOverviewViewModel extends ChangeNotifier {
  final AdminService _adminService = AdminService();

  double _totalCommission = 0;
  double _pendingPayments = 0;
  double _completedPayments = 0;
  int _totalTransactions = 0;
  List<Map<String, dynamic>> _recentPayments = [];
  bool _isLoading = false;
  String? _errorMessage;

  double get totalCommission => _totalCommission;
  double get pendingPayments => _pendingPayments;
  double get completedPayments => _completedPayments;
  int get totalTransactions => _totalTransactions;
  List<Map<String, dynamic>> get recentPayments => _recentPayments;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // ظپظٹ ط§ظ„ظ€ ViewModel - طھط¹ط¯ظٹظ„ ط§ظ„ط¯ط§ظ„ط© ظ„ط§ط³طھظ‚ط¨ط§ظ„ context
  Future<void> loadFinancialOverview(BuildContext context) async {
    // âœ… ط¥ط¶ط§ظپط© context
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _adminService.getFinancialOverview();
      if (response.success) {
        final data = response.data ?? {};
        _totalCommission =
            double.tryParse(data['total_commission']?.toString() ?? '0') ?? 0.0;
        _pendingPayments =
            double.tryParse(data['pending_payments']?.toString() ?? '0') ?? 0.0;
        _completedPayments =
            double.tryParse(data['completed_payments']?.toString() ?? '0') ??
                0.0;
        _totalTransactions = data['total_transactions'] ?? 0;
        _recentPayments = (data['recent_payments'] as List? ?? [])
            .cast<Map<String, dynamic>>();
      } else {
        _errorMessage = response.message;
      }
    } catch (e) {
      if (!context.mounted) return;
      _errorMessage =
          '${AppStrings.connectionError(context)}: $e'; // âœ… ط§ظ„ط¢ظ† context ظ…ظˆط¬ظˆط¯
    }

    _isLoading = false;
    notifyListeners();
  }
}
