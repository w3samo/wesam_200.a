// lib/features/admin/screens/contracts/contracts_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tenders_platform/features/admin/services/admin_service.dart';
import 'package:tenders_platform/shared/widgets/loading_screen.dart';
import 'package:tenders_platform/shared/widgets/empty_state.dart';

class ContractsScreen extends StatefulWidget {
  const ContractsScreen({super.key});

  @override
  State<ContractsScreen> createState() => _ContractsScreenState();
}

class _ContractsScreenState extends State<ContractsScreen> {
  late ContractsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ContractsViewModel();
    _loadContracts();
  }

  Future<void> _loadContracts() async {
    await _viewModel.loadContracts();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('العقود'),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => _loadContracts(),
            ),
          ],
        ),
        body: Consumer<ContractsViewModel>(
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
                      onPressed: () => _loadContracts(),
                      child: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              );
            }

            if (viewModel.contracts.isEmpty) {
              return const EmptyState(
                icon: Icons.description,
                title: 'لا يوجد عقود',
                subtitle: 'لم يتم إضافة أي عقود حتى الآن',
              );
            }

            return RefreshIndicator(
              onRefresh: () async => await _loadContracts(),
              child: ListView.builder(
                itemCount: viewModel.contracts.length,
                itemBuilder: (context, index) {
                  final contract = viewModel.contracts[index];
                  return _buildContractCard(contract);
                },
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildContractCard(Map<String, dynamic> contract) {
    return Card(
      margin: const EdgeInsets.all(8),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'عقد #${contract['contract_number']}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(contract['status']),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _getStatusText(contract['status']),
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildContractInfoRow('المناقصة:', contract['tender_title']),
            _buildContractInfoRow('الشركة:', contract['company']['name']),
            _buildContractInfoRow('المزود:', contract['provider']['name']),
            _buildContractInfoRow('المبلغ:', '${contract['amount']} ₪'),
            _buildContractInfoRow('التاريخ:', contract['awarded_at']),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: const Icon(Icons.visibility, size: 20),
                  onPressed: () => _viewContractDetails(contract),
                  tooltip: 'عرض التفاصيل',
                ),
                IconButton(
                  icon: const Icon(Icons.download, size: 20),
                  onPressed: () => _downloadContract(contract),
                  tooltip: 'تحميل العقد',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContractInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.grey, fontSize: 14),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'in_progress':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'in_progress':
        return 'قيد التنفيذ';
      case 'completed':
        return 'مكتمل';
      case 'pending':
        return 'قيد المراجعة';
      default:
        return status;
    }
  }

  void _viewContractDetails(Map<String, dynamic> contract) {
    // TODO: Navigate to contract details screen
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('تفاصيل العقد #${contract['contract_number']}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('المناقصة:', contract['tender_title']),
              _buildDetailRow('الشركة:', contract['company']['name']),
              _buildDetailRow('المزود:', contract['provider']['name']),
              _buildDetailRow('المبلغ:', '${contract['amount']} ₪'),
              _buildDetailRow('التاريخ:', contract['awarded_at']),
              _buildDetailRow('الحالة:', _getStatusText(contract['status'])),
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
      padding: const EdgeInsets.symmetric(vertical: 8),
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

  void _downloadContract(Map<String, dynamic> contract) {
    // TODO: Implement contract download
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('سيتم تحميل عقد #${contract['contract_number']}'),
      ),
    );
  }
}

// ViewModel for Contracts
class ContractsViewModel extends ChangeNotifier {
  final AdminService _adminService = AdminService();

  List<Map<String, dynamic>> _contracts = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Map<String, dynamic>> get contracts => _contracts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadContracts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _adminService.getContracts();
      if (response.success) {
        _contracts = (response.data ?? []).cast<Map<String, dynamic>>();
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