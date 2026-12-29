import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/services.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/constants/strings.dart'; // âœ… ط¥ط¶ط§ظپط©
import 'package:tenders_platform/core/services/financial_service.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';
import 'package:tenders_platform/shared/widgets/layout/dashboard_page_background.dart';
import 'dart:io';

import '../../../../shared/models/invoice_model.dart';

class ProviderInvoicesPage extends StatefulWidget {
  const ProviderInvoicesPage({super.key});

  @override
  State<ProviderInvoicesPage> createState() => _ProviderInvoicesPageState();
}

class _ProviderInvoicesPageState extends State<ProviderInvoicesPage> {
  final FinancialService _financialService = FinancialService();

  List<Invoice> _invoices = [];
  List<Invoice> _filteredInvoices = [];

  bool _isLoading = true;
  bool _hasError = false;
  bool _hasMore = true;
  int _currentPage = 1;
  final int _perPage = 20;

  // Filters
  String _selectedStatus = 'all'; // all, pending, paid, cancelled
  DateTime? _fromDate;
  DateTime? _toDate;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  Map<String, dynamic> _stats = {};

  @override
  void initState() {
    super.initState();
    _loadInvoices();
    _loadStats();
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInvoices({bool reset = false}) async {
    if (reset) {
      setState(() {
        _currentPage = 1;
        _hasMore = true;
        _isLoading = true;
      });
    }

    try {
      final invoices = await _financialService.getInvoices(
        page: _currentPage,
        perPage: _perPage,
        status: _selectedStatus != 'all' ? _selectedStatus : null,
        fromDate: _fromDate,
        toDate: _toDate,
      );

      setState(() {
        if (reset || _currentPage == 1) {
          _invoices = invoices;
          _filteredInvoices = _applySearchFilter(invoices);
        } else {
          _invoices.addAll(invoices);
          _filteredInvoices = _applySearchFilter(_invoices);
        }

        _hasMore = invoices.length == _perPage;
        _isLoading = false;
        _hasError = false;
      });
    } catch (e) {
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  Future<void> _loadStats() async {
    try {
      final stats = await _financialService.getInvoiceStats();
      setState(() {
        _stats = stats;
      });
    } catch (e) {
      // Best-effort: failure is intentionally ignored here.
    }
  }

  List<Invoice> _applySearchFilter(List<Invoice> invoices) {
    if (_searchController.text.isEmpty) {
      return invoices;
    }

    final query = _searchController.text.toLowerCase();
    return invoices.where((invoice) {
      return invoice.invoiceNumber.toLowerCase().contains(query) ||
          invoice.tenderTitle.toLowerCase().contains(query) ||
          invoice.companyName.toLowerCase().contains(query);
    }).toList();
  }

  void _scrollListener() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      if (_hasMore && !_isLoading) {
        setState(() {
          _currentPage++;
        });
        _loadInvoices();
      }
    }
  }

  Future<void> _refreshData() async {
    await Future.wait([
      _loadInvoices(reset: true),
      _loadStats(),
    ]);
  }

  Future<void> _downloadInvoice(Invoice invoice) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          content: Row(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(width: 16),
              Text(AppStrings.downloadingInvoice(context)), // âœ…
            ],
          ),
        ),
      );

      final Uint8List pdfBytes =
          await _financialService.downloadInvoice(invoice.id);

      if (!mounted) return;
      Navigator.pop(context);

      // ط­ظپط¸ ط§ظ„ظ…ظ„ظپ
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/${invoice.invoiceNumber}.pdf');
      await file.writeAsBytes(pdfBytes);

      // ظپطھط­ ط§ظ„ظ…ظ„ظپ
      await OpenFilex.open(file.path);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.invoiceDownloaded(
              context, invoice.invoiceNumber)), // âœ…
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text('${AppStrings.invoiceDownloadFailed(context)}: $e'), // âœ…
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppStrings.filterInvoices(context), // âœ…
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Status Filter
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.invoiceStatus(context), // âœ…
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        children: [
                          _buildFilterChip(
                            label: AppStrings.all(context), // âœ…
                            selected: _selectedStatus == 'all',
                            onTap: () =>
                                setState(() => _selectedStatus = 'all'),
                          ),
                          _buildFilterChip(
                            label: AppStrings.pending(context), // âœ…
                            selected: _selectedStatus == 'pending',
                            onTap: () =>
                                setState(() => _selectedStatus = 'pending'),
                          ),
                          _buildFilterChip(
                            label: AppStrings.paid(context), // âœ…
                            selected: _selectedStatus == 'paid',
                            onTap: () =>
                                setState(() => _selectedStatus = 'paid'),
                          ),
                          _buildFilterChip(
                            label: AppStrings.cancelled(context), // âœ…
                            selected: _selectedStatus == 'cancelled',
                            onTap: () =>
                                setState(() => _selectedStatus = 'cancelled'),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Date Range
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.dateRange(context), // âœ…
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: _fromDate ?? DateTime.now(),
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime.now(),
                                );
                                if (date != null) {
                                  setState(() => _fromDate = date);
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  border:
                                      Border.all(color: AppColors.lightGray),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.calendar_today, size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                      _fromDate != null
                                          ? DateFormat('yyyy-MM-dd')
                                              .format(_fromDate!)
                                          : AppStrings.fromDate(context), // âœ…
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: InkWell(
                              onTap: () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: _toDate ?? DateTime.now(),
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime.now(),
                                );
                                if (date != null) {
                                  setState(() => _toDate = date);
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  border:
                                      Border.all(color: AppColors.lightGray),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.calendar_today, size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                      _toDate != null
                                          ? DateFormat('yyyy-MM-dd')
                                              .format(_toDate!)
                                          : AppStrings.toDate(context), // âœ…
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setState(() {
                              _selectedStatus = 'all';
                              _fromDate = null;
                              _toDate = null;
                            });
                          },
                          child: Text(AppStrings.reset(context)), // âœ…
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            _refreshData();
                          },
                          child: Text(AppStrings.applyFilter(context)), // âœ…
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.white,
      checkmarkColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.lightGray,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: AppStrings.invoices(context), // âœ…
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_alt),
            onPressed: _showFilterDialog,
            tooltip: AppStrings.filter(context), // âœ…
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshData,
            tooltip: AppStrings.refresh(context), // âœ…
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
    if (_isLoading && _invoices.isEmpty) {
      return _buildLoading();
    }

    if (_hasError && _invoices.isEmpty) {
      return _buildError();
    }

    return RefreshIndicator(
      onRefresh: _refreshData,
      color: AppColors.primary,
      child: Column(
        children: [
          // Stats Cards
          if (_stats.isNotEmpty) _buildStatsCards(),

          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: (_) {
                setState(() {
                  _filteredInvoices = _applySearchFilter(_invoices);
                });
              },
              decoration: InputDecoration(
                hintText: AppStrings.searchInvoices(context), // âœ…
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.lightGray),
                ),
                filled: true,
                fillColor: AppColors.white,
              ),
            ),
          ),

          // Invoices List
          Expanded(
            child: _filteredInvoices.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: _filteredInvoices.length + (_hasMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _filteredInvoices.length) {
                        return _buildLoadingMore();
                      }
                      final invoice = _filteredInvoices[index];
                      return _buildInvoiceCard(invoice);
                    },
                  ),
          ),
        ],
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
            AppStrings.loadingInvoices(context), // âœ…
            style: const TextStyle(
              color: AppColors.gray,
              fontSize: 16,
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

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_outlined,
              size: 80,
              color: AppColors.gray.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 20),
            Text(
              AppStrings.noInvoices(context), // âœ…
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _selectedStatus != 'all' || _searchController.text.isNotEmpty
                  ? AppStrings.noInvoicesMatchFilter(context) // âœ…
                  : AppStrings.invoicesWillAppearHere(context), // âœ…
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.gray,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 20),
            if (_selectedStatus != 'all' || _searchController.text.isNotEmpty)
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _selectedStatus = 'all';
                    _searchController.clear();
                    _fromDate = null;
                    _toDate = null;
                  });
                  _refreshData();
                },
                child: Text(AppStrings.clearFilters(context)), // âœ…
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCards() {
    final totalPending = _stats['total_pending'] ?? 0;
    final totalPaid = _stats['total_paid'] ?? 0;
    final totalAmount = _stats['total_amount'] ?? 0.0;
    final stats = [
      (
        AppStrings.totalInvoices(context),
        '${totalAmount.toStringAsFixed(0)} شيكل',
        Icons.receipt,
        AppColors.primary
      ),
      (
        AppStrings.pending(context),
        totalPending.toString(),
        Icons.pending,
        AppColors.warning
      ),
      (
        AppStrings.paid(context),
        totalPaid.toString(),
        Icons.check_circle,
        AppColors.success
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: DashboardSurfaceCard(
        padding: const EdgeInsets.all(12),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final crossAxisCount = width >= 860 ? 3 : 2;
            final ratio = width >= 860 ? 2.1 : 2.0;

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
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 17),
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
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInvoiceCard(Invoice invoice) {
    return DashboardSurfaceCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: () => _downloadInvoice(invoice),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      invoice.invoiceNumber,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: invoice.statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      invoice.arabicStatus,
                      style: TextStyle(
                        fontSize: 11,
                        color: invoice.statusColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                invoice.tenderTitle,
                style: const TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                '${AppStrings.company(context)}: ${invoice.companyName}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.gray,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.amount(context),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.gray,
                          ),
                        ),
                        Text(
                          invoice.formattedAmount,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.commission(context),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.gray,
                          ),
                        ),
                        Text(
                          invoice.formattedCommission,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.netAmount(context),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.gray,
                          ),
                        ),
                        Text(
                          invoice.formattedNetAmount,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.calendar_today,
                      size: 12, color: AppColors.gray),
                  const SizedBox(width: 4),
                  Text(
                    '${AppStrings.issueDate(context)}: ${invoice.formattedCreatedAt}',
                    style: const TextStyle(fontSize: 11, color: AppColors.gray),
                  ),
                  if (invoice.dueDate != null) ...[
                    const SizedBox(width: 10),
                    const Icon(Icons.event, size: 12, color: AppColors.gray),
                    const SizedBox(width: 4),
                    Text(
                      '${AppStrings.dueDate(context)}: ${invoice.formattedDueDate}',
                      style:
                          const TextStyle(fontSize: 11, color: AppColors.gray),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: ElevatedButton.icon(
                  onPressed: () => _downloadInvoice(invoice),
                  icon: const Icon(Icons.download, size: 16),
                  label: Text(AppStrings.downloadInvoice(context)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    textStyle: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingMore() {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
