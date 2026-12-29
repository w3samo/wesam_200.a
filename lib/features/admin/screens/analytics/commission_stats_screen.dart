import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/strings.dart'; // âœ… ط¥ط¶ط§ظپط©
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/utils/storage.dart';
import 'package:tenders_platform/features/admin/services/admin_service.dart';
import 'package:tenders_platform/shared/widgets/layout/dashboard_page_background.dart';

class CommissionStatsScreen extends StatefulWidget {
  const CommissionStatsScreen({super.key});

  @override
  State<CommissionStatsScreen> createState() => _CommissionStatsScreenState();
}

class _CommissionStatsScreenState extends State<CommissionStatsScreen> {
  late CommissionStatsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = CommissionStatsViewModel();
    _loadCommissionStats(context);
  }

  Future<void> _loadCommissionStats(BuildContext context) async {
    // âœ… ط¥ط¶ط§ظپط© context
    await _viewModel.loadCommissionStats(context); // âœ… طھظ…ط±ظٹط± context
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: Scaffold(
        backgroundColor: Colors.transparent, // âœ… ط¥ط¶ط§ظپط© ظ‡ط°ط§ ط§ظ„ط³ط·ط±
        appBar: AppBar(
          title: Text(AppStrings.commissionStats(context)), // âœ…
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => _loadCommissionStats(context),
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
          child: Consumer<CommissionStatsViewModel>(
            builder: (context, viewModel, child) {
              if (viewModel.isLoading) {
                return const Center(child: CircularProgressIndicator());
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
                        onPressed: () => _loadCommissionStats(context),
                        child: Text(AppStrings.retry(context)), // âœ…
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () async => await _loadCommissionStats(context),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Summary Card
                      _buildSummaryCard(viewModel),

                      const SizedBox(height: 20),

                      // Monthly Chart
                      _buildMonthlyChart(viewModel),

                      const SizedBox(height: 20),

                      // Detailed Stats
                      _buildDetailedStats(viewModel),

                      const SizedBox(height: 20),

                      // Current Month Stats
                      if (viewModel.currentMonth != null &&
                          viewModel.currentMonth!.isNotEmpty)
                        _buildCurrentMonthCard(viewModel),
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

  Widget _buildSummaryCard(CommissionStatsViewModel viewModel) {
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
            colors: [AppColors.primaryDark, AppColors.primary],
          ),
          borderRadius: BorderRadius.circular(15),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              AppStrings.totalPlatformCommission(context), // âœ…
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
                  title: AppStrings.companyCommission(context), // âœ…
                  value:
                      '${viewModel.companyCommission.toStringAsFixed(2)} شيكل',
                  color: Colors.green[300]!,
                ),
                _buildStatItem(
                  title: AppStrings.providerCommission(context), // âœ…
                  value:
                      '${viewModel.providerCommission.toStringAsFixed(2)} شيكل',
                  color: const Color(0xFF0F5392),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem({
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
          child: const Icon(
            Icons.attach_money,
            size: 20,
            color: Colors.white,
          ),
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

  Widget _buildMonthlyChart(CommissionStatsViewModel viewModel) {
    if (viewModel.monthlyStats.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: Text(AppStrings.noDataAvailable(context)), // âœ…
          ),
        ),
      );
    }

    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.monthlyRevenue(context), // âœ…
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: viewModel.monthlyStats.length,
                itemBuilder: (context, index) {
                  final stat = viewModel.monthlyStats[index];
                  return _buildMonthBar(stat, index, viewModel.monthlyStats);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthBar(Map<String, dynamic> stat, int index,
      List<Map<String, dynamic>> allStats) {
    // Find max value for scaling
    final maxCommission = allStats.fold<double>(
      0,
      (max, s) {
        final commission = _parseDouble(s['total_commission']);
        return commission > max ? commission : max;
      },
    );

    final commission = _parseDouble(stat['total_commission']);
    maxCommission > 0 ? (commission / maxCommission) * 150 : 0;

    return Container(
      width: 60,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            '${_getMonthName(stat['month'])}\n${stat['year']}',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 8),
          Container(
            height: 8,
            width: 40,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Center(
              child: RotatedBox(
                quarterTurns: 3,
                child: Text(
                  '${commission.toStringAsFixed(0)} شيكل',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${commission.toStringAsFixed(0)} شيكل',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailedStats(CommissionStatsViewModel viewModel) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.commissionDetails(context), // âœ…
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...viewModel.monthlyStats.map((stat) {
              return _buildMonthStatItem(stat);
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthStatItem(Map<String, dynamic> stat) {
    final commission = _parseDouble(stat['total_commission']);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${_getMonthName(stat['month'])} ${stat['year']}',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Text(
            '${commission.toStringAsFixed(2)} شيكل',
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentMonthCard(CommissionStatsViewModel viewModel) {
    return Card(
      elevation: 3,
      color: Colors.green[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.today, color: Colors.green),
                const SizedBox(width: 8),
                Text(
                  AppStrings.currentMonth(context), // âœ…
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildCurrentMonthDetails(viewModel.currentMonth!),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentMonthDetails(Map<String, dynamic> currentMonth) {
    final commission = _parseDouble(currentMonth['commission']);
    final totalTransactions = currentMonth['total_transactions'] ?? 0;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(AppStrings.revenue(context)), // âœ…
            Text(
              '${commission.toStringAsFixed(2)} شيكل',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(AppStrings.transactionsCount(context)), // âœ…
            Text(
              totalTransactions.toString(),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ],
    );
  }

  // ط¯ط§ظ„ط© ظ…ط³ط§ط¹ط¯ط© ظ„طھط­ظˆظٹظ„ String ط¥ظ„ظ‰ double
  double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value.replaceAll(',', '')) ?? 0.0;
    }
    return 0.0;
  }

  String _getMonthName(dynamic month) {
    final monthNum = int.tryParse(month.toString()) ?? 1;
    final months = [
      AppStrings.january(context),
      AppStrings.february(context),
      AppStrings.march(context),
      AppStrings.april(context),
      AppStrings.may(context),
      AppStrings.june(context),
      AppStrings.july(context),
      AppStrings.august(context),
      AppStrings.september(context),
      AppStrings.october(context),
      AppStrings.november(context),
      AppStrings.december(context)
    ];
    return monthNum >= 1 && monthNum <= 12
        ? months[monthNum - 1]
        : AppStrings.unknown(context);
  }

  void _confirmLogout(BuildContext parentContext) {
    showDialog(
      context: parentContext,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppStrings.confirmLogout(parentContext)),
        content: Text(AppStrings.confirmLogoutMessage(parentContext)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(AppStrings.cancel(parentContext)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await Storage().clearAll();
              if (!parentContext.mounted) return;
              parentContext.go('/login');
            },
            child: Text(
              AppStrings.logout(parentContext),
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================
// ViewModel for Commission Stats
// ==========================
class CommissionStatsViewModel extends ChangeNotifier {
  final AdminService _adminService = AdminService();

  double _totalCommission = 0;
  double _companyCommission = 0;
  double _providerCommission = 0;
  List<Map<String, dynamic>> _monthlyStats = [];
  Map<String, dynamic>? _currentMonth;
  bool _isLoading = false;
  String? _errorMessage;

  double get totalCommission => _totalCommission;
  double get companyCommission => _companyCommission;
  double get providerCommission => _providerCommission;
  List<Map<String, dynamic>> get monthlyStats => _monthlyStats;
  Map<String, dynamic>? get currentMonth => _currentMonth;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadCommissionStats(BuildContext context) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _adminService.getPlatformCommissionStats();
      if (response.success) {
        final data = response.data ?? {};

        // طھط­ظˆظٹظ„ String ط¥ظ„ظ‰ double ط¨ط£ظ…ط§ظ†
        _totalCommission = _parseDouble(data['total_commission']);

        // ظ…ط¹ط§ظ„ط¬ط© monthly_stats
        final rawMonthlyStats = data['monthly_stats'] ?? [];
        _monthlyStats = [];

        for (var stat in rawMonthlyStats) {
          if (stat is Map<String, dynamic>) {
            _monthlyStats.add({
              'total_commission': _parseDouble(stat['total_commission']),
              'company_commission': _parseDouble(stat['company_commission']),
              'provider_commission': _parseDouble(stat['provider_commission']),
              'total_transactions': stat['total_transactions'] ?? 0,
              'month': stat['month'] ?? 1,
              'year': stat['year'] ?? DateTime.now().year,
            });
          }
        }

        // ظ…ط¹ط§ظ„ط¬ط© current_month
        final rawCurrentMonth = data['current_month'];
        if (rawCurrentMonth is Map<String, dynamic>) {
          _currentMonth = {
            'commission': _parseDouble(rawCurrentMonth['commission']),
            'total_transactions': rawCurrentMonth['total_transactions'] ?? 0,
          };
        }

        // Calculate company and provider commissions
        _companyCommission = _monthlyStats.fold(
          0.0,
          (sum, stat) => sum + (stat['company_commission'] as double),
        );

        _providerCommission = _monthlyStats.fold(
          0.0,
          (sum, stat) => sum + (stat['provider_commission'] as double),
        );
      } else {
        _errorMessage = response.message; // âœ…
      }
    } catch (e) {
      if (!context.mounted) return;
      _errorMessage = '${AppStrings.connectionError(context)}: $e'; // âœ…
    }

    _isLoading = false;
    notifyListeners();
  }

  // ط¯ط§ظ„ط© ظ…ط³ط§ط¹ط¯ط© ظ„طھط­ظˆظٹظ„ String ط¥ظ„ظ‰ double
  double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      // ط¥ط²ط§ظ„ط© ط£ظٹ ظپظˆط§طµظ„ ط£ظˆ ط±ظ…ظˆط² ط؛ظٹط± ظ…ط±ط؛ظˆط¨ط©
      final cleanedValue = value
          .toString()
          .replaceAll(',', '')
          .replaceAll('شيكل', '')
          .replaceAll('\$', '')
          .trim();
      return double.tryParse(cleanedValue) ?? 0.0;
    }
    return 0.0;
  }
}
