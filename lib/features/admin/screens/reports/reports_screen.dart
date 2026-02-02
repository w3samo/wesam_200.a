// lib/features/admin/screens/reports/reports_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../viewmodels/reports_viewmodel.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  late ReportsViewModel _viewModel;
  final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');
  DateTime? _startDate;
  DateTime? _endDate;
  String _selectedReportType = 'financial';
  dynamic _newProviders = 0; // ← تغيير النوع هنا

  @override
  void initState() {
    super.initState();
    _viewModel = ReportsViewModel();
    _endDate = DateTime.now();
    _startDate = DateTime.now().subtract(const Duration(days: 30));
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('التقارير والإحصائيات'),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date Range Selector
              _buildDateRangeSelector(),

              const SizedBox(height: 24),

              // Report Type Selector
              _buildReportTypeSelector(),

              const SizedBox(height: 24),

              // Generate Report Button
              _buildGenerateButton(),

              const SizedBox(height: 32),

              // Report Results
              Consumer<ReportsViewModel>(
                builder: (context, viewModel, child) {
                  if (viewModel.isLoading) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32.0),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  if (viewModel.errorMessage != null) {
                    return Center(
                      child: Column(
                        children: [
                          const Icon(Icons.error, size: 64, color: Colors.red),
                          const SizedBox(height: 16),
                          Text(viewModel.errorMessage!),
                        ],
                      ),
                    );
                  }

                  if (viewModel.reportData != null) {
                    return _buildReportResults();
                  }

                  return const Center(
                    child: Column(
                      children: [
                        Icon(Icons.assessment, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'اختر النطاق الزمني واضغط على "توليد التقرير"',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
// دالة لعرض تفاصيل المستخدمين إذا كانت متوفرة
  Widget _buildUserDetails(List<dynamic> usersList) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        const Text(
          'تفاصيل المستخدمين',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ...usersList.take(5).map((user) {
          final name = user['name'] ?? 'مستخدم';
          final email = user['email'] ?? 'لا يوجد بريد';
          final type = user['type'] ?? 'عام';
          final date = user['created_at'] ?? '';

          return ListTile(
            leading: CircleAvatar(
              backgroundColor: _getUserColor(type),
              child: Text(
                name[0],
                style: const TextStyle(color: Colors.white),
              ),
            ),
            title: Text(name),
            subtitle: Text(email),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  type,
                  style: TextStyle(
                    fontSize: 12,
                    color: _getUserColor(type),
                  ),
                ),
                Text(
                  date.isNotEmpty ? date.substring(0, 10) : '',
                  style: const TextStyle(fontSize: 10),
                ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }

// ============== هنا ضع الدالة الجديدة ==============
// دالة آمنة لعرض تقرير المستخدمين
// دالة آمنة لعرض تقرير المستخدمين
  Widget _buildUsersReportSafe(Map<String, dynamic> data) {
    try {
      return _buildUsersReport(data);
    } catch (e, stackTrace) {
      print('💥 خطأ في _buildUsersReport: $e');
      print('📄 Stack trace: $stackTrace');

      // عرض رسالة خطأ بدلاً من تحطيم التطبيق
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text(
                'حدث خطأ في عرض تقرير المستخدمين',
                style: TextStyle(fontSize: 16, color: Colors.red),
              ),
              const SizedBox(height: 8),
              Text(
                'الخطأ: ${e.toString()}',
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  // إعادة بناء الواجهة باستخدام setState
                  setState(() {
                    try {
                      // محاولة استخراج البيانات بشكل بسيط
                      final summary = data['summary'] ?? {};
                      // تحديث البيانات ببيانات مبسطة
                      if (_viewModel.reportData != null) {
                        _viewModel.reportData!['summary'] = {
                          'total_users': summary['total_users'] ?? 0,
                          'new_users': summary['new_users'] ?? 0,
                          'active_users': summary['active_users'] ?? 0,
                          'companies': summary['companies'] ?? 0,
                          'providers': summary['providers'] ?? 0,
                          'admins': summary['admins'] ?? 0,
                        };
                      }
                    } catch (e2) {
                      print('❌ فشلت إعادة المحاولة: $e2');
                    }
                  });
                },
                icon: const Icon(Icons.refresh),
                label: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      );
    }
  }// ============== نهاية الدالة الجديدة ==============

  Widget _buildDateRangeSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'النطاق الزمني',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'من تاريخ',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 4),
                      InkWell(
                        onTap: () => _selectStartDate(),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                _startDate != null
                                    ? DateFormat('yyyy/MM/dd').format(_startDate!)
                                    : 'اختر التاريخ',
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'إلى تاريخ',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 4),
                      InkWell(
                        onTap: () => _selectEndDate(),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                _endDate != null
                                    ? DateFormat('yyyy/MM/dd').format(_endDate!)
                                    : 'اختر التاريخ',
                              ),
                            ],
                          ),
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
              children: [
                _buildQuickDateButton('أسبوع', Duration(days: 7)),
                _buildQuickDateButton('شهر', Duration(days: 30)),
                _buildQuickDateButton('3 أشهر', Duration(days: 90)),
                _buildQuickDateButton('سنة', Duration(days: 365)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickDateButton(String label, Duration duration) {
    return ChoiceChip(
      label: Text(label),
      selected: false,
      onSelected: (_) {
        setState(() {
          _endDate = DateTime.now();
          _startDate = _endDate!.subtract(duration);
        });
      },
    );
  }

  Widget _buildReportTypeSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'نوع التقرير',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                _buildReportTypeChip('المالي', 'financial'),
                _buildReportTypeChip('المستخدمين', 'users'),
                _buildReportTypeChip('المناقصات', 'tenders'),
                _buildReportTypeChip('المزودين', 'providers'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportTypeChip(String label, String value) {
    return ChoiceChip(
      label: Text(label),
      selected: _selectedReportType == value,
      onSelected: (_) {
        setState(() {
          _selectedReportType = value;
        });
      },
      selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
      checkmarkColor: Theme.of(context).primaryColor,
    );
  }

  Widget _buildGenerateButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        icon: const Icon(Icons.assessment),
        label: const Text('توليد التقرير'),
        onPressed: _generateReport,
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  Widget _buildReportResults() {
    final data = _viewModel.reportData!;

    // طباعة للتصحيح
    print('🔍 ====== بداية عرض التقرير ======');
    print('📊 نوع التقرير: $_selectedReportType');
    print('🗝️ مفاتيح البيانات الرئيسية: ${data.keys.toList()}');

    // التأكد من وجود summary
    if (data['summary'] != null) {
      final summary = data['summary'] as Map<String, dynamic>;
      print('📈 مفاتيح الـ summary: ${summary.keys.toList()}');

      // طباعة بعض القيم المهمة للتصحيح
      final importantKeys = [
        'total_transactions',
        'total_completed',
        'total_users',
        'total_providers',
        'new_providers',
        'total_tenders',
        'total_budget'
      ];

      for (var key in importantKeys) {
        if (summary.containsKey(key)) {
          print('   $key: ${summary[key]} (نوع: ${summary[key]?.runtimeType})');
        }
      }
    }

    return Consumer<ReportsViewModel>(
      builder: (context, viewModel, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Report Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _getReportTitle(_selectedReportType),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.download),
                  onPressed: () => _downloadReport(),
                  tooltip: 'تحميل التقرير',
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Financial Report
            if (_selectedReportType == 'financial')
              _buildFinancialReport(data),

            // Users Report
            if (_selectedReportType == 'users')
              _buildUsersReport(data),

            // Tenders Report
            if (_selectedReportType == 'tenders')
              _buildTendersReport(data),

            // Providers Report مع معالجة الأخطاء
            if (_selectedReportType == 'providers')
              _buildProvidersReportSafe(data),

            // Summary Statistics
            _buildSummaryStats(viewModel),
          ],
        );
      },
    );
  }

  // دالة آمنة لعرض تقرير المزودين
  Widget _buildProvidersReportSafe(Map<String, dynamic> data) {
    try {
      return _buildProvidersReport(data);
    } catch (e, stackTrace) {
      print('💥 خطأ في _buildProvidersReport: $e');
      print('📄 Stack trace: $stackTrace');

      // عرض رسالة خطأ بدلاً من تحطيم التطبيق
      return Column(
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          const Text(
            'حدث خطأ في عرض تقرير المزودين',
            style: TextStyle(fontSize: 16, color: Colors.red),
          ),
          const SizedBox(height: 8),
          Text(
            'الخطأ: ${e.toString()}',
            style: const TextStyle(color: Colors.grey),
          ),
        ],
      );
    }
  }

  Widget _buildFinancialReport(Map<String, dynamic> data) {
    final summary = data['summary'] ?? {};
    final totalRevenue = summary['total_completed'] ?? summary['total_revenue'] ?? 0;
    final totalTransactions = summary['total_transactions'] ?? 0;
    final avgTransaction = summary['average_transaction'] ?? 0;
    final pendingAmount = summary['total_pending'] ?? 0;
    final completedAmount = summary['total_completed'] ?? 0;
    final dailyStats = data['daily_stats'] ?? [];

    // تحويل القيم إلى أرقام
    final totalRevNum = _parseNumber(totalRevenue);
    final totalTransNum = _parseNumber(totalTransactions);
    final avgTransNum = _parseNumber(avgTransaction);
    final pendingNum = _parseNumber(pendingAmount);
    final completedNum = _parseNumber(completedAmount);

    print('💰 بناء التقرير المالي');
    print('   total_revenue: $totalRevNum');
    print('   total_transactions: $totalTransNum');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ملخص مالي',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.5,
          children: [
            _buildStatItem('إجمالي الإيرادات', '${_formatCurrency(totalRevNum)} ₪', Colors.green, Icons.attach_money),
            _buildStatItem('عدد المعاملات', totalTransNum.toString(), Colors.blue, Icons.swap_horiz),
            _buildStatItem('متوسط المعاملة', '${_formatCurrency(avgTransNum)} ₪', Colors.purple, Icons.trending_up),
            _buildStatItem('المعلقة', '${_formatCurrency(pendingNum)} ₪', Colors.orange, Icons.pending),
            _buildStatItem('المكتملة', '${_formatCurrency(completedNum)} ₪', Colors.teal, Icons.check_circle),
          ],
        ),

        const SizedBox(height: 24),

        if (dailyStats.isNotEmpty && dailyStats is List) ...[
          const Text(
            'الإيرادات اليومية',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: dailyStats.length,
              itemBuilder: (context, index) {
                final day = dailyStats[index];
                final dayAmount = _parseNumber(day['amount'] ?? 0);

                return Container(
                  width: 80,
                  margin: const EdgeInsets.only(right: 8),
                  child: Column(
                    children: [
                      Text(day['date']?.toString() ?? ''),
                      const SizedBox(height: 8),
                      Expanded(
                        child: Container(
                          width: 40,
                          decoration: BoxDecoration(
                            color: Colors.blue,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          alignment: Alignment.bottomCenter,
                          child: FractionallySizedBox(
                            heightFactor: _getHeightFactor(dayAmount, totalRevNum),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.blue[800],
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('${_formatCurrency(dayAmount)} ₪'),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildUsersReport(Map<String, dynamic> data) {
    final summary = data['summary'] ?? {};
    final byType = data['by_type'] ?? {};
    final byStatus = data['by_status'] ?? {};

    // محاولة جلب بيانات المستخدمين من أماكن مختلفة في البيانات
    final totalUsers = byType['total'] ?? summary['total_users'] ?? byStatus['total'] ?? 0;
    final newUsers = byType['new'] ?? summary['new_users'] ?? 0;
    final activeUsers = byStatus['active'] ?? summary['active_users'] ?? 0;
    final companies = byType['company'] ?? summary['companies'] ?? summary['total_companies'] ?? 0;
    final providers = byType['provider'] ?? summary['providers'] ?? summary['total_providers'] ?? 0;
    final admins = byType['admin'] ?? summary['admins'] ?? summary['total_admins'] ?? 0;

    // تحويل القيم بشكل آمن
    final totalUsersNum = _parseSafeInt(totalUsers);
    final newUsersNum = _parseSafeInt(newUsers);
    final activeUsersNum = _parseSafeInt(activeUsers);
    final companiesNum = _parseSafeInt(companies);
    final providersNum = _parseSafeInt(providers);
    final adminsNum = _parseSafeInt(admins);

    print('👥 ==== تقرير المستخدمين ====');
    print('   إجمالي المستخدمين: $totalUsersNum (من byType: ${byType['total']})');
    print('   مستخدمين جدد: $newUsersNum (من byType: ${byType['new']})');
    print('   نشطين: $activeUsersNum (من byStatus: ${byStatus['active']})');
    print('   شركات: $companiesNum (من byType: ${byType['company']})');
    print('   مزودين: $providersNum (من byType: ${byType['provider']})');
    print('   مسؤولين: $adminsNum (من byType: ${byType['admin']})');

    // إذا لم توجد بيانات للمستخدمين على الإطلاق
    if (totalUsersNum == 0 && companiesNum == 0 && providersNum == 0) {
      return _buildNoUsersDataCard();
    }

    // حساب النسب المئوية
    final double activePercentage = totalUsersNum > 0 ?
    (activeUsersNum / totalUsersNum * 100) : 0;
    final double newPercentage = totalUsersNum > 0 ?
    (newUsersNum / totalUsersNum * 100) : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ملخص المستخدمين',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        // بطاقة إحصائية رئيسية
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildUserStatCircle(
                  'إجمالي المستخدمين',
                  totalUsersNum > 0 ? totalUsersNum.toString() : 'N/A',
                  totalUsersNum > 0 ? Colors.blue : Colors.grey,
                  Icons.people,
                ),
                _buildUserStatCircle(
                  'مستخدمين جدد',
                  newUsersNum > 0 ? newUsersNum.toString() : 'N/A',
                  newUsersNum > 0 ? Colors.green : Colors.grey,
                  Icons.person_add,
                ),
                _buildUserStatCircle(
                  'نشطين',
                  activeUsersNum > 0 ? activeUsersNum.toString() : 'N/A',
                  activeUsersNum > 0 ? Colors.teal : Colors.grey,
                  Icons.online_prediction,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // تفاصيل التصنيف - عرض فقط إذا كانت هناك بيانات
        if (companiesNum > 0 || providersNum > 0 || adminsNum > 0) ...[
          const Text(
            'تفاصيل التصنيف',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.8,
            children: [
              if (companiesNum > 0)
                _buildUserTypeCard(
                  'الشركات',
                  companiesNum.toString(),
                  Colors.orange,
                  Icons.business,
                ),
              if (providersNum > 0)
                _buildUserTypeCard(
                  'المزودين',
                  providersNum.toString(),
                  Colors.purple,
                  Icons.handyman,
                ),
              if (adminsNum > 0)
                _buildUserTypeCard(
                  'المسؤولين',
                  adminsNum.toString(),
                  Colors.red,
                  Icons.admin_panel_settings,
                ),
              if (activePercentage > 0)
                _buildPercentageCard(
                  'نسبة النشاط',
                  '${activePercentage.toStringAsFixed(1)}%',
                  Colors.teal,
                  Icons.trending_up,
                ),
              if (totalUsersNum == 0 && companiesNum == 0 && providersNum == 0)
                _buildInfoMessageCard(),
            ],
          ),
        ],

        // إذا لم توجد بيانات كافية
        if (totalUsersNum == 0 && companiesNum == 0 && providersNum == 0)
          _buildNoDataAvailableCard(),
      ],
    );
  }

// دالة لعرض رسالة عدم توفر بيانات
  Widget _buildNoUsersDataCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(Icons.info_outline, size: 64, color: Colors.orange[300]),
            const SizedBox(height: 16),
            const Text(
              'بيانات المستخدمين غير متاحة',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'تقرير المستخدمين يحتاج إلى بيانات خاصة بالمستخدمين',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            const Text(
              'نوع التقرير الحالي يحتوي فقط على:',
              style: TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                Chip(label: Text('المعاملات'), backgroundColor: Colors.green[100]),
                Chip(label: Text('المناقصات'), backgroundColor: Colors.blue[100]),
                Chip(label: Text('العروض'), backgroundColor: Colors.purple[100]),
              ],
            ),
          ],
        ),
      ),
    );
  }

// دالة لعرض رسالة عدم وجود بيانات
  Widget _buildNoDataAvailableCard() {
    return Card(
      color: Colors.grey[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.info, color: Colors.grey[500]),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'لا توجد بيانات تفصيلية للمستخدمين في النطاق الزمني المحدد',
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

// دالة لعرض رسالة معلومات
  Widget _buildInfoMessageCard() {
    return Card(
      color: Colors.blue[50],
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(Icons.info, color: Colors.blue[500], size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'جرب تغيير النطاق الزمني أو اختر تقريرًا مخصصًا للمستخدمين',
                style: TextStyle(color: Colors.blue[700], fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }
// دالة مساعدة لعرض إحصائيات المستخدمين بشكل دائري
  Widget _buildUserStatCircle(String title, String value, Color color, IconData icon) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 12),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

// دالة لعرض نوع المستخدم
  Widget _buildUserTypeCard(String title, String value, Color color, IconData icon) {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

// دالة لعرض النسب المئوية
  Widget _buildPercentageCard(String title, String value, Color color, IconData icon) {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }


// دالة لاختيار لون بناءً على نوع المستخدم
  Color _getUserColor(String type) {
    switch (type.toLowerCase()) {
      case 'شركة':
      case 'company':
        return Colors.orange;
      case 'مزود':
      case 'provider':
        return Colors.purple;
      case 'مسؤول':
      case 'admin':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }

// دالة آمنة للتحويل إلى int
  int _parseSafeInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      // إزالة أي رموز غير رقمية
      final cleaned = value.replaceAll(RegExp(r'[^0-9]'), '');
      return int.tryParse(cleaned) ?? 0;
    }
    return 0;
  }
  Widget _buildTendersReport(Map<String, dynamic> data) {
    final summary = data['summary'] ?? {};
    final totalTenders = summary['total_tenders'] ?? 0;
    final activeTenders = summary['active_tenders'] ?? summary['open_tenders'] ?? 0;
    final completedTenders = summary['completed_tenders'] ?? 0;
    final totalBids = summary['total_bids'] ?? 0;
    final avgBidsPerTender = summary['avg_bids_per_tender'] ?? 0;

    // تحويل القيم إلى أرقام
    final totalTendersNum = _parseInt(totalTenders);
    final activeTendersNum = _parseInt(activeTenders);
    final completedTendersNum = _parseInt(completedTenders);
    final totalBidsNum = _parseInt(totalBids);
    final avgBidsNum = _parseNumber(avgBidsPerTender);

    print('📋 بناء تقرير المناقصات');
    print('   total_tenders: $totalTendersNum');
    print('   total_bids: $totalBidsNum');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ملخص المناقصات',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.5,
          children: [
            _buildStatItem('إجمالي المناقصات', totalTendersNum.toString(), Colors.blue, Icons.gavel),
            _buildStatItem('نشطة', activeTendersNum.toString(), Colors.green, Icons.play_arrow),
            _buildStatItem('مكتملة', completedTendersNum.toString(), Colors.teal, Icons.check_circle),
            _buildStatItem('إجمالي العروض', totalBidsNum.toString(), Colors.orange, Icons.landscape),
            _buildStatItem('متوسط العروض', avgBidsNum.toStringAsFixed(1), Colors.purple, Icons.trending_up),
          ],
        ),
      ],
    );
  }

  Widget _buildProvidersReport(Map<String, dynamic> data) {
    final summary = data['summary'] ?? {};

    // استخدام القيم الافتراضية إذا كانت null
    final totalProviders = _parseInt(summary['total_providers'] ?? 0);
    final newProviders = _parseInt(summary['new_providers'] ?? 0);
    final certifiedProviders = _parseInt(summary['certified_providers'] ?? 0);
    final pendingProviders = _parseInt(summary['pending_providers'] ?? 0);
    final avgRating = _parseNumber(summary['average_rating'] ?? 0.0);

    print('👷 بناء تقرير المزودين');
    print('   total_providers: $totalProviders (${totalProviders.runtimeType})');
    print('   new_providers: $newProviders (${newProviders.runtimeType})');
    print('   certified_providers: $certifiedProviders (${certifiedProviders.runtimeType})');
    print('   pending_providers: $pendingProviders (${pendingProviders.runtimeType})');
    print('   average_rating: $avgRating (${avgRating.runtimeType})');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ملخص المزودين',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.5,
          children: [
            _buildStatItem('إجمالي المزودين', totalProviders.toString(), Colors.blue, Icons.people),
            _buildStatItem('جدد', newProviders.toString(), Colors.green, Icons.new_releases),
            _buildStatItem('معتمدين', certifiedProviders.toString(), Colors.teal, Icons.verified),
            _buildStatItem('بانتظار المراجعة', pendingProviders.toString(), Colors.orange, Icons.pending),
            _buildStatItem('متوسط التقييم', avgRating.toStringAsFixed(1), Colors.purple, Icons.star),
          ],
        ),
      ],
    );
  }

  Widget _buildStatItem(String title, String value, Color color, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryStats(ReportsViewModel viewModel) {
    return Card(
      margin: const EdgeInsets.only(top: 24),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'معلومات إضافية',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('الفترة:', '${_dateFormat.format(_startDate!)} إلى ${_dateFormat.format(_endDate!)}'),
            _buildInfoRow('وقت التوليد:', DateFormat('yyyy/MM/dd HH:mm').format(DateTime.now())),
            _buildInfoRow('نوع التقرير:', _getReportTitle(_selectedReportType)),
            if (viewModel.reportData?['generated_by'] != null)
              _buildInfoRow('مولِد التقرير:', viewModel.reportData!['generated_by']),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  String _getReportTitle(String type) {
    switch (type) {
      case 'financial': return 'تقرير مالي';
      case 'users': return 'تقرير المستخدمين';
      case 'tenders': return 'تقرير المناقصات';
      case 'providers': return 'تقرير المزودين';
      default: return 'تقرير';
    }
  }

  // ====== دوال مساعدة جديدة ======

  double _parseNumber(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }

  int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      return int.tryParse(value) ?? 0;
    }
    return 0;
  }

  String _formatCurrency(dynamic amount) {
    final numValue = _parseNumber(amount);
    return numValue.toStringAsFixed(0);
  }

  double _getHeightFactor(dynamic amount, dynamic total) {
    final amt = _parseNumber(amount);
    final tot = _parseNumber(total);

    if (tot == 0) return 0;
    final factor = amt / tot;

    // تحديد قيمة قصوى للارتفاع
    return factor > 1.0 ? 1.0 : factor;
  }

  Future<void> _selectStartDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null && picked != _startDate) {
      setState(() {
        _startDate = picked;
      });
    }
  }

  Future<void> _selectEndDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? DateTime.now(),
      firstDate: _startDate ?? DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null && picked != _endDate) {
      setState(() {
        _endDate = picked;
      });
    }
  }

  Future<void> _generateReport() async {
    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى اختيار النطاق الزمني')),
      );
      return;
    }

    print('🚀 بدء توليد التقرير...');
    print('📅 من: ${_dateFormat.format(_startDate!)} إلى: ${_dateFormat.format(_endDate!)}');
    print('📊 نوع: $_selectedReportType');

    await _viewModel.generateReport(
      startDate: _dateFormat.format(_startDate!),
      endDate: _dateFormat.format(_endDate!),
      type: _selectedReportType,
    );
  }

  Future<void> _downloadReport() async {
    if (_viewModel.reportData == null) return;

    // TODO: Implement PDF generation and download
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('تحميل التقرير'),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.picture_as_pdf, size: 64, color: Colors.red),
              SizedBox(height: 16),
              Text('سيتم تحميل التقرير بصيغة PDF'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('جاري تحميل التقرير...')),
                );
              },
              child: const Text('تحميل'),
            ),
          ],
        );
      },
    );
  }
}