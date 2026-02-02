import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tenders_platform/features/admin/services/admin_service.dart';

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
    _loadCommissionStats();
  }
  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _loadCommissionStats() async {
    await _viewModel.loadCommissionStats();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('إحصائيات العمولة'),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => _loadCommissionStats(),
            ),
          ],
        ),
        body: Consumer<CommissionStatsViewModel>(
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
                      onPressed: () => _loadCommissionStats(),
                      child: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async => await _loadCommissionStats(),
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
                    _buildCurrentMonthCard(viewModel),
                  ],
                ),
              ),
            );
          },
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
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.purple[800]!, Colors.purple[600]!],
          ),
          borderRadius: BorderRadius.circular(15),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'إجمالي عمولة المنصة',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${viewModel.totalCommission.toStringAsFixed(2)} ₪',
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
                  title: 'عمولة الشركات',
                  value: '${viewModel.companyCommission.toStringAsFixed(2)} ₪',
                  color: Colors.green[300]!,
                ),
                _buildStatItem(
                  title: 'عمولة المزودين',
                  value: '${viewModel.providerCommission.toStringAsFixed(2)} ₪',
                  color: Colors.blue[300]!,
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
        child: const Padding(
          padding: EdgeInsets.all(20),
          child: Center(
            child: Text('لا توجد بيانات للعرض'),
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
            const Text(
              'الإيرادات الشهرية',
              style: TextStyle(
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

  Widget _buildMonthBar(Map<String, dynamic> stat, int index, List<Map<String, dynamic>> allStats) {
    // Find max value for scaling
    final maxCommission = allStats.fold<double>(
      0,
          (max, s) => (s['total_commission'] ?? 0) > max ? (s['total_commission'] ?? 0) : max,
    );

    final commission = stat['total_commission'] ?? 0;
    final height = maxCommission > 0 ? (commission / maxCommission) * 150 : 0;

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
            height: height,
            width: 40,
            decoration: BoxDecoration(
              color: Colors.purple,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Center(
              child: RotatedBox(
                quarterTurns: 3,
                child: Text(
                  '${commission.toStringAsFixed(0)} ₪',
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
            '${commission.toStringAsFixed(0)} ₪',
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
            const Text(
              'تفاصيل العمولة',
              style: TextStyle(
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
            '${(stat['total_commission'] ?? 0).toStringAsFixed(2)} ₪',
            style: TextStyle(
              color: Colors.purple,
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
            const Row(
              children: [
                Icon(Icons.today, color: Colors.green),
                SizedBox(width: 8),
                Text(
                  'الشهر الحالي',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (viewModel.currentMonth != null)
              _buildCurrentMonthDetails(viewModel.currentMonth!)
            else
              const Text('لا توجد بيانات لهذا الشهر'),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentMonthDetails(Map<String, dynamic> currentMonth) {
    final commission = currentMonth['commission'] ?? 0;
    final totalTransactions = currentMonth['total_transactions'] ?? 0;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('الإيرادات:'),
            Text(
              '$commission ₪',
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
            const Text('عدد المعاملات:'),
            Text(
              '$totalTransactions',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ],
    );
  }

  String _getMonthName(dynamic month) {
    final monthNum = int.tryParse(month.toString()) ?? 1;
    final months = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
    ];
    return months[monthNum - 1];
  }
}

// ViewModel for Commission Stats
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

  Future<void> loadCommissionStats() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _adminService.getPlatformCommissionStats();
      if (response.success) {
        final data = response.data ?? {};
        _totalCommission = double.tryParse(data['total_commission']?.toString() ?? '0') ?? 0.0;
        _monthlyStats = List<Map<String, dynamic>>.from(
          data['monthly_stats'] ?? [],
        );
        _currentMonth = data['current_month'] as Map<String, dynamic>?;

        // Calculate company and provider commissions
        _companyCommission = _monthlyStats.fold(
          0.0,
              (sum, stat) => sum + (double.tryParse(stat['company_commission']?.toString() ?? '0') ?? 0.0),
        );

        _providerCommission = _monthlyStats.fold(
          0.0,
              (sum, stat) => sum + (double.tryParse(stat['provider_commission']?.toString() ?? '0') ?? 0.0),
        );
      } else {
        _errorMessage = response.message;
      }
    } catch (e) {
      _errorMessage = 'خطأ في الاتصال: $e';
    }

    _isLoading = false;
    notifyListeners();
  }
}