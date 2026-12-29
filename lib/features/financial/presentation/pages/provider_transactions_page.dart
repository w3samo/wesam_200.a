import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/constants/strings.dart'; // âœ… ط¥ط¶ط§ظپط©
import 'package:tenders_platform/core/services/financial_service.dart';
import 'package:tenders_platform/features/financial/presentation/pages/transaction_details_page.dart';
import 'package:tenders_platform/shared/models/financial_model.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';
import 'package:tenders_platform/shared/widgets/layout/dashboard_page_background.dart';

class ProviderTransactionsPage extends StatefulWidget {
  const ProviderTransactionsPage({super.key});

  @override
  State<ProviderTransactionsPage> createState() =>
      _ProviderTransactionsPageState();
}

class _ProviderTransactionsPageState extends State<ProviderTransactionsPage> {
  final FinancialService _financialService = FinancialService();

  List<FinancialTransaction> _transactions = [];
  List<FinancialTransaction> _filteredTransactions = [];

  bool _isLoading = true;
  bool _hasError = false;
  bool _hasMore = true;
  int _currentPage = 1;
  final int _perPage = 20;

  // Filters - ظ„ظ„ط¹ط±ط¶ ظپظٹ ظˆط§ط¬ظ‡ط© ط§ظ„ظ…ط³طھط®ط¯ظ…
  String _selectedType = 'all';
  String _selectedStatus = 'all';
  DateTime? _fromDate;
  DateTime? _toDate;

  // Active filters - ط§ظ„ظپظ„ط§طھط± ط§ظ„ظ†ط´ط·ط© ط§ظ„ظ…ط·ط¨ظ‚ط©
  String _currentFilterType = 'all';
  String _currentFilterStatus = 'all';
  DateTime? _currentFromDate;
  DateTime? _currentToDate;
  bool _filtersApplied = false;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadTransactions();
    _scrollController.addListener(_scrollListener);
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _convertFiltersForApi() {
    Map<String, dynamic> filters = {};

    // طھط­ظˆظٹظ„ ط§ظ„ظ†ظˆط¹ ظ„ظ„ظ€ API
    if (_currentFilterType != 'all') {
      if (_currentFilterType == 'income') {
        filters['type'] =
            'payment'; // طھط­ظˆظٹظ„ income ط¥ظ„ظ‰ payment ظ„ظ„ظ€ API
      } else if (_currentFilterType == 'withdrawal') {
        filters['type'] = 'withdrawal';
      } else if (_currentFilterType == 'commission') {
        filters['type'] = 'commission';
      }
    }

    // طھط­ظˆظٹظ„ ط§ظ„ط­ط§ظ„ط© ظ„ظ„ظ€ API
    if (_currentFilterStatus != 'all') {
      filters['status'] = _currentFilterStatus;
    }

    // ط§ظ„طھط§ط±ظٹط®
    if (_currentFromDate != null) {
      filters['from_date'] = DateFormat('yyyy-MM-dd').format(_currentFromDate!);
    }

    if (_currentToDate != null) {
      filters['to_date'] = DateFormat('yyyy-MM-dd').format(_currentToDate!);
    }

    return filters;
  }

  Future<void> _loadTransactions(
      {bool reset = false, bool applyFilters = false}) async {
    if (applyFilters) {
      setState(() {
        _currentFilterType = _selectedType;
        _currentFilterStatus = _selectedStatus;
        _currentFromDate = _fromDate;
        _currentToDate = _toDate;
        _filtersApplied = true;
      });
    }

    if (reset) {
      setState(() {
        _currentPage = 1;
        _hasMore = true;
        _isLoading = true;
        _transactions.clear();
        _filteredTransactions.clear();
      });
    }

    try {
      final apiFilters = _convertFiltersForApi();

      final transactions = await _financialService.getTransactionsUniversal(
        page: _currentPage,
        perPage: _perPage,
        type: apiFilters['type'],
        status: apiFilters['status'],
        fromDate: _currentFromDate,
        toDate: _currentToDate,
      );

      if (transactions.isNotEmpty) {
        for (var i = 0;
            i < (transactions.length > 3 ? 3 : transactions.length);
            i++) {}
      }

      setState(() {
        if (reset || _currentPage == 1) {
          _transactions = transactions;
          _filteredTransactions = _applyAllFilters(transactions);
        } else {
          _transactions.addAll(transactions);
          _filteredTransactions = _applyAllFilters(_transactions);
        }

        _hasMore = transactions.length == _perPage;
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

  List<FinancialTransaction> _applyAllFilters(
      List<FinancialTransaction> transactions) {
    List<FinancialTransaction> result = List.from(transactions);

    // طھط·ط¨ظٹظ‚ ظپظ„ط§طھط± ط§ظ„ظ†ظˆط¹ (ط¨ط§ط³طھط®ط¯ط§ظ… ط§ظ„ظ‚ظٹظ…ط© ط§ظ„ظ…ط­ظˆظ„ط© ظپظٹ ط§ظ„ظ…ظˆط¯ظٹظ„)
    if (_currentFilterType != 'all') {
      if (_currentFilterType == 'income') {
        // ط§ظ„ط¨ظٹط§ظ†ط§طھ طھط­طھظˆظٹ ط¹ظ„ظ‰ 'income' ط¨ط¹ط¯ ط§ظ„طھط­ظˆظٹظ„ ظپظٹ ط§ظ„ظ…ظˆط¯ظٹظ„
        result = result.where((t) => t.type == 'income').toList();
      } else {
        result = result.where((t) => t.type == _currentFilterType).toList();
      }
    }

    // طھط·ط¨ظٹظ‚ ظپظ„ط§طھط± ط§ظ„ط­ط§ظ„ط©
    if (_currentFilterStatus != 'all') {
      result = result.where((t) => t.status == _currentFilterStatus).toList();
    }

    // طھط·ط¨ظٹظ‚ ظپظ„ط§طھط± ط§ظ„طھط§ط±ظٹط® - ط§ظ„طھط­ظ‚ظ‚ ظ…ظ† null ط£ظˆظ„ط§ظ‹
    if (_currentFromDate != null) {
      final fromDate = _currentFromDate!; // طھط­ظˆظٹظ„ ظ„ظ€ non-null
      result = result
          .where((t) =>
              t.createdAt.isAfter(fromDate.subtract(const Duration(days: 1))))
          .toList();
    }

    if (_currentToDate != null) {
      final toDate = _currentToDate!; // طھط­ظˆظٹظ„ ظ„ظ€ non-null
      result = result
          .where(
              (t) => t.createdAt.isBefore(toDate.add(const Duration(days: 1))))
          .toList();
    }

    // طھط·ط¨ظٹظ‚ ط§ظ„ط¨ط­ط«
    if (_searchController.text.isNotEmpty) {
      final query = _searchController.text.toLowerCase();
      result = result.where((transaction) {
        return transaction.description.toLowerCase().contains(query) ||
            transaction.id.toString().contains(query) ||
            transaction.formattedAmount.toLowerCase().contains(query) ||
            transaction.tenderTitle?.toLowerCase().contains(query) == true ||
            transaction.transactionNumber?.toLowerCase().contains(query) ==
                true ||
            transaction.recipientName?.toLowerCase().contains(query) == true ||
            transaction.senderName?.toLowerCase().contains(query) == true;
      }).toList();
    }

    return result;
  }

  void _onSearchChanged() {
    if (!_isLoading) {
      setState(() {
        _filteredTransactions = _applyAllFilters(_transactions);
      });
    }
  }

  void _scrollListener() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 120) {
      if (_hasMore && !_isLoading) {
        setState(() {
          _currentPage++;
        });
        _loadTransactions();
      }
    }
  }

  Future<void> _refreshData() async {
    await _loadTransactions(reset: true);
  }

  void _clearAllFilters() {
    setState(() {
      _selectedType = 'all';
      _selectedStatus = 'all';
      _fromDate = null;
      _toDate = null;
      _currentFilterType = 'all';
      _currentFilterStatus = 'all';
      _currentFromDate = null;
      _currentToDate = null;
      _filtersApplied = false;
      _searchController.clear();
    });
    _loadTransactions(reset: true);
  }

  void _showFilterDialog() {
    String tempType = _selectedType;
    String tempStatus = _selectedStatus;
    DateTime? tempFromDate = _fromDate;
    DateTime? tempToDate = _toDate;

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
                    AppStrings.filterTransactions(context), // âœ…
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Type Filter
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.transactionType(context), // âœ…
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        children: [
                          _buildFilterChip(
                            label: AppStrings.all(context), // âœ…
                            selected: tempType == 'all',
                            onTap: () => setState(() => tempType = 'all'),
                          ),
                          _buildFilterChip(
                            label: AppStrings.income(context), // âœ…
                            selected: tempType == 'income',
                            onTap: () => setState(() => tempType = 'income'),
                          ),
                          _buildFilterChip(
                            label: AppStrings.withdrawal(context), // âœ…
                            selected: tempType == 'withdrawal',
                            onTap: () =>
                                setState(() => tempType = 'withdrawal'),
                          ),
                          _buildFilterChip(
                            label: AppStrings.commission(context), // âœ…
                            selected: tempType == 'commission',
                            onTap: () =>
                                setState(() => tempType = 'commission'),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Status Filter
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.status(context), // âœ…
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        children: [
                          _buildFilterChip(
                            label: AppStrings.all(context), // âœ…
                            selected: tempStatus == 'all',
                            onTap: () => setState(() => tempStatus = 'all'),
                          ),
                          _buildFilterChip(
                            label: AppStrings.pending(context), // âœ…
                            selected: tempStatus == 'pending',
                            onTap: () => setState(() => tempStatus = 'pending'),
                          ),
                          _buildFilterChip(
                            label: AppStrings.completed(context), // âœ…
                            selected: tempStatus == 'completed',
                            onTap: () =>
                                setState(() => tempStatus = 'completed'),
                          ),
                          _buildFilterChip(
                            label: AppStrings.failed(context), // âœ…
                            selected: tempStatus == 'failed',
                            onTap: () => setState(() => tempStatus = 'failed'),
                          ),
                          _buildFilterChip(
                            label: AppStrings.cancelled(context), // âœ…
                            selected: tempStatus == 'cancelled',
                            onTap: () =>
                                setState(() => tempStatus = 'cancelled'),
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
                                  initialDate: tempFromDate ?? DateTime.now(),
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime.now(),
                                );
                                if (date != null) {
                                  setState(() => tempFromDate = date);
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
                                      tempFromDate != null
                                          ? DateFormat('yyyy-MM-dd')
                                              .format(tempFromDate!)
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
                                  initialDate: tempToDate ?? DateTime.now(),
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime.now(),
                                );
                                if (date != null) {
                                  setState(() => tempToDate = date);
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
                                      tempToDate != null
                                          ? DateFormat('yyyy-MM-dd')
                                              .format(tempToDate!)
                                          : AppStrings.toDate(context), // âœ…
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (tempFromDate != null &&
                          tempToDate != null &&
                          tempFromDate!.isAfter(tempToDate!))
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            AppStrings.dateRangeError(context), // âœ…
                            style: const TextStyle(
                              color: AppColors.error,
                              fontSize: 12,
                            ),
                          ),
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
                              tempType = 'all';
                              tempStatus = 'all';
                              tempFromDate = null;
                              tempToDate = null;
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
                            setState(() {
                              _selectedType = tempType;
                              _selectedStatus = tempStatus;
                              _fromDate = tempFromDate;
                              _toDate = tempToDate;
                            });
                            _loadTransactions(reset: true, applyFilters: true);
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

  String _getTypeLabel(String type) {
    switch (type) {
      case 'income':
        return AppStrings.income(context);
      case 'withdrawal':
        return AppStrings.withdrawal(context);
      case 'commission':
        return AppStrings.commission(context);
      default:
        return AppStrings.all(context);
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'pending':
        return AppStrings.pending(context);
      case 'completed':
        return AppStrings.completed(context);
      case 'failed':
        return AppStrings.failed(context);
      case 'cancelled':
        return AppStrings.cancelled(context);
      default:
        return AppStrings.all(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: AppStrings.allTransactions(context), // âœ…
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
    if (_isLoading && _transactions.isEmpty) {
      return _buildLoading();
    }

    if (_hasError && _transactions.isEmpty) {
      return _buildError();
    }

    return RefreshIndicator(
      onRefresh: _refreshData,
      color: AppColors.primary,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              children: [
                // Search Bar
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: AppStrings.searchTransactions(context), // âœ…
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                            const BorderSide(color: AppColors.lightGray),
                      ),
                      filled: true,
                      fillColor: AppColors.white,
                    ),
                  ),
                ),

                // Active Filters
                if (_filtersApplied || _searchController.text.isNotEmpty)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.filter_alt,
                                size: 16, color: AppColors.primary),
                            const SizedBox(width: 8),
                            Text(
                              AppStrings.activeFilters(context), // âœ…
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            const Spacer(),
                            InkWell(
                              onTap: _clearAllFilters,
                              child: Row(
                                children: [
                                  const Icon(Icons.clear,
                                      size: 16, color: AppColors.error),
                                  const SizedBox(width: 4),
                                  Text(
                                    AppStrings.clearAll(context), // âœ…
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            if (_currentFilterType != 'all')
                              Chip(
                                label: Text(
                                    '${AppStrings.type(context)}: ${_getTypeLabel(_currentFilterType)}'), // âœ…
                                deleteIcon: const Icon(Icons.close, size: 16),
                                onDeleted: () {
                                  setState(() {
                                    _currentFilterType = 'all';
                                    _selectedType = 'all';
                                  });
                                  _loadTransactions(reset: true);
                                },
                              ),
                            if (_currentFilterStatus != 'all')
                              Chip(
                                label: Text(
                                    '${AppStrings.status(context)}: ${_getStatusLabel(_currentFilterStatus)}'), // âœ…
                                deleteIcon: const Icon(Icons.close, size: 16),
                                onDeleted: () {
                                  setState(() {
                                    _currentFilterStatus = 'all';
                                    _selectedStatus = 'all';
                                  });
                                  _loadTransactions(reset: true);
                                },
                              ),
                            if (_currentFromDate != null)
                              Chip(
                                label: Text(
                                    '${AppStrings.from(context)}: ${DateFormat('yyyy-MM-dd').format(_currentFromDate!)}'), // âœ…
                                deleteIcon: const Icon(Icons.close, size: 16),
                                onDeleted: () {
                                  setState(() {
                                    _currentFromDate = null;
                                    _fromDate = null;
                                  });
                                  _loadTransactions(reset: true);
                                },
                              ),
                            if (_currentToDate != null)
                              Chip(
                                label: Text(
                                    '${AppStrings.to(context)}: ${DateFormat('yyyy-MM-dd').format(_currentToDate!)}'), // âœ…
                                deleteIcon: const Icon(Icons.close, size: 16),
                                onDeleted: () {
                                  setState(() {
                                    _currentToDate = null;
                                    _toDate = null;
                                  });
                                  _loadTransactions(reset: true);
                                },
                              ),
                            if (_searchController.text.isNotEmpty)
                              Chip(
                                label: Text(
                                    '${AppStrings.search(context)}: ${_searchController.text}'), // âœ…
                                deleteIcon: const Icon(Icons.close, size: 16),
                                onDeleted: () {
                                  setState(() {
                                    _searchController.clear();
                                  });
                                },
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),

                // Statistics
                if (_transactions.isNotEmpty) _buildStats(),

                // Transactions List
                _filteredTransactions.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        itemCount: _filteredTransactions.length,
                        itemBuilder: (context, index) {
                          final transaction = _filteredTransactions[index];
                          return _buildTransactionCard(transaction);
                        },
                      ),
                if (_filteredTransactions.isNotEmpty && _hasMore)
                  _buildLoadingMore(),
              ],
            ),
          ),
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
            AppStrings.loadingTransactions(context), // âœ…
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
              Icons.account_balance_wallet_outlined,
              size: 80,
              color: AppColors.gray.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 20),
            Text(
              AppStrings.noTransactions(context), // âœ…
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _currentFilterType != 'all' ||
                      _currentFilterStatus != 'all' ||
                      _currentFromDate != null ||
                      _currentToDate != null ||
                      _searchController.text.isNotEmpty
                  ? AppStrings.noTransactionsMatchFilter(context) // âœ…
                  : AppStrings.transactionsWillAppearHere(context), // âœ…
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.gray,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 20),
            if (_currentFilterType != 'all' ||
                _currentFilterStatus != 'all' ||
                _currentFromDate != null ||
                _currentToDate != null ||
                _searchController.text.isNotEmpty)
              ElevatedButton(
                onPressed: _clearAllFilters,
                child: Text(AppStrings.clearFilters(context)), // âœ…
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStats() {
    final totalIncome = _transactions
        .where((t) => t.isIncome)
        .fold(0.0, (sum, t) => sum + t.amount);

    final totalWithdrawals = _transactions
        .where((t) => t.type == 'withdrawal')
        .fold(0.0, (sum, t) => sum + t.amount);

    final totalCommission = _transactions
        .where((t) => t.type == 'commission' || t.platformFeeProvider != null)
        .fold(0.0, (sum, t) => sum + (t.platformFeeProvider ?? 0));

    final pendingCount =
        _transactions.where((t) => t.status == 'pending').length;

    final stats = [
      (
        AppStrings.totalIncome(context),
        '${totalIncome.toStringAsFixed(0)} شيكل',
        Icons.trending_up,
        AppColors.success
      ),
      (
        AppStrings.totalWithdrawals(context),
        '${totalWithdrawals.toStringAsFixed(0)} شيكل',
        Icons.trending_down,
        AppColors.error
      ),
      (
        AppStrings.totalCommission(context),
        '${totalCommission.toStringAsFixed(0)} شيكل',
        Icons.percent,
        AppColors.warning
      ),
      (
        AppStrings.pendingCount(context),
        pendingCount.toString(),
        Icons.pending,
        const Color(0xFFFFA726)
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DashboardSurfaceCard(
        padding: const EdgeInsets.all(12),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final crossAxisCount = width >= 900 ? 4 : 2;
            final ratio = width >= 900 ? 2.1 : 2.0;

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
                return _buildStatItem(stat.$1, stat.$2, stat.$3, stat.$4);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatItem(
      String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.16)),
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
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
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

  Widget _buildTransactionCard(FinancialTransaction transaction) {
    return DashboardSurfaceCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          try {
            context.push('/provider/financial/transactions/${transaction.id}');
          } catch (e) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => TransactionDetailsPage(
                  transactionId: transaction.id,
                ),
              ),
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(11),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ط§ظ„ط£ظٹظ‚ظˆظ†ط©
              Container(
                width: 36,
                height: 36,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  color: transaction.statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                      color: transaction.statusColor.withValues(alpha: 0.3)),
                ),
                child: Icon(
                  transaction.type == 'withdrawal'
                      ? Icons.arrow_upward
                      : (transaction.type == 'commission'
                          ? Icons.percent
                          : Icons.arrow_downward),
                  color: transaction.statusColor,
                  size: 18,
                ),
              ),

              // ط§ظ„ظ…ط­طھظˆظ‰ ط§ظ„ط±ط¦ظٹط³ظٹ
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ط§ظ„ط³ط·ط± ط§ظ„ط£ظˆظ„: ط§ظ„ظˆطµظپ ظˆط§ظ„ط±ظ‚ظ… ط§ظ„ظ…ط±ط¬ط¹ظٹ
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            transaction.description,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (transaction.transactionNumber != null &&
                            transaction.transactionNumber!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: Text(
                              '#${transaction.transactionNumber!.length > 4 ? transaction.transactionNumber!.substring(transaction.transactionNumber!.length - 4) : transaction.transactionNumber}',
                              style: TextStyle(
                                fontSize: 10,
                                color: AppColors.gray.withValues(alpha: 0.8),
                                fontFamily: 'monospace',
                              ),
                            ),
                          ),
                      ],
                    ),

                    // ط§ظ„ط³ط·ط± ط§ظ„ط«ط§ظ†ظٹ: طھط§ط±ظٹط® ظˆط­ط§ظ„ط©
                    Row(
                      children: [
                        const Icon(Icons.calendar_today,
                            size: 12, color: AppColors.gray),
                        const SizedBox(width: 4),
                        Text(
                          DateFormat('dd/MM').format(
                              transaction.createdAt), // طµظٹط؛ط© ظ…ط®طھطµط±ط©
                          style: const TextStyle(
                              fontSize: 11, color: AppColors.gray),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color:
                                transaction.statusColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: transaction.statusColor
                                  .withValues(alpha: 0.2),
                              width: 0.5,
                            ),
                          ),
                          child: Text(
                            transaction.arabicStatus,
                            style: TextStyle(
                              fontSize: 9,
                              color: transaction.statusColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    // ط§ظ„ط³ط·ط± ط§ظ„ط«ط§ظ„ط«: ط§ظ„ظ…ظ†ط§ظ‚طµط© (ط¥ط°ط§ ظˆط¬ط¯طھ)
                    if (transaction.tenderTitle != null &&
                        transaction.tenderTitle!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          transaction.tenderTitle!,
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.gray,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                    // ط§ظ„ط³ط·ط± ط§ظ„ط±ط§ط¨ط¹: ط§ظ„ط¹ظ…ظˆظ„ط© ظˆط§ظ„ظ…ط±ط¬ط¹ ط§ظ„ط¨ظ†ظƒظٹ
                    Row(
                      children: [
                        if (transaction.platformFeeProvider != null &&
                            transaction.platformFeeProvider! > 0)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.percent,
                                  size: 10, color: AppColors.warning),
                              const SizedBox(width: 2),
                              Text(
                                '${transaction.platformFeeProvider!.toStringAsFixed(0)} شيكل',
                                style: const TextStyle(
                                  fontSize: 9,
                                  color: AppColors.gray,
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                          ),
                        if (transaction.bankReference != null &&
                            transaction.bankReference!.isNotEmpty)
                          Expanded(
                            child: Text(
                              transaction.bankReference!,
                              style: const TextStyle(
                                fontSize: 9,
                                color: AppColors.gray,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              // ط§ظ„ظ…ط¨ظ„ط؛
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      transaction.formattedAmount,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: transaction.isIncome
                            ? AppColors.success
                            : AppColors.error,
                      ),
                    ),
                    if (transaction.netAmount != null &&
                        transaction.netAmount! < transaction.amount)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          '${transaction.netAmount!.toStringAsFixed(0)} شيكل',
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.gray,
                          ),
                        ),
                      ),
                  ],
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
