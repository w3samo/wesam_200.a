// provider_transactions_page.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/services/financial_service.dart';
import 'package:tenders_platform/features/financial/presentation/pages/transaction_details_page.dart';
import 'package:tenders_platform/shared/models/financial_model.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';

class ProviderTransactionsPage extends StatefulWidget {
  const ProviderTransactionsPage({super.key});

  @override
  State<ProviderTransactionsPage> createState() => _ProviderTransactionsPageState();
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

  // Filters - للعرض في واجهة المستخدم
  String _selectedType = 'all';
  String _selectedStatus = 'all';
  DateTime? _fromDate;
  DateTime? _toDate;

  // Active filters - الفلاتر النشطة المطبقة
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

    // تحويل النوع للـ API
    if (_currentFilterType != 'all') {
      if (_currentFilterType == 'income') {
        filters['type'] = 'payment'; // تحويل income إلى payment للـ API
      } else if (_currentFilterType == 'withdrawal') {
        filters['type'] = 'withdrawal';
      } else if (_currentFilterType == 'commission') {
        filters['type'] = 'commission';
      }
    }

    // تحويل الحالة للـ API
    if (_currentFilterStatus != 'all') {
      filters['status'] = _currentFilterStatus;
    }

    // التاريخ
    if (_currentFromDate != null) {
      filters['from_date'] = DateFormat('yyyy-MM-dd').format(_currentFromDate!);
    }

    if (_currentToDate != null) {
      filters['to_date'] = DateFormat('yyyy-MM-dd').format(_currentToDate!);
    }

    return filters;
  }

  Future<void> _loadTransactions({bool reset = false, bool applyFilters = false}) async {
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

      print('🔍 جلب المعاملات مع الفلاتر:');
      print('  - نوع (واجهة): $_currentFilterType');
      print('  - حالة (واجهة): $_currentFilterStatus');
      print('  - نوع (API): ${apiFilters['type']}');
      print('  - حالة (API): ${apiFilters['status']}');
      print('  - من: $_currentFromDate');
      print('  - إلى: $_currentToDate');
      print('  - صفحة: $_currentPage');

      final transactions = await _financialService.getTransactionsUniversal(
        page: _currentPage,
        perPage: _perPage,
        type: apiFilters['type'],
        status: apiFilters['status'],
        fromDate: _currentFromDate,
        toDate: _currentToDate,
      );

      print('✅ تم استلام ${transactions.length} معاملة');
      if (transactions.isNotEmpty) {
        print('📄 عينة من النتائج:');
        for (var i = 0; i < (transactions.length > 3 ? 3 : transactions.length); i++) {
          print('  ${transactions[i].description} - ${transactions[i].type} - ${transactions[i].status}');
        }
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
      print('❌ خطأ في تحميل المعاملات: $e');
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  List<FinancialTransaction> _applyAllFilters(List<FinancialTransaction> transactions) {
    List<FinancialTransaction> result = List.from(transactions);

    // تطبيق فلاتر النوع (باستخدام القيمة المحولة في الموديل)
    if (_currentFilterType != 'all') {
      if (_currentFilterType == 'income') {
        // البيانات تحتوي على 'income' بعد التحويل في الموديل
        result = result.where((t) => t.type == 'income').toList();
      } else {
        result = result.where((t) => t.type == _currentFilterType).toList();
      }
    }

    // تطبيق فلاتر الحالة
    if (_currentFilterStatus != 'all') {
      result = result.where((t) => t.status == _currentFilterStatus).toList();
    }

    // تطبيق فلاتر التاريخ - التحقق من null أولاً
    if (_currentFromDate != null) {
      final fromDate = _currentFromDate!; // تحويل لـ non-null
      result = result.where((t) =>
          t.createdAt.isAfter(fromDate.subtract(const Duration(days: 1)))
      ).toList();
    }

    if (_currentToDate != null) {
      final toDate = _currentToDate!; // تحويل لـ non-null
      result = result.where((t) =>
          t.createdAt.isBefore(toDate.add(const Duration(days: 1)))
      ).toList();
    }

    // تطبيق البحث
    if (_searchController.text.isNotEmpty) {
      final query = _searchController.text.toLowerCase();
      result = result.where((transaction) {
        return transaction.description.toLowerCase().contains(query) ||
            transaction.id.toString().contains(query) ||
            transaction.formattedAmount.toLowerCase().contains(query) ||
            transaction.tenderTitle?.toLowerCase().contains(query) == true ||
            transaction.transactionNumber?.toLowerCase().contains(query) == true ||
            transaction.recipientName?.toLowerCase().contains(query) == true ||
            transaction.senderName?.toLowerCase().contains(query) == true;
      }).toList();
    }

    print('🎯 بعد تطبيق الفلاتر محلياً: ${result.length} من أصل ${transactions.length} معاملة');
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
    if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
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
                  const Text(
                    'تصفية المعاملات',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Type Filter
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'نوع المعاملة',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        children: [
                          _buildFilterChip(
                            label: 'الكل',
                            selected: tempType == 'all',
                            onTap: () => setState(() => tempType = 'all'),
                          ),
                          _buildFilterChip(
                            label: 'دخل',
                            selected: tempType == 'income',
                            onTap: () => setState(() => tempType = 'income'),
                          ),
                          _buildFilterChip(
                            label: 'سحب',
                            selected: tempType == 'withdrawal',
                            onTap: () => setState(() => tempType = 'withdrawal'),
                          ),
                          _buildFilterChip(
                            label: 'عمولة',
                            selected: tempType == 'commission',
                            onTap: () => setState(() => tempType = 'commission'),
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
                      const Text(
                        'الحالة',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        children: [
                          _buildFilterChip(
                            label: 'الكل',
                            selected: tempStatus == 'all',
                            onTap: () => setState(() => tempStatus = 'all'),
                          ),
                          _buildFilterChip(
                            label: 'معلقة',
                            selected: tempStatus == 'pending',
                            onTap: () => setState(() => tempStatus = 'pending'),
                          ),
                          _buildFilterChip(
                            label: 'مكتملة',
                            selected: tempStatus == 'completed',
                            onTap: () => setState(() => tempStatus = 'completed'),
                          ),
                          _buildFilterChip(
                            label: 'فشلت',
                            selected: tempStatus == 'failed',
                            onTap: () => setState(() => tempStatus = 'failed'),
                          ),
                          _buildFilterChip(
                            label: 'ملغاة',
                            selected: tempStatus == 'cancelled',
                            onTap: () => setState(() => tempStatus = 'cancelled'),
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
                      const Text(
                        'نطاق التاريخ',
                        style: TextStyle(fontWeight: FontWeight.w600),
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
                                  border: Border.all(color: AppColors.lightGray),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.calendar_today, size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                      tempFromDate != null
                                          ? DateFormat('yyyy-MM-dd').format(tempFromDate!)
                                          : 'من تاريخ',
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
                                  border: Border.all(color: AppColors.lightGray),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.calendar_today, size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                      tempToDate != null
                                          ? DateFormat('yyyy-MM-dd').format(tempToDate!)
                                          : 'إلى تاريخ',
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (tempFromDate != null && tempToDate != null && tempFromDate!.isAfter(tempToDate!))
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            '⚠️ تاريخ البداية بعد تاريخ النهاية',
                            style: TextStyle(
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
                          child: const Text('إعادة التعيين'),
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
                          child: const Text('تطبيق التصفية'),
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
      case 'income': return 'دخل';
      case 'withdrawal': return 'سحب';
      case 'commission': return 'عمولة';
      default: return 'الكل';
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'pending': return 'معلقة';
      case 'completed': return 'مكتملة';
      case 'failed': return 'فشلت';
      case 'cancelled': return 'ملغاة';
      default: return 'الكل';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'جميع المعاملات',
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_alt),
            onPressed: _showFilterDialog,
            tooltip: 'تصفية',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshData,
            tooltip: 'تحديث',
          ),
        ],
      ),
      body: _buildBody(),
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
      child: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'ابحث في المعاملات...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.lightGray),
                ),
                filled: true,
                fillColor: AppColors.white,
              ),
            ),
          ),

          // Active Filters
          if (_filtersApplied || _searchController.text.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.filter_alt, size: 16, color: AppColors.primary),
                      const SizedBox(width: 8),
                      const Text(
                        'الفلاتر النشطة:',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: _clearAllFilters,
                        child: Row(
                          children: [
                            Icon(Icons.clear, size: 16, color: AppColors.error),
                            const SizedBox(width: 4),
                            const Text(
                              'مسح الكل',
                              style: TextStyle(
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
                          label: Text('نوع: ${_getTypeLabel(_currentFilterType)}'),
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
                          label: Text('حالة: ${_getStatusLabel(_currentFilterStatus)}'),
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
                          label: Text('من: ${DateFormat('yyyy-MM-dd').format(_currentFromDate!)}'),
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
                          label: Text('إلى: ${DateFormat('yyyy-MM-dd').format(_currentToDate!)}'),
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
                          label: Text('بحث: ${_searchController.text}'),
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
          if (_transactions.isNotEmpty)
            _buildStats(),

          // Transactions List
          Expanded(
            child: _filteredTransactions.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _filteredTransactions.length + (_hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _filteredTransactions.length) {
                  return _buildLoadingMore();
                }
                final transaction = _filteredTransactions[index];
                return _buildTransactionCard(transaction);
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
            'جاري تحميل المعاملات...',
            style: TextStyle(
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
            Icon(
              Icons.error_outline,
              size: 80,
              color: AppColors.error,
            ),
            const SizedBox(height: 20),
            const Text(
              'عذراً، حدث خطأ',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'تعذر تحميل المعاملات',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: _refreshData,
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة المحاولة'),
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
              color: AppColors.gray.withOpacity(0.5),
            ),
            const SizedBox(height: 20),
            const Text(
              'لا توجد معاملات',
              style: TextStyle(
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
                  ? 'لم يتم العثور على معاملات تطابق الفلتر المحدد'
                  : 'ستظهر معاملاتك المالية هنا بعد إتمام المناقصات',
              textAlign: TextAlign.center,
              style: TextStyle(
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
                child: const Text('إلغاء الفلاتر'),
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

    final pendingCount = _transactions
        .where((t) => t.status == 'pending')
        .length;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('إجمالي الدخل', '${totalIncome.toStringAsFixed(0)} ₪', Icons.trending_up, AppColors.success),
          _buildStatItem('إجمالي السحوبات', '${totalWithdrawals.toStringAsFixed(0)} ₪', Icons.trending_down, AppColors.error),
          _buildStatItem('العمولة', '${totalCommission.toStringAsFixed(0)} ₪', Icons.percent, AppColors.warning),
          _buildStatItem('معلقة', pendingCount.toString(), Icons.pending, const Color(0xFFFFA726)),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: AppColors.gray,
          ),
        ),
      ],
    );
  }
  Widget _buildTransactionCard(FinancialTransaction transaction) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          print('👉 الضغط على معاملة #${transaction.id}');

          try {
            context.push('/provider/financial/transactions/${transaction.id}');
          } catch (e) {
            print('⚠️ خطأ في GoRouter: $e');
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
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // الأيقونة
              Container(
                width: 40,
                height: 40,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  color: transaction.statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: transaction.statusColor.withOpacity(0.3)),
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

              // المحتوى الرئيسي
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // السطر الأول: الوصف والرقم المرجعي
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            transaction.description,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (transaction.transactionNumber != null && transaction.transactionNumber!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: Text(
                              '#${transaction.transactionNumber!.length > 4
                                  ? transaction.transactionNumber!.substring(transaction.transactionNumber!.length - 4)
                                  : transaction.transactionNumber}',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.gray.withOpacity(0.8),
                                fontFamily: 'monospace',
                              ),
                            ),
                          ),
                      ],
                    ),

                    // السطر الثاني: تاريخ وحالة
                    Row(
                      children: [
                        Icon(Icons.calendar_today, size: 12, color: AppColors.gray),
                        const SizedBox(width: 4),
                        Text(
                          DateFormat('dd/MM').format(transaction.createdAt), // صيغة مختصرة
                          style: TextStyle(fontSize: 11, color: AppColors.gray),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: transaction.statusColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: transaction.statusColor.withOpacity(0.2),
                              width: 0.5,
                            ),
                          ),
                          child: Text(
                            transaction.arabicStatus,
                            style: TextStyle(
                              fontSize: 10,
                              color: transaction.statusColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    // السطر الثالث: المناقصة (إذا وجدت)
                    if (transaction.tenderTitle != null && transaction.tenderTitle!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          transaction.tenderTitle!,
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.gray,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                    // السطر الرابع: العمولة والمرجع البنكي
                    Row(
                      children: [
                        if (transaction.platformFeeProvider != null && transaction.platformFeeProvider! > 0)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.percent, size: 10, color: AppColors.warning),
                              const SizedBox(width: 2),
                              Text(
                                '${transaction.platformFeeProvider!.toStringAsFixed(0)} ₪',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: AppColors.gray,
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                          ),

                        if (transaction.bankReference != null && transaction.bankReference!.isNotEmpty)
                          Expanded(
                            child: Text(
                              transaction.bankReference!,
                              style: TextStyle(
                                fontSize: 10,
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

              // المبلغ
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      transaction.formattedAmount,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: transaction.isIncome ? AppColors.success : AppColors.error,
                      ),
                    ),

                    if (transaction.netAmount != null && transaction.netAmount! < transaction.amount)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          '${transaction.netAmount!.toStringAsFixed(0)} ₪',
                          style: TextStyle(
                            fontSize: 11,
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