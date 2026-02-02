import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/services/financial_service.dart';
import 'package:tenders_platform/shared/models/financial_model.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';

class ProviderFinancialDashboard extends StatefulWidget {
  const ProviderFinancialDashboard({super.key});

  @override
  State<ProviderFinancialDashboard> createState() => _ProviderFinancialDashboardState();
}

class _ProviderFinancialDashboardState extends State<ProviderFinancialDashboard> {
  final FinancialService _financialService = FinancialService();

  FinancialSummary _financialSummary = FinancialSummary(
    totalEarnings: 0,
    totalWithdrawals: 0,
    pendingAmount: 0,
    availableBalance: 0,
    commissionPaid: 0,
    transactionsCount: 0,
    pendingTransactions: 0,
    completedTransactions: 0,
  );

  List<FinancialTransaction> _recentTransactions = [];

  bool _isLoading = true;
  bool _hasError = false;

  // تصفية
  String _selectedFilter = 'all'; // all, pending, completed
  String _selectedType = 'all'; // all, income, withdrawal

  @override
  void initState() {
    super.initState();
    _loadFinancialData();
  }


  Future<void> _loadFinancialData() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      print('🔄 جلب جميع البيانات المالية...');

      // 1. جلب الرصيد مباشرة من API الجديد
      final balanceData = await _financialService.getProviderBalance();

      if (balanceData.isNotEmpty) {
        print('💰 الرصيد المستلم:');
        print('   - available_balance: ${balanceData['available_balance']}');
        print('   - pending_amount: ${balanceData['pending_amount']}');
        print('   - total_earnings: ${balanceData['total_earnings']}');

        // إنشاء FinancialSummary من البيانات
        _financialSummary = FinancialSummary(
          totalEarnings: (balanceData['total_earnings'] ?? 0).toDouble(),
          totalWithdrawals: (balanceData['total_withdrawals'] ?? 0).toDouble(),
          pendingAmount: (balanceData['pending_amount'] ?? 0).toDouble(),
          availableBalance: (balanceData['available_balance'] ?? 0).toDouble(),
          commissionPaid: (balanceData['commission_paid'] ?? 0).toDouble(),
          transactionsCount: (balanceData['transactions_count'] ?? 0).toInt(),
          pendingTransactions: (balanceData['pending_transactions'] ?? 0).toInt(),
          completedTransactions: (balanceData['completed_transactions'] ?? 0).toInt(),
        );
      } else {
        print('⚠️ فشل جلب الرصيد، جرب الطريقة البديلة');
        _financialSummary = await _financialService.getProviderFinancialSummary();
      }

      // 2. جلب المعاملات الأخيرة
      print('🔄 جلب المعاملات الأخيرة...');
      _recentTransactions = await _financialService.getFinancialTransactions(perPage: 5);

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        print('✅ تم تحديث جميع البيانات المالية');
        print('   - الرصيد المتاح: ${_financialSummary.availableBalance} ₪');
        print('   - المكاسب: ${_financialSummary.totalEarnings} ₪');
        print('   - المعلقة: ${_financialSummary.pendingAmount} ₪');
      });
    } catch (e) {
      print('❌ خطأ في تحميل البيانات المالية: $e');

      if (!mounted) return;

      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }
  Future<void> _refreshData() async {
    await _loadFinancialData();
  }

  void _navigateToTransactions() {
    context.push('/provider/financial/transactions');
  }

  void _navigateToWithdrawalRequest() {
    _showWithdrawalDialog();
  }

  void _navigateToTransactionDetails(int transactionId) {
    context.push('/provider/financial/transactions/$transactionId');
  }

  void _showWithdrawalDialog() {
    final TextEditingController amountController = TextEditingController();
    final TextEditingController bankAccountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('🏧 طلب سحب رصيد'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'الرصيد المتاح للسحب: ${_financialSummary.formattedAvailableBalance}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: amountController,
                  decoration: const InputDecoration(
                    labelText: 'المبلغ المطلوب (₪)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.attach_money),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: bankAccountController,
                  decoration: const InputDecoration(
                    labelText: 'رقم الحساب البنكي',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.account_balance),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'سيتم تحويل المبلغ خلال 3-5 أيام عمل',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.gray,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () async {
                final amount = double.tryParse(amountController.text) ?? 0;
                final bankAccount = bankAccountController.text.trim();

                if (amount <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('الرجاء إدخال مبلغ صحيح'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                  return;
                }

                if (bankAccount.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('الرجاء إدخال رقم الحساب البنكي'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                  return;
                }

                if (amount > _financialSummary.availableBalance) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('المبلغ المطلوب أكبر من الرصيد المتاح'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                  return;
                }

                Navigator.pop(context);

                // إرسال طلب السحب
                try {
                  final success = await _financialService.requestWithdrawal(
                    amount,
                    bankAccount,
                  );

                  if (success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تم إرسال طلب السحب بنجاح'),
                        backgroundColor: AppColors.success,
                      ),
                    );
                    await _refreshData();
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('فشل في إرسال طلب السحب: $e'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              },
              child: const Text('تأكيد الطلب'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'المالية',
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: AppColors.black),
            onPressed: _refreshData,
            tooltip: 'تحديث',
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return _buildLoading();
    }

    if (_hasError) {
      return _buildError();
    }

    return RefreshIndicator(
      onRefresh: _refreshData,
      color: AppColors.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // المبلغ المتاح
            _buildAvailableBalanceCard(),
            const SizedBox(height: 20),

            // الإحصائيات السريعة
            _buildQuickStats(),
            const SizedBox(height: 20),

            // الإجراءات السريعة
            _buildQuickActions(),
            const SizedBox(height: 20),

            // المعاملات الأخيرة
            _buildRecentTransactions(),
            const SizedBox(height: 20),
          ],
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
            'جاري تحميل البيانات المالية...',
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
              'تعذر تحميل البيانات المالية',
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

  Widget _buildAvailableBalanceCard() {
    // حساب الرصيد الكلي (المكتمل + المعلق)
    final totalBalance = _financialSummary.availableBalance + _financialSummary.pendingAmount;

    // تحديد نوع المحتوى
    bool hasCompleted = _financialSummary.availableBalance > 0;
    bool hasPending = _financialSummary.pendingAmount > 0;

    // تحديد عنوان البطاقة
    String getCardTitle() {
      if (hasCompleted && hasPending) {
        return 'رصيدك الكلي';
      } else if (hasCompleted) {
        return 'الرصيد المتاح';
      } else if (hasPending) {
        return 'المبالغ المعلقة';
      } else {
        return 'لا توجد معاملات';
      }
    }

    // تحديد الألوان
    Color getCardColor() {
      if (hasCompleted && hasPending) {
        return const Color(0xFF2196F3); // أزرق - مختلط
      } else if (hasCompleted) {
        return const Color(0xFF4CAF50); // أخضر - مكتمل فقط
      } else if (hasPending) {
        return const Color(0xFFFF9800); // برتقالي - معلق فقط
      } else {
        return const Color(0xFF9E9E9E); // رمادي
      }
    }

    // اختيار المبلغ للعرض الرئيسي
    final displayBalance = totalBalance > 0 ? totalBalance : 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            getCardColor(),
            getCardColor().withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: getCardColor().withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            getCardTitle(),
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${displayBalance.toStringAsFixed(0)} ₪',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // المكاسب الإجمالية (كل الدخل)
              _buildBalanceInfo(
                'المكاسب الإجمالية',
                '${_financialSummary.totalEarnings.toStringAsFixed(0)} ₪',
                Icons.attach_money,
              ),

              // عرض حسب الحالة
              if (hasPending)
                _buildBalanceInfo(
                  'في انتظار التأكيد',
                  '${_financialSummary.pendingAmount.toStringAsFixed(0)} ₪',
                  Icons.pending,
                ),

              if (hasCompleted)
                _buildBalanceInfo(
                  'المكاسب المكتملة',
                  '${_financialSummary.availableBalance.toStringAsFixed(0)} ₪',
                  Icons.check_circle,
                ),

              // إذا لا يوجد معلق ولا مكتمل
              if (!hasPending && !hasCompleted)
                _buildBalanceInfo(
                  'عدد المعاملات',
                  '${_financialSummary.transactionsCount}',
                  Icons.list,
                ),
            ],
          ),
        ],
      ),
    );
  }
  Widget _buildBalanceInfo(String title, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 20),
        const SizedBox(height: 5),
        Text(
          title,
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickStats() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'الإحصائيات',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.2,
          children: [
            _buildStatCard(
              title: 'إجمالي المكاسب',
              value: _financialSummary.formattedTotalEarnings,
              icon: Icons.attach_money_outlined,
              color: AppColors.success,
              iconColor: AppColors.success,
            ),
            _buildStatCard(
              title: 'المسحوبات',
              value: '${_financialSummary.totalWithdrawals.toStringAsFixed(0)} ₪',
              icon: Icons.account_balance_wallet_outlined,
              color: AppColors.secondary,
              iconColor: AppColors.secondary,
            ),
            _buildStatCard(
              title: 'العمولة المدفوعة',
              value: '${_financialSummary.commissionPaid.toStringAsFixed(0)} ₪',
              icon: Icons.percent_outlined,
              color: AppColors.warning,
              iconColor: AppColors.warning,
            ),
            _buildStatCard(
              title: 'عدد المعاملات',
              value: _financialSummary.transactionsCount.toString(),
              icon: Icons.receipt_long_outlined,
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
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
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
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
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

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'إجراءات سريعة',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _buildActionButton(
              text: 'طلب سحب رصيد',
              icon: Icons.account_balance_wallet,
              color: AppColors.primary,
              onTap: _navigateToWithdrawalRequest,
            ),
            _buildActionButton(
              text: 'جميع المعاملات',
              icon: Icons.list_alt,
              color: AppColors.secondary,
              onTap: _navigateToTransactions,
            ),
            _buildActionButton(
              text: 'كشف حساب',
              icon: Icons.description,
              color: AppColors.info,
              onTap: () {
                // TODO: تصدير كشف حساب
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('قريباً...'),
                  ),
                );
              },
            ),
            _buildActionButton(
              text: 'الفواتير',
              icon: Icons.receipt,
              color: AppColors.warning,
              onTap: () {
                context.push('/provider/financial/invoices');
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
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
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

  Widget _buildRecentTransactions() {
    if (_recentTransactions.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.lightGray),
        ),
        child: Column(
          children: [
            Icon(
              Icons.account_balance_wallet_outlined,
              size: 60,
              color: AppColors.gray.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            const Text(
              'لا توجد معاملات مالية بعد',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'ستظهر معاملاتك المالية هنا بعد إتمام المناقصات',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.gray,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'آخر المعاملات',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: _navigateToTransactions,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'عرض الكل',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  SizedBox(width: 6),
                  Icon(Icons.arrow_back_ios_new, size: 14),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ..._recentTransactions.map((transaction) {
          return _buildTransactionCard(transaction);
        }).toList(),
      ],
    );
  }

  Widget _buildTransactionCard(FinancialTransaction transaction) {
    return GestureDetector(
      onTap: () => _navigateToTransactionDetails(transaction.id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: AppColors.lightGray.withOpacity(0.5),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: transaction.statusColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: transaction.statusColor.withOpacity(0.2),
                  width: 1.5,
                ),
              ),
              child: Icon(
                transaction.isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                color: transaction.statusColor,
                size: 22,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.description,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.calendar_today_outlined,
                          size: 14, color: AppColors.gray),
                      const SizedBox(width: 4),
                      Text(
                        transaction.formattedDate,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.gray,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  transaction.formattedAmount,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: transaction.isIncome ? AppColors.success : AppColors.error,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: transaction.statusColor.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: transaction.statusColor.withOpacity(0.2),
                    ),
                  ),
                  child: Text(
                    transaction.arabicStatus,
                    style: TextStyle(
                      fontSize: 11,
                      color: transaction.statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}