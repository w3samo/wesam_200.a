// lib/features/admin/screens/financial/financial_transactions_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/financial_viewmodel.dart';
import '../../models/financial_model.dart';

class FinancialTransactionsScreen extends StatefulWidget {
  final String? initialFilter;

  const FinancialTransactionsScreen({
    super.key,
    this.initialFilter,
  });

  @override
  State<FinancialTransactionsScreen> createState() => _FinancialTransactionsScreenState();
}

class _FinancialTransactionsScreenState extends State<FinancialTransactionsScreen> {
  late FinancialViewModel _viewModel;
  final ScrollController _scrollController = ScrollController();
  String? _selectedFilter;

  @override
  void initState() {
    super.initState();
    _viewModel = FinancialViewModel();
    _selectedFilter = widget.initialFilter;
    _viewModel.loadTransactions(filter: _selectedFilter);

    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        _viewModel.loadTransactions(filter: _selectedFilter);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('إدارة المعاملات المالية'),
          actions: [
            IconButton(
              icon: const Icon(Icons.filter_alt),
              onPressed: _showFilterDialog,
            ),
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => _viewModel.loadTransactions(
                refresh: true,
                filter: _selectedFilter,
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            // Summary Cards
            _buildSummaryCards(),

            // Transactions List
            Expanded(
              child: Consumer<FinancialViewModel>(
                builder: (context, viewModel, child) {
                  if (viewModel.isLoading && viewModel.transactions.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (viewModel.errorMessage != null && viewModel.transactions.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(viewModel.errorMessage!),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => viewModel.loadTransactions(refresh: true),
                            child: const Text('إعادة المحاولة'),
                          ),
                        ],
                      ),
                    );
                  }

                  if (viewModel.transactions.isEmpty) {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.money_off, size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            'لا توجد معاملات حالياً',
                            style: TextStyle(fontSize: 18, color: Colors.grey),
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      await viewModel.loadTransactions(
                        refresh: true,
                        filter: _selectedFilter,
                      );
                    },
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: viewModel.transactions.length + 1,
                      itemBuilder: (context, index) {
                        if (index == viewModel.transactions.length) {
                          if (viewModel.isLoading) {
                            return const Padding(
                              padding: EdgeInsets.all(16.0),
                              child: Center(child: CircularProgressIndicator()),
                            );
                          }
                          if (!viewModel.hasMore) {
                            return const Padding(
                              padding: EdgeInsets.all(16.0),
                              child: Center(
                                child: Text(
                                  'لا توجد المزيد من المعاملات',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ),
                            );
                          }
                          return Container();
                        }

                        final transaction = viewModel.transactions[index];
                        return _buildTransactionCard(transaction, context);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCards() {
    return Consumer<FinancialViewModel>(
      builder: (context, viewModel, child) {
        return Container(
          color: Colors.grey[50],
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  title: 'المعلقة',
                  value: viewModel.pendingCount.toString(),
                  color: Colors.orange,
                  icon: Icons.pending,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildSummaryCard(
                  title: 'المؤكدة',
                  value: viewModel.confirmedCount.toString(),
                  color: Colors.blue,
                  icon: Icons.verified,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildSummaryCard(
                  title: 'المكتملة',
                  value: viewModel.completedCount.toString(),
                  color: Colors.green,
                  icon: Icons.check_circle,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionCard(FinancialTransaction transaction, BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '#${transaction.id}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: transaction.statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    transaction.statusText,
                    style: TextStyle(
                      color: transaction.statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              transaction.typeText,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (transaction.tenderTitle != null) ...[
              const SizedBox(height: 4),
              Text(
                'مناقصة: ${transaction.tenderTitle!}',
                style: const TextStyle(color: Colors.grey),
              ),
            ],
            const SizedBox(height: 12),
            _buildTransactionDetails(transaction),
            const SizedBox(height: 12),
            if (transaction.status == TransactionStatus.pending)
              _buildPendingActions(transaction, context),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionDetails(FinancialTransaction transaction) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDetailRow('المرسل:', transaction.fromUserName),
        _buildDetailRow('المستلم:', transaction.toUserName),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildAmountCard(
                title: 'المبلغ',
                amount: transaction.amount,
                color: Colors.blue,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildAmountCard(
                title: 'عمولة المنصة',
                amount: transaction.platformFee,
                color: Colors.purple,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildAmountCard(
                title: 'الصافي',
                amount: transaction.netAmount,
                color: Colors.green,
              ),
            ),
          ],
        ),
        if (transaction.bankReference != null) ...[
          const SizedBox(height: 8),
          _buildDetailRow('الرقم المرجعي:', transaction.bankReference!),
        ],
        if (transaction.notes != null) ...[
          const SizedBox(height: 8),
          Text(
            'ملاحظات: ${transaction.notes!}',
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmountCard({
    required String title,
    required double amount,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 10,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${amount.toStringAsFixed(2)} ₪',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPendingActions(FinancialTransaction transaction, BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            icon: const Icon(Icons.check_circle, size: 18),
            label: const Text('تأكيد'),
            onPressed: () => _confirmTransaction(transaction, context),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.green,
              side: const BorderSide(color: Colors.green),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton.icon(
            icon: const Icon(Icons.cancel, size: 18),
            label: const Text('رفض'),
            onPressed: () => _rejectTransaction(transaction, context),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              side: const BorderSide(color: Colors.red),
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          icon: const Icon(Icons.more_vert),
          onPressed: () => _showMoreActions(transaction, context),
        ),
      ],
    );
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'تصفية المعاملات',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildFilterChip('الكل', null),
                  _buildFilterChip('المعلقة', 'pending'),
                  _buildFilterChip('المؤكدة', 'confirmed'),
                  _buildFilterChip('المكتملة', 'completed'),
                  _buildFilterChip('الملغية', 'cancelled'),
                  _buildFilterChip('المرفوضة', 'rejected'),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        _selectedFilter = null;
                        Navigator.pop(context);
                        _viewModel.loadTransactions(refresh: true);
                      },
                      child: const Text('إلغاء التصفية'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('تطبيق'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterChip(String label, String? value) {
    final isSelected = _selectedFilter == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedFilter = selected ? value : null;
        });
        Navigator.pop(context);
        _viewModel.loadTransactions(refresh: true, filter: _selectedFilter);
      },
      selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
      checkmarkColor: Theme.of(context).primaryColor,
    );
  }

  Future<void> _confirmTransaction(FinancialTransaction transaction, BuildContext context) async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        final TextEditingController notesController = TextEditingController();
        return AlertDialog(
          title: const Text('تأكيد المعاملة'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('المبلغ: ${transaction.amount} ₪'),
              const SizedBox(height: 8),
              const Text('هل أنت متأكد من تأكيد هذه المعاملة؟'),
              const SizedBox(height: 16),
              TextField(
                controller: notesController,
                decoration: const InputDecoration(
                  hintText: 'ملاحظات إضافية (اختياري)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, notesController.text),
              child: const Text('تأكيد'),
            ),
          ],
        );
      },
    );

    if (result != null) {
      final success = await _viewModel.confirmTransaction(
        transaction.id,
        notes: result.isNotEmpty ? result : null,
      );

      if (success && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم تأكيد المعاملة بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  Future<void> _rejectTransaction(FinancialTransaction transaction, BuildContext context) async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        final TextEditingController reasonController = TextEditingController();
        return AlertDialog(
          title: const Text('رفض المعاملة'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('المبلغ: ${transaction.amount} ₪'),
              const SizedBox(height: 8),
              TextField(
                controller: reasonController,
                decoration: const InputDecoration(
                  hintText: 'سبب الرفض...',
                  border: OutlineInputBorder(),
                  errorText: 'هذا الحقل مطلوب',
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: reasonController.text.isEmpty
                  ? null
                  : () => Navigator.pop(context, reasonController.text),
              child: const Text('رفض'),
            ),
          ],
        );
      },
    );

    if (result != null) {
      final success = await _viewModel.rejectTransaction(
        transaction.id,
        result,
      );

      if (success && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم رفض المعاملة'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showMoreActions(FinancialTransaction transaction, BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.receipt),
                title: const Text('عرض الإيصال'),
                onTap: () {
                  Navigator.pop(context);
                  _viewReceipt(transaction);
                },
              ),
              ListTile(
                leading: const Icon(Icons.chat),
                title: const Text('إرسال رسالة'),
                onTap: () {
                  Navigator.pop(context);
                  _sendMessage(transaction);
                },
              ),
              if (transaction.hasInvoice)
                ListTile(
                  leading: const Icon(Icons.description),
                  title: const Text('عرض الفاتورة'),
                  onTap: () {
                    Navigator.pop(context);
                    _viewInvoice(transaction);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  void _viewReceipt(FinancialTransaction transaction) {
    // TODO: Implement view receipt
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('إيصال الدفع'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.receipt_long, size: 64, color: Colors.blue),
              const SizedBox(height: 16),
              Text('المعاملة #${transaction.id}'),
              const SizedBox(height: 8),
              Text('${transaction.amount} ₪'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إغلاق'),
            ),
          ],
        );
      },
    );
  }

  void _sendMessage(FinancialTransaction transaction) {
    // TODO: Implement send message
  }

  void _viewInvoice(FinancialTransaction transaction) {
    // TODO: Implement view invoice
  }
}