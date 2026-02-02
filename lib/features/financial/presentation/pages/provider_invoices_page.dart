// provider_invoices_page.dart
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/services.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/services/financial_service.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';
import 'dart:io';

import '../../../../shared/models/InvoiceModel.dart';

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
      print('❌ خطأ في تحميل الفواتير: $e');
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
      print('❌ خطأ في تحميل إحصائيات الفواتير: $e');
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
    if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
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
        builder: (context) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('جاري تحميل الفاتورة...'),
            ],
          ),
        ),
      );

      final Uint8List pdfBytes = await _financialService.downloadInvoice(invoice.id);

      if (!mounted) return;
      Navigator.pop(context);

      // حفظ الملف
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/${invoice.invoiceNumber}.pdf');
      await file.writeAsBytes(pdfBytes);

      // فتح الملف
      await OpenFile.open(file.path);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم تحميل الفاتورة: ${invoice.invoiceNumber}'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('فشل في تحميل الفاتورة: $e'),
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
                  const Text(
                    'تصفية الفواتير',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Status Filter
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'حالة الفاتورة',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        children: [
                          _buildFilterChip(
                            label: 'الكل',
                            selected: _selectedStatus == 'all',
                            onTap: () => setState(() => _selectedStatus = 'all'),
                          ),
                          _buildFilterChip(
                            label: 'معلقة',
                            selected: _selectedStatus == 'pending',
                            onTap: () => setState(() => _selectedStatus = 'pending'),
                          ),
                          _buildFilterChip(
                            label: 'مدفوعة',
                            selected: _selectedStatus == 'paid',
                            onTap: () => setState(() => _selectedStatus = 'paid'),
                          ),
                          _buildFilterChip(
                            label: 'ملغاة',
                            selected: _selectedStatus == 'cancelled',
                            onTap: () => setState(() => _selectedStatus = 'cancelled'),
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
                                  border: Border.all(color: AppColors.lightGray),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.calendar_today, size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                      _fromDate != null
                                          ? DateFormat('yyyy-MM-dd').format(_fromDate!)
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
                                  border: Border.all(color: AppColors.lightGray),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.calendar_today, size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                      _toDate != null
                                          ? DateFormat('yyyy-MM-dd').format(_toDate!)
                                          : 'إلى تاريخ',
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
                          child: const Text('إعادة التعيين'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            _refreshData();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'الفواتير',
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
                hintText: 'ابحث في الفواتير...',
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
            'جاري تحميل الفواتير...',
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
              'تعذر تحميل الفواتير',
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
              Icons.receipt_outlined,
              size: 80,
              color: AppColors.gray.withOpacity(0.5),
            ),
            const SizedBox(height: 20),
            const Text(
              'لا توجد فواتير',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _selectedStatus != 'all' || _searchController.text.isNotEmpty
                  ? 'لم يتم العثور على فواتير تطابق الفلتر المحدد'
                  : 'ستظهر فواتيرك هنا بعد إتمام المناقصات',
              textAlign: TextAlign.center,
              style: TextStyle(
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
                child: const Text('إلغاء الفلاتر'),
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

    return Container(
      padding: const EdgeInsets.all(16),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.8,
        children: [
          _buildStatCard(
            title: 'إجمالي الفواتير',
            value: '${totalAmount.toStringAsFixed(0)} ₪',
            icon: Icons.receipt,
            color: AppColors.primary,
          ),
          _buildStatCard(
            title: 'معلقة',
            value: totalPending.toString(),
            icon: Icons.pending,
            color: AppColors.warning,
          ),
          _buildStatCard(
            title: 'مدفوعة',
            value: totalPaid.toString(),
            icon: Icons.check_circle,
            color: AppColors.success,
          ),
        ],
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
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.gray,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInvoiceCard(Invoice invoice) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _downloadInvoice(invoice),
        child: Padding(
          padding: const EdgeInsets.all(16),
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
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: invoice.statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      invoice.arabicStatus,
                      style: TextStyle(
                        fontSize: 12,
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
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                'الشركة: ${invoice.companyName}',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.gray,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'المبلغ',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.gray,
                          ),
                        ),
                        Text(
                          invoice.formattedAmount,
                          style: const TextStyle(
                            fontSize: 16,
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
                          'العمولة',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.gray,
                          ),
                        ),
                        Text(
                          invoice.formattedCommission,
                          style: const TextStyle(
                            fontSize: 16,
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
                          'الصافي',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.gray,
                          ),
                        ),
                        Text(
                          invoice.formattedNetAmount,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 14, color: AppColors.gray),
                  const SizedBox(width: 4),
                  Text(
                    'تاريخ الإنشاء: ${invoice.formattedCreatedAt}',
                    style: TextStyle(fontSize: 12, color: AppColors.gray),
                  ),
                  if (invoice.dueDate != null) ...[
                    const SizedBox(width: 12),
                    Icon(Icons.event, size: 14, color: AppColors.gray),
                    const SizedBox(width: 4),
                    Text(
                      'تاريخ الاستحقاق: ${invoice.formattedDueDate}',
                      style: TextStyle(fontSize: 12, color: AppColors.gray),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: ElevatedButton.icon(
                  onPressed: () => _downloadInvoice(invoice),
                  icon: const Icon(Icons.download),
                  label: const Text('تحميل الفاتورة'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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