import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/services/payment_service.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';
import 'package:tenders_platform/shared/widgets/empty_state.dart';
import 'package:tenders_platform/shared/widgets/loading_screen.dart';

class CompanyPaymentsPage extends StatefulWidget {
  const CompanyPaymentsPage({super.key});

  @override
  State<CompanyPaymentsPage> createState() => _CompanyPaymentsPageState();
}

class _CompanyPaymentsPageState extends State<CompanyPaymentsPage> {
  final PaymentService _paymentService = PaymentService();

  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';

  // بيانات الإحصائيات
  double _totalSpent = 0.0;
  double _pendingPayments = 0.0;
  double _completedPayments = 0.0;
  double _upcomingPayments = 0.0;
  int _transactionCount = 0;
  double _averageTransaction = 0.0;

  // البيانات الفعلية من API
  List<dynamic> _transactions = [];
  List<dynamic> _invoices = [];

  // تبويبات الصفحة
  int _selectedTab = 0; // 0: نظرة عامة، 1: المعاملات، 2: الفواتير

  @override
  void initState() {
    super.initState();
    _loadPaymentData();
  }

  Future<void> _loadPaymentData() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      print('📥 بدء تحميل بيانات المدفوعات للشركة...');

      // 1. جلب إحصائيات الشركة
      final statsResponse = await _paymentService.getPaymentStats();

      if (statsResponse['success'] == true && statsResponse['data'] != null) {
        final stats = statsResponse['data'] as Map<String, dynamic>;

        setState(() {
          _totalSpent = (stats['totalSpent'] ?? 0.0).toDouble();
          _pendingPayments = (stats['pendingPayments'] ?? 0.0).toDouble();
          _completedPayments = (stats['completedPayments'] ?? 0.0).toDouble();
          _upcomingPayments = (stats['upcomingPayments'] ?? 0.0).toDouble();
          _transactionCount = stats['transactionCount'] ?? 0;
          _averageTransaction = (stats['averageTransaction'] ?? 0.0).toDouble();
        });
      }

      // 2. جلب معاملات الشركة (التحويلات البنكية)
      final transactionsResponse = await _paymentService.getFinancialTransactions();
      if (transactionsResponse['success'] == true && transactionsResponse['data'] != null) {
        final transactionsData = transactionsResponse['data'] as Map<String, dynamic>;

        // تحقق من بنية الرد
        if (transactionsData['data'] is List) {
          setState(() {
            _transactions = transactionsData['data'] as List<dynamic>;
          });
          print('✅ تم جلب ${_transactions.length} معاملة للشركة');
        } else if (transactionsData is List) {
          setState(() {
            _transactions = transactionsData as List<dynamic>;
          });
          print('✅ تم جلب ${_transactions.length} معاملة مباشرة');
        }
      }

      // 3. الشركة ليس لديها فواتير (الفواتير للموردين)
      // لذلك لن نعرض تبويب الفواتير للشركة

      setState(() {
        _isLoading = false;
      });

      print('🎉 تم تحميل بيانات المدفوعات للشركة بنجاح');

    } catch (e) {
      print('❌ خطأ في تحميل بيانات المدفوعات: $e');

      setState(() {
        _hasError = true;
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }
  Future<void> _refreshData() async {
    await _loadPaymentData();
  }

  Future<void> _testAPI() async {
    await _paymentService.testPaymentEndpoints();
  }

  void _navigateToInvoiceDetails(int invoiceId) {
    context.push('/company/invoices/$invoiceId');
  }

  void _navigateToUploadProof(int? tenderId) {
    if (tenderId != null) {
      context.push('/company/tenders/$tenderId/upload-proof');
    } else {
      // يمكن فتح صفحة رفع عامة
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('رفع إيصال دفع'),
          content: const Text('الرجاء اختيار مناقصة لرفع إيصال الدفع لها.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('حسناً'),
            ),
          ],
        ),
      );
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'paid':
      case 'confirmed':
        return AppColors.success;
      case 'pending':
      case 'processing':
        return AppColors.warning;
      case 'upcoming':
      case 'unpaid':
        return AppColors.info;
      case 'failed':
      case 'rejected':
        return AppColors.error;
      default:
        return AppColors.gray;
    }
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'paid':
        return 'مكتمل';
      case 'pending':
        return 'قيد المعالجة';
      case 'upcoming':
        return 'قادم';
      case 'unpaid':
        return 'غير مدفوع';
      case 'confirmed':
        return 'مؤكد';
      case 'processing':
        return 'قيد التنفيذ';
      case 'failed':
        return 'فشل';
      case 'rejected':
        return 'مرفوض';
      default:
        return status;
    }
  }

  String _getTypeText(String type) {
    switch (type.toLowerCase()) {
      case 'payment':
        return 'دفعة';
      case 'deposit':
        return 'إيداع';
      case 'withdrawal':
        return 'سحب';
      case 'refund':
        return 'استرداد';
      case 'fee':
        return 'رسوم';
      case 'commission':
        return 'عمولة';
      default:
        return type;
    }
  }

  Widget _getTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'payment':
        return const Icon(Icons.payment_outlined);
      case 'deposit':
        return const Icon(Icons.account_balance_wallet_outlined);
      case 'withdrawal':
        return const Icon(Icons.money_off_outlined);
      case 'refund':
        return const Icon(Icons.refresh_outlined);
      case 'fee':
        return const Icon(Icons.receipt_outlined);
      case 'commission':
        return const Icon(Icons.percent_outlined);
      default:
        return const Icon(Icons.attach_money_outlined);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'المدفوعات والإيرادات',
        showBackButton: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.black),
            onPressed: _refreshData,
            tooltip: 'تحديث',
          ),
          IconButton(
            icon: const Icon(Icons.bug_report, color: AppColors.black),
            onPressed: _testAPI,
            tooltip: 'اختبار API',
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingScreen(message: 'جاري تحميل البيانات المالية...');
    }

    if (_hasError) {
      return EmptyState(
        icon: Icons.error_outline,
        title: 'حدث خطأ',
        subtitle: _errorMessage,
        actionText: 'إعادة المحاولة',
        onAction: _refreshData,
      );
    }

    return Column(
      children: [
        // تبويبات التنقل
        _buildTabs(),

        // محتوى التبويب المحدد
        Expanded(
          child: RefreshIndicator(
            onRefresh: _refreshData,
            color: AppColors.primary,
            child: _selectedTab == 0
                ? _buildOverviewTab()
                : _buildTransactionsTab(),
          ),
        ),
      ],
    );
  }

  Widget _buildTabs() {
    // الشركة ليس لديها فواتير، فقط تبويبان
    final tabs = ['نظرة عامة', 'المعاملات'];

    return Container(
      color: AppColors.white,
      child: Row(
        children: tabs.asMap().entries.map((entry) {
          final index = entry.key;
          final title = entry.value;
          final isSelected = _selectedTab == index;

          return Expanded(
            child: InkWell(
              onTap: () {
                setState(() {
                  _selectedTab = index;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: isSelected ? AppColors.primary : AppColors.lightGray,
                      width: isSelected ? 3 : 1,
                    ),
                  ),
                ),
                child: Center(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? AppColors.primary : AppColors.gray,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // إحصائيات سريعة
          _buildQuickStats(),
          const SizedBox(height: 24),

          // ملخص المدفوعات
          _buildPaymentSummary(),
          const SizedBox(height: 24),

          // آخر المعاملات (مختصرة)
          _buildRecentTransactionsPreview(),
          const SizedBox(height: 24),

          // إجراءات سريعة
          _buildQuickActions(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildQuickStats() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'الإحصائيات السريعة',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: AppColors.black,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: 1.1,
          children: [
            _buildStatCard(
              title: 'إجمالي المنصرف',
              value: '${_totalSpent.toStringAsFixed(0)} ₪',
              icon: Icons.attach_money_outlined,
              color: AppColors.primary,
              iconColor: AppColors.primary,
            ),
            _buildStatCard(
              title: 'مبالغ محجوزة',
              value: '${_pendingPayments.toStringAsFixed(0)} ₪',
              icon: Icons.pending_actions_outlined,
              color: AppColors.warning,
              iconColor: AppColors.warning,
            ),
            _buildStatCard(
              title: 'مدفوعات مكتملة',
              value: '${_completedPayments.toStringAsFixed(0)} ₪',
              icon: Icons.check_circle_outline,
              color: AppColors.success,
              iconColor: AppColors.success,
            ),
            _buildStatCard(
              title: 'معاملات',
              value: _transactionCount.toString(),
              icon: Icons.list_alt_outlined,
              color: AppColors.info,
              iconColor: AppColors.info,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required Color iconColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: color.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: color.withOpacity(0.08),
                shape: BoxShape.circle,
                border: Border.all(
                  color: color.withOpacity(0.15),
                  width: 1.5,
                ),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(height: 14),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.black,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.gray,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentSummary() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ملخص المدفوعات',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: 16),

          // رسم بياني مبسط
          _buildPaymentChart(),
          const SizedBox(height: 20),

          // تفاصيل النسب
          Column(
            children: [
              _buildPaymentDetail(
                'مكتملة',
                _completedPayments,
                _totalSpent,
                AppColors.success,
              ),
              _buildPaymentDetail(
                'محجوزة',
                _pendingPayments,
                _totalSpent,
                AppColors.warning,
              ),
              _buildPaymentDetail(
                'متوسط المعاملة',
                _averageTransaction,
                _totalSpent,
                AppColors.info,
                showPercent: false,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentChart() {
    final total = _totalSpent;
    final completedPercent = total > 0 ? (_completedPayments / total) : 0;
    final pendingPercent = total > 0 ? (_pendingPayments / total) : 0;

    return Column(
      children: [
        // الرسم البياني
        Container(
          height: 20,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: AppColors.lightGray,
          ),
          child: Row(
            children: [
              if (completedPercent > 0)
                Expanded(
                  flex: (completedPercent * 100).toInt(),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.success,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(10),
                        bottomLeft: Radius.circular(10),
                      ),
                    ),
                  ),
                ),
              if (pendingPercent > 0)
                Expanded(
                  flex: (pendingPercent * 100).toInt(),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.warning,
                      borderRadius: pendingPercent == 1
                          ? BorderRadius.circular(10)
                          : completedPercent == 0
                          ? const BorderRadius.only(
                        topLeft: Radius.circular(10),
                        bottomLeft: Radius.circular(10),
                      )
                          : const BorderRadius.only(
                        topRight: Radius.circular(10),
                        bottomRight: Radius.circular(10),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // المفتاح
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildChartLegend(
              'مكتملة',
              AppColors.success,
              completedPercent.toDouble(),
            ),
            _buildChartLegend(
              'محجوزة',
              AppColors.warning,
              pendingPercent.toDouble(),
            ),
          ],
        ),

      ],
    );
  }

  Widget _buildChartLegend(String label, Color color, double percent) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '$label (${(percent * 100).toStringAsFixed(1)}%)',
          style: TextStyle(
            fontSize: 12,
            color: AppColors.gray,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentDetail(String label, double amount, double total, Color color, {bool showPercent = true}) {
    final percent = total > 0 ? (amount / total * 100) : 0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.black,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${amount.toStringAsFixed(0)} ₪',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.black,
                ),
              ),
              if (showPercent)
                Text(
                  '${percent.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.gray,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecentTransactionsPreview() {
    final recentTransactions = _transactions.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'آخر المعاملات',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.black,
              ),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _selectedTab = 1;
                });
              },
              child: Text(
                'عرض الكل',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        if (recentTransactions.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Text(
                'لا توجد معاملات حديثة',
                style: TextStyle(
                  color: AppColors.gray,
                ),
              ),
            ),
          )
        else
          ...recentTransactions.map((transaction) {
            return _buildTransactionCard(transaction, isPreview: true);
          }).toList(),
      ],
    );
  }

  Widget _buildTransactionsTab() {
    return Column(
      children: [
        // فلترة المعاملات
        _buildTransactionFilters(),

        // قائمة المعاملات
        Expanded(
          child: _transactions.isEmpty
              ? EmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'لا توجد معاملات',
            subtitle: 'لم تقم بأي معاملات مالية بعد',
            actionText: 'تحديث',
            onAction: _refreshData,
          )
              : ListView.builder(
            itemCount: _transactions.length,
            padding: const EdgeInsets.all(16),
            itemBuilder: (context, index) {
              final transaction = _transactions[index];
              return _buildTransactionCard(transaction);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppColors.white,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: 'بحث في المعاملات...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: AppColors.background,
              ),
            ),
          ),
          const SizedBox(width: 12),
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              // تطبيق الفلتر
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'all',
                child: Text('جميع المعاملات'),
              ),
              const PopupMenuItem(
                value: 'completed',
                child: Text('مكتملة فقط'),
              ),
              const PopupMenuItem(
                value: 'pending',
                child: Text('قيد المعالجة'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionCard(dynamic transaction, {bool isPreview = false}) {
    final type = transaction['type']?.toString() ?? 'payment';

    // تحويل المبلغ بشكل آمن إلى double
    double amount = 0.0;
    if (transaction['amount'] != null) {
      if (transaction['amount'] is int) {
        amount = (transaction['amount'] as int).toDouble();
      } else if (transaction['amount'] is double) {
        amount = transaction['amount'] as double;
      } else if (transaction['amount'] is String) {
        amount = double.tryParse(transaction['amount'].toString()) ?? 0.0;
      } else if (transaction['amount'] is num) {
        amount = (transaction['amount'] as num).toDouble();
      }
    }

    final description = transaction['description']?.toString() ?? 'معاملة';
    final date = transaction['created_at']?.toString() ?? 'غير محدد';
    final status = transaction['status']?.toString() ?? 'completed';
    final tenderTitle = transaction['tender_title']?.toString();
    final isPositive = type == 'refund' || type == 'withdrawal';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: _getStatusColor(status).withOpacity(0.1),
              borderRadius: BorderRadius.circular(23),
              border: Border.all(
                color: _getStatusColor(status).withOpacity(0.2),
                width: 1.5,
              ),
            ),
            child: _getTypeIcon(type),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.black,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (tenderTitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    tenderTitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.gray,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 12,
                      color: AppColors.gray,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      date.length > 10 ? date.substring(0, 10) : date,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.gray,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(status).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _getStatusText(status),
                        style: TextStyle(
                          fontSize: 11,
                          color: _getStatusColor(status),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isPositive ? '+' : '-'}${amount.toStringAsFixed(0)} ₪',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isPositive ? AppColors.success : AppColors.error,
                ),
              ),
              Text(
                _getTypeText(type),
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.gray,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  Widget _buildInvoicesTab() {
    return Column(
      children: [
        // فلترة الفواتير
        _buildInvoiceFilters(),

        // قائمة الفواتير
        Expanded(
          child: _invoices.isEmpty
              ? EmptyState(
            icon: Icons.receipt_outlined,
            title: 'لا توجد فواتير',
            subtitle: 'لم يتم إنشاء أي فواتير بعد',
            actionText: 'تحديث',
            onAction: _refreshData,
          )
              : ListView.builder(
            itemCount: _invoices.length,
            padding: const EdgeInsets.all(16),
            itemBuilder: (context, index) {
              final invoice = _invoices[index];
              return _buildInvoiceCard(invoice);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildInvoiceFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppColors.white,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: 'بحث في الفواتير...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: AppColors.background,
              ),
            ),
          ),
          const SizedBox(width: 12),
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              // تطبيق الفلتر
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'all',
                child: Text('جميع الفواتير'),
              ),
              const PopupMenuItem(
                value: 'paid',
                child: Text('مدفوعة فقط'),
              ),
              const PopupMenuItem(
                value: 'unpaid',
                child: Text('غير مدفوعة'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInvoiceCard(dynamic invoice) {
    final invoiceNumber = invoice['invoice_number']?.toString() ?? 'غير معروف';

    // تحويل المبلغ بشكل آمن إلى double
    double amount = 0.0;
    if (invoice['amount'] != null) {
      if (invoice['amount'] is int) {
        amount = (invoice['amount'] as int).toDouble();
      } else if (invoice['amount'] is double) {
        amount = invoice['amount'] as double;
      } else if (invoice['amount'] is String) {
        amount = double.tryParse(invoice['amount'].toString()) ?? 0.0;
      } else if (invoice['amount'] is num) {
        amount = (invoice['amount'] as num).toDouble();
      }
    }

    final description = invoice['description']?.toString() ?? 'فاتورة';
    final date = invoice['created_at']?.toString() ?? 'غير محدد';
    final status = invoice['status']?.toString() ?? 'unpaid';
    final dueDate = invoice['due_date']?.toString();
    final isPaid = status == 'paid' || status == 'completed';

    return InkWell(
      onTap: () {
        final invoiceId = invoice['id'];
        if (invoiceId != null) {
          _navigateToInvoiceDetails(invoiceId);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: _getStatusColor(status).withOpacity(0.1),
                borderRadius: BorderRadius.circular(23),
                border: Border.all(
                  color: _getStatusColor(status).withOpacity(0.2),
                  width: 1.5,
                ),
              ),
              child: Icon(
                isPaid ? Icons.receipt_long_outlined : Icons.receipt_outlined,
                color: _getStatusColor(status),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'فاتورة #$invoiceNumber',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.black,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor(status).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _getStatusText(status),
                          style: TextStyle(
                            fontSize: 11,
                            color: _getStatusColor(status),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.gray,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: 12,
                        color: AppColors.gray,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'تاريخ الإصدار: ${date.length > 10 ? date.substring(0, 10) : date}',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.gray,
                        ),
                      ),
                      if (dueDate != null) ...[
                        const SizedBox(width: 12),
                        Icon(
                          Icons.event_note,
                          size: 12,
                          color: AppColors.gray,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'الاستحقاق: ${dueDate.length > 10 ? dueDate.substring(0, 10) : dueDate}',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.gray,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${amount.toStringAsFixed(0)} ₪',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                  ),
                ),
                Text(
                  isPaid ? 'مدفوعة' : 'غير مدفوعة',
                  style: TextStyle(
                    fontSize: 12,
                    color: isPaid ? AppColors.success : AppColors.error,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'إجراءات سريعة',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.black,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _buildActionButton(
              text: 'رفع إيصال دفع',
              icon: Icons.cloud_upload_outlined,
              color: AppColors.primary,
              onTap: () => _navigateToUploadProof(null),
            ),
            _buildActionButton(
              text: 'تحميل تقرير',
              icon: Icons.download_outlined,
              color: AppColors.secondary,
              onTap: () {
                // تحميل تقرير PDF
              },
            ),
            _buildActionButton(
              text: 'طلب فاتورة',
              icon: Icons.receipt_long_outlined,
              color: AppColors.success,
              onTap: () async {
                final invoices = await _paymentService.getMyInvoices();
                if (invoices['success'] == true) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تم جلب الفواتير بنجاح'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              },
            ),
            _buildActionButton(
              text: 'معاملاتي',
              icon: Icons.list_alt_outlined,
              color: AppColors.info,
              onTap: () {
                setState(() {
                  _selectedTab = 1;
                });
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required String text,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: (MediaQuery.of(context).size.width - 56) / 2,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.white,
          foregroundColor: color,
          elevation: 1,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: color.withOpacity(0.2),
              width: 1.5,
            ),
          ),
          shadowColor: color.withOpacity(0.1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.black,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}