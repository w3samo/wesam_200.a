import 'package:flutter/material.dart';
import 'package:tenders_platform/core/utils/open_url.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/strings.dart'; // âœ… ط¥ط¶ط§ظپط©
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/utils/storage.dart';
import '../../viewmodels/financial_viewmodel.dart';
import '../../models/financial_model.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:tenders_platform/core/api/api_endpoints.dart';
import 'package:tenders_platform/shared/widgets/layout/dashboard_page_background.dart';

class FinancialTransactionsScreen extends StatefulWidget {
  final String? initialFilter;

  const FinancialTransactionsScreen({
    super.key,
    this.initialFilter,
  });

  @override
  State<FinancialTransactionsScreen> createState() =>
      _FinancialTransactionsScreenState();
}

class _FinancialTransactionsScreenState
    extends State<FinancialTransactionsScreen> {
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
        backgroundColor: Colors.transparent, // âœ… ط¥ط¶ط§ظپط© ظ‡ط°ط§ ط§ظ„ط³ط·ط±
        appBar: AppBar(
          title: Text(AppStrings.manageFinancialTransactions(context)), // âœ…
          actions: [
            IconButton(
              icon: const Icon(Icons.filter_alt),
              onPressed: _showFilterDialog,
              tooltip: AppStrings.filter(context), // âœ…
            ),
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => _viewModel.loadTransactions(
                refresh: true,
                filter: _selectedFilter,
              ),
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
          child: Column(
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

                    if (viewModel.errorMessage != null &&
                        viewModel.transactions.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(viewModel.errorMessage!),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () =>
                                  viewModel.loadTransactions(refresh: true),
                              child: Text(AppStrings.retry(context)), // âœ…
                            ),
                          ],
                        ),
                      );
                    }

                    if (viewModel.transactions.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.money_off,
                                size: 64, color: Colors.grey),
                            const SizedBox(height: 16),
                            Text(
                              AppStrings.noTransactionsCurrently(
                                  context), // âœ…
                              style: const TextStyle(
                                  fontSize: 18, color: Colors.grey),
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
                                child:
                                    Center(child: CircularProgressIndicator()),
                              );
                            }
                            if (!viewModel.hasMore) {
                              return Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Center(
                                  child: Text(
                                    AppStrings.noMoreTransactions(
                                        context), // âœ…
                                    style: const TextStyle(color: Colors.grey),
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
                  title: AppStrings.pending(context), // âœ…
                  value: viewModel.pendingCount.toString(),
                  color: Colors.orange,
                  icon: Icons.pending,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildSummaryCard(
                  title: AppStrings.confirmed(context), // âœ…
                  value: viewModel.confirmedCount.toString(),
                  color: const Color(0xFF0F5392),
                  icon: Icons.verified,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildSummaryCard(
                  title: AppStrings.completed(context), // âœ…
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

  Widget _buildTransactionCard(
      FinancialTransaction transaction, BuildContext context) {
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
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: transaction.statusColor.withValues(alpha: 0.1),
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
                '${AppStrings.tender(context)}: ${transaction.tenderTitle!}', // âœ…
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
        _buildDetailRow(
            AppStrings.sender(context), transaction.fromUserName), // âœ…
        _buildDetailRow(
            AppStrings.recipient(context), transaction.toUserName), // âœ…
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildAmountCard(
                title: AppStrings.amount(context), // âœ…
                amount: transaction.amount,
                color: const Color(0xFF0F5392),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildAmountCard(
                title: AppStrings.platformFee(context), // âœ…
                amount: transaction.platformFee,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildAmountCard(
                title: AppStrings.netAmount(context), // âœ…
                amount: transaction.netAmount,
                color: Colors.green,
              ),
            ),
          ],
        ),
        if (transaction.bankReference != null) ...[
          const SizedBox(height: 8),
          _buildDetailRow(AppStrings.bankReference(context),
              transaction.bankReference!), // âœ…
        ],
        if (transaction.notes != null) ...[
          const SizedBox(height: 8),
          Text(
            '${AppStrings.notes(context)}: ${transaction.notes!}', // âœ…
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
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.2)),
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
            '${amount.toStringAsFixed(2)} شيكل',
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

  Widget _buildPendingActions(
      FinancialTransaction transaction, BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            icon: const Icon(Icons.check_circle, size: 18),
            label: Text(AppStrings.confirm(context)), // âœ…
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
            label: Text(AppStrings.reject(context)), // âœ…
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
              Text(
                AppStrings.filterTransactions(context), // âœ…
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildFilterChip(AppStrings.all(context), null), // âœ…
                  _buildFilterChip(
                      AppStrings.pending(context), 'pending'), // âœ…
                  _buildFilterChip(
                      AppStrings.confirmed(context), 'confirmed'), // âœ…
                  _buildFilterChip(
                      AppStrings.completed(context), 'completed'), // âœ…
                  _buildFilterChip(
                      AppStrings.cancelled(context), 'cancelled'), // âœ…
                  _buildFilterChip(
                      AppStrings.rejected(context), 'rejected'), // âœ…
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
                      child: Text(AppStrings.clearFilter(context)), // âœ…
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(AppStrings.apply(context)), // âœ…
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
      selectedColor: Theme.of(context).primaryColor.withValues(alpha: 0.2),
      checkmarkColor: Theme.of(context).primaryColor,
    );
  }

  Future<void> _confirmTransaction(
      FinancialTransaction transaction, BuildContext context) async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        final TextEditingController notesController = TextEditingController();
        return AlertDialog(
          title: Text(AppStrings.confirmTransaction(context)), // âœ…
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                  '${AppStrings.amount(context)}: ${transaction.amount} شيكل'), // âœ…
              const SizedBox(height: 8),
              Text(AppStrings.confirmTransactionMessage(context)), // âœ…
              const SizedBox(height: 16),
              TextField(
                controller: notesController,
                decoration: InputDecoration(
                  hintText: AppStrings.additionalNotesOptional(context), // âœ…
                  border: const OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppStrings.cancel(context)), // âœ…
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, notesController.text),
              child: Text(AppStrings.confirm(context)), // âœ…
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
          SnackBar(
            content: Text(AppStrings.transactionConfirmed(context)), // âœ…
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  Future<void> _rejectTransaction(
      FinancialTransaction transaction, BuildContext context) async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        final TextEditingController reasonController = TextEditingController();
        return AlertDialog(
          title: Text(AppStrings.rejectTransaction(context)), // âœ…
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                  '${AppStrings.amount(context)}: ${transaction.amount} شيكل'), // âœ…
              const SizedBox(height: 8),
              TextField(
                controller: reasonController,
                decoration: InputDecoration(
                  hintText: AppStrings.rejectionReason(context), // âœ…
                  border: const OutlineInputBorder(),
                  errorText: AppStrings.reasonRequired(context), // âœ…
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppStrings.cancel(context)), // âœ…
            ),
            ElevatedButton(
              onPressed: reasonController.text.isEmpty
                  ? null
                  : () => Navigator.pop(context, reasonController.text),
              child: Text(AppStrings.reject(context)), // âœ…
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
          SnackBar(
            content: Text(AppStrings.transactionRejected(context)), // âœ…
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showMoreActions(
      FinancialTransaction transaction, BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.receipt),
                title: Text(AppStrings.viewReceipt(context)), // âœ…
                onTap: () {
                  Navigator.pop(context);
                  _viewReceipt(transaction);
                },
              ),
              ListTile(
                leading: const Icon(Icons.chat),
                title: Text(AppStrings.sendMessage(context)), // âœ…
                onTap: () {
                  Navigator.pop(context);
                  _sendMessage(transaction);
                },
              ),
              if (transaction.hasInvoice)
                ListTile(
                  leading: const Icon(Icons.description),
                  title: Text(AppStrings.viewInvoice(context)), // âœ…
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

  void _viewReceipt(FinancialTransaction transaction) async {
    try {
// âœ… ط§ط³طھط®ط¯ط§ظ… ط§ظ„ط±ط§ط¨ط· ظ…ظ† ط§ظ„ظ€ transaction ط¥ط°ط§ ظƒط§ظ† ظ…ظˆط¬ظˆط¯ط§ظ‹
      String? receiptUrl = transaction.receiptUrl ?? transaction.bankReceipt;

      if (receiptUrl == null || receiptUrl.isEmpty) {
// ط¥ط°ط§ ظ„ظ… ظٹظƒظ† ظ…ظˆط¬ظˆط¯ط§ظ‹طŒ ط¬ظ„ط¨ ط§ظ„ط±ط§ط¨ط· ظ…ظ† ط§ظ„ط®ط¯ظ…ط©
        final result = await _viewModel.getReceiptUrl(transaction.id);
        if (result.success && result.data != null) {
          receiptUrl = result.data!;
        }
      }

      if (receiptUrl != null && receiptUrl.isNotEmpty) {
// ط§ظ„طھط£ظƒط¯ ظ…ظ† ط£ظ† ط§ظ„ط±ط§ط¨ط· ظƒط§ظ…ظ„
        if (!receiptUrl.startsWith('http')) {
          receiptUrl = '${ApiEndpoints.baseUrl}/storage/$receiptUrl';
        }

        if (kIsWeb) {
// âœ… ظ„ظ„ظˆظٹط¨ - ظپطھط­ ظپظٹ ظ†ط§ظپط°ط© ط¬ط¯ظٹط¯ط©
          await openUrl(receiptUrl);
        } else {
          if (!mounted) return;
// âœ… ظ„ظ„ظ…ظˆط¨ط§ظٹظ„ - ط¹ط±ط¶ ظپظٹ Dialog
          showDialog(
            context: context,
            builder: (context) => Dialog(
              insetPadding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppBar(
                    title: Text(AppStrings.paymentReceipt(context)), // âœ…
                    automaticallyImplyLeading: false,
                    actions: [
                      IconButton(
                        icon: const Icon(Icons.download),
                        onPressed: () => _downloadReceipt(transaction.id),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  Expanded(
                    child: receiptUrl!.toLowerCase().endsWith('.pdf')
                        ? Container(
                            padding: const EdgeInsets.all(16),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.picture_as_pdf,
                                    size: 64,
                                    color: Colors.red,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    AppStrings.pdfFile(context), // âœ…
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(AppStrings.clickDownloadToView(
                                      context)), // âœ…
                                  const SizedBox(height: 16),
                                  ElevatedButton.icon(
                                    icon: const Icon(Icons.download),
                                    label: Text(AppStrings.downloadFile(
                                        context)), // âœ…
                                    onPressed: () =>
                                        _downloadReceipt(transaction.id),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : InteractiveViewer(
                            child: Image.network(
                              receiptUrl,
                              fit: BoxFit.contain,
                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      CircularProgressIndicator(
                                        value: loadingProgress
                                                    .expectedTotalBytes !=
                                                null
                                            ? loadingProgress
                                                    .cumulativeBytesLoaded /
                                                loadingProgress
                                                    .expectedTotalBytes!
                                            : null,
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        AppStrings.loadingImage(context), // âœ…
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                );
                              },
                              errorBuilder: (context, error, stackTrace) {
                                return Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.broken_image,
                                        size: 64,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        AppStrings.imageLoadFailed(
                                            context), // âœ…
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                      const SizedBox(height: 8),
                                      ElevatedButton.icon(
                                        icon: const Icon(Icons.download),
                                        label: Text(AppStrings.downloadFile(
                                            context)), // âœ…
                                        onPressed: () =>
                                            _downloadReceipt(transaction.id),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                  ),
                ],
              ),
            ),
          );
        }
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.noReceiptForTransaction(context)), // âœ…
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppStrings.errorOccurred(context)}: $e'), // âœ…
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  /// طھط­ظ…ظٹظ„ ط§ظ„ط¥ظٹطµط§ظ„
  Future<void> _downloadReceipt(int transactionId) async {
    try {
      final result = await _viewModel.downloadReceipt(transactionId);

      if (result.success && result.data != null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.receiptDownloaded(context)), // âœ…
            backgroundColor: Colors.green,
          ),
        );
      } else {
        throw Exception(result.message);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text('${AppStrings.receiptDownloadFailed(context)}: $e'), // âœ…
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _sendMessage(FinancialTransaction transaction) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('إرسال الرسائل من هنا غير مفعّل بعد')),
    );
  }

  void _viewInvoice(FinancialTransaction transaction) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('عرض الفاتورة غير مفعّل بعد من الخادم')),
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
