// lib/features/admin/screens/financial/financial_overview_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tenders_platform/features/admin/services/admin_service.dart';
import 'package:tenders_platform/shared/widgets/loading_screen.dart';

class FinancialOverviewScreen extends StatefulWidget {
  const FinancialOverviewScreen({super.key});

  @override
  State<FinancialOverviewScreen> createState() => _FinancialOverviewScreenState();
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
    await _viewModel.loadFinancialOverview();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('نظرة مالية شاملة'),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => _loadFinancialOverview(),
            ),
          ],
        ),
        body: Consumer<FinancialOverviewViewModel>(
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
                      child: const Text('إعادة المحاولة'),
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
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.blue[800]!, Colors.blue[600]!],
          ),
          borderRadius: BorderRadius.circular(15),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'الإجماليات المالية',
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
                  icon: Icons.pending_actions,
                  title: 'المعلقة',
                  value: '${viewModel.pendingPayments} ₪',
                  color: Colors.orange[300]!,
                ),
                _buildStatItem(
                  icon: Icons.check_circle,
                  title: 'المكتملة',
                  value: '${viewModel.completedPayments} ₪',
                  color: Colors.green[300]!,
                ),
                _buildStatItem(
                  icon: Icons.list,
                  title: 'العدد',
                  value: '${viewModel.totalTransactions}',
                  color: Colors.purple[300]!,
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
          title: 'إجمالي المعاملات',
          value: '${viewModel.totalTransactions}',
          icon: Icons.swap_horiz,
          color: Colors.blue,
        ),
        _buildStatCard(
          title: 'إجمالي العمولة',
          value: '${viewModel.totalCommission.toStringAsFixed(2)} ₪',
          icon: Icons.bar_chart,
          color: Colors.purple,
        ),
        _buildStatCard(
          title: 'المدفوعات المعلقة',
          value: '${viewModel.pendingPayments} ₪',
          icon: Icons.pending,
          color: Colors.orange,
        ),
        _buildStatCard(
          title: 'المدفوعات المكتملة',
          value: '${viewModel.completedPayments} ₪',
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
        child: const Padding(
          padding: EdgeInsets.all(20),
          child: Center(
            child: Text(
              'لا توجد مدفوعات حديثة',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'المدفوعات الأخيرة',
          style: TextStyle(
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
            separatorBuilder: (context, index) => Divider(height: 1, color: Colors.grey[200]),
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
        'معاملة #${payment['id']}',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'من: ${payment['from_user']['name']}',
            style: const TextStyle(fontSize: 12),
          ),
          Text(
            'إلى: ${payment['to_user']['name']}',
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '${payment['amount']} ₪',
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
        title: const Text('تفاصيل المعاملة'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('رقم المعاملة:', '#${payment['id']}'),
              _buildDetailRow('المبلغ:', '${payment['amount']} ₪'),
              _buildDetailRow('العمولة:', '${(double.parse(payment['platform_fee_company'] ?? '0') + double.parse(payment['platform_fee_provider'] ?? '0')).toStringAsFixed(2)} ₪'),
              _buildDetailRow('الصافي:', '${payment['net_amount']} ₪'),
              _buildDetailRow('المرسل:', payment['from_user']['name']),
              _buildDetailRow('المستلم:', payment['to_user']['name']),
              _buildDetailRow('التاريخ:', payment['created_at'].toString().substring(0, 16)),
              _buildDetailRow('الحالة:', payment['status']),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق'),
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

  Future<void> loadFinancialOverview() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _adminService.getFinancialOverview();
      if (response.success) {
        final data = response.data ?? {};
        _totalCommission = double.tryParse(data['total_commission']?.toString() ?? '0') ?? 0.0;
        _pendingPayments = double.tryParse(data['pending_payments']?.toString() ?? '0') ?? 0.0;
        _completedPayments = double.tryParse(data['completed_payments']?.toString() ?? '0') ?? 0.0;
        _totalTransactions = data['total_transactions'] ?? 0;
        _recentPayments = (data['recent_payments'] as List? ?? []).cast<Map<String, dynamic>>();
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