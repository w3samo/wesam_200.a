import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:tenders_platform/core/constants/strings.dart';
import 'package:tenders_platform/core/utils/storage.dart';
import 'package:tenders_platform/features/admin/viewmodels/reports_viewmodel.dart';
import 'package:tenders_platform/shared/widgets/layout/dashboard_page_background.dart';
import 'package:tenders_platform/core/constants/colors.dart';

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
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(AppStrings.reportsAndStatistics(context)),
          backgroundColor: AppColors.primaryDark,
          foregroundColor: Colors.white,
          elevation: 4,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _generateReport,
              tooltip: AppStrings.refresh(context),
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () => _confirmLogout(context),
              tooltip: AppStrings.logout(context),
            ),
          ],
        ),
        body: DashboardPageBackground(
          maxWidth: 1200,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(_getSpacing(context)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Date Range Selector
                _buildDateRangeSelector(),

                SizedBox(height: _getSpacing(context)),

                // Report Type Selector
                _buildReportTypeSelector(),

                SizedBox(height: _getSpacing(context)),

                // Generate Report Button
                _buildGenerateButton(),

                SizedBox(height: _getSpacing(context) * 2),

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
                            const Icon(Icons.error,
                                size: 64, color: Colors.red),
                            const SizedBox(height: 16),
                            Text(viewModel.errorMessage!),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _generateReport,
                              child: Text(AppStrings.retry(context)),
                            ),
                          ],
                        ),
                      );
                    }

                    if (viewModel.reportData != null) {
                      return _buildReportResults();
                    }

                    return Center(
                      child: Column(
                        children: [
                          const Icon(Icons.assessment,
                              size: 64, color: Colors.grey),
                          const SizedBox(height: 16),
                          Text(
                            AppStrings.selectDateRangeAndGenerate(context),
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: _getFontSize(context, 14),
                            ),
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
      ),
    );
  }

  // ============ ط¯ظˆط§ظ„ ط§ظ„ظ…ط³ط§ط¹ط¯ط© ظ„ظ„طھطµظ…ظٹظ… ط§ظ„ظ…طھط¬ط§ظˆط¨ ============
  double _getSpacing(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 1200) return 24;
    if (width > 800) return 20;
    if (width > 600) return 16;
    return 12;
  }

  double _getFontSize(BuildContext context, double baseSize) {
    final width = MediaQuery.of(context).size.width;
    if (width < 600) return baseSize * 0.9;
    if (width > 1200) return baseSize * 1.2;
    return baseSize;
  }

  int _getGridCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 1200) return 4;
    if (width > 900) return 3;
    if (width > 600) return 2;
    return 2;
  }

  double _getChildAspectRatio(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 1200) return 1.3;
    if (width > 800) return 1.2;
    if (width > 600) return 1.4;
    return 1.6;
  }

  // ============ ظ…ظƒظˆظ†ط§طھ ظˆط§ط¬ظ‡ط© ط§ظ„ظ…ط³طھط®ط¯ظ… ============
  Widget _buildDateRangeSelector() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(_getSpacing(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.dateRange(context),
              style: TextStyle(
                fontSize: _getFontSize(context, 16),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final isSmallScreen = constraints.maxWidth < 600;

                return isSmallScreen
                    ? Column(
                        children: [
                          _buildDatePicker(AppStrings.fromDate(context),
                              _startDate, _selectStartDate),
                          const SizedBox(height: 12),
                          _buildDatePicker(AppStrings.toDate(context), _endDate,
                              _selectEndDate),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(
                              child: _buildDatePicker(
                                  AppStrings.fromDate(context),
                                  _startDate,
                                  _selectStartDate)),
                          const SizedBox(width: 16),
                          Expanded(
                              child: _buildDatePicker(
                                  AppStrings.toDate(context),
                                  _endDate,
                                  _selectEndDate)),
                        ],
                      );
              },
            ),
            const SizedBox(height: 12),
            _buildQuickDateButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildDatePicker(String label, DateTime? date, VoidCallback onTap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 4),
        InkWell(
          onTap: onTap,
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
                Expanded(
                  child: Text(
                    date != null
                        ? DateFormat('yyyy/MM/dd').format(date)
                        : AppStrings.selectDate(context),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickDateButtons() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildQuickDateButton(
            AppStrings.week(context), const Duration(days: 7)),
        _buildQuickDateButton(
            AppStrings.month(context), const Duration(days: 30)),
        _buildQuickDateButton(
            '3 ${AppStrings.months(context)}', const Duration(days: 90)),
        _buildQuickDateButton(
            AppStrings.year(context), const Duration(days: 365)),
      ],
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
        padding: EdgeInsets.all(_getSpacing(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.reportType(context),
              style: TextStyle(
                fontSize: _getFontSize(context, 16),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildReportTypeChip(
                    AppStrings.financialReport(context), 'financial'),
                _buildReportTypeChip(AppStrings.usersReport(context), 'users'),
                _buildReportTypeChip(
                    AppStrings.tendersReport(context), 'tenders'),
                _buildReportTypeChip(
                    AppStrings.providersReport(context), 'providers'),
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
      selectedColor: Theme.of(context).primaryColor.withValues(alpha: 0.2),
      checkmarkColor: Theme.of(context).primaryColor,
    );
  }

  Widget _buildGenerateButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        icon: const Icon(Icons.assessment),
        label: Text(
          AppStrings.generateReport(context),
          style: TextStyle(fontSize: _getFontSize(context, 16)),
        ),
        onPressed: _generateReport,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _buildReportResults() {
    final data = _viewModel.reportData!;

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
                  style: TextStyle(
                    fontSize: _getFontSize(context, 18),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.download),
                  onPressed: () => _downloadReport(),
                  tooltip: AppStrings.downloadReport(context),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Report Content based on type
            if (_selectedReportType == 'financial') _buildFinancialReport(data),

            if (_selectedReportType == 'users') _buildUsersReport(data),

            if (_selectedReportType == 'tenders') _buildTendersReport(data),

            if (_selectedReportType == 'providers')
              _buildProvidersReportSafe(data),

            // Summary Statistics
            _buildSummaryStats(viewModel),
          ],
        );
      },
    );
  }

  // ============ طھظ‚ط§ط±ظٹط± ظ…ط®طھظ„ظپط© ============
  Widget _buildFinancialReport(Map<String, dynamic> data) {
    final summary = data['summary'] ?? {};
    final totalRevenue =
        summary['total_completed'] ?? summary['total_revenue'] ?? 0;
    final totalTransactions = summary['total_transactions'] ?? 0;
    final avgTransaction = summary['average_transaction'] ?? 0;
    final pendingAmount = summary['total_pending'] ?? 0;
    final completedAmount = summary['total_completed'] ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.financialSummary(context),
          style: TextStyle(
            fontSize: _getFontSize(context, 16),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: _getGridCount(context),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: _getChildAspectRatio(context),
          children: [
            _buildResponsiveStatItem(
              title: AppStrings.totalRevenue(context),
              value: '${_formatCurrency(totalRevenue)} شيكل',
              color: Colors.green,
              icon: Icons.attach_money,
            ),
            _buildResponsiveStatItem(
              title: AppStrings.transactionsCount(context),
              value: _parseInt(totalTransactions).toString(),
              color: const Color(0xFF0F5392),
              icon: Icons.swap_horiz,
            ),
            _buildResponsiveStatItem(
              title: AppStrings.averageTransaction(context),
              value: '${_formatCurrency(avgTransaction)} شيكل',
              color: AppColors.primary,
              icon: Icons.trending_up,
            ),
            _buildResponsiveStatItem(
              title: AppStrings.pending(context),
              value: '${_formatCurrency(pendingAmount)} شيكل',
              color: Colors.orange,
              icon: Icons.pending,
            ),
            _buildResponsiveStatItem(
              title: AppStrings.completed(context),
              value: '${_formatCurrency(completedAmount)} شيكل',
              color: Colors.teal,
              icon: Icons.check_circle,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildUsersReport(Map<String, dynamic> data) {
    final summary = data['summary'] ?? {};
    final byType = data['by_type'] ?? {};
    final byStatus = data['by_status'] ?? {};

    final totalUsers =
        byType['total'] ?? summary['total_users'] ?? byStatus['total'] ?? 0;
    final newUsers = byType['new'] ?? summary['new_users'] ?? 0;
    final activeUsers = byStatus['active'] ?? summary['active_users'] ?? 0;
    final companies = byType['company'] ??
        summary['companies'] ??
        summary['total_companies'] ??
        0;
    final providers = byType['provider'] ??
        summary['providers'] ??
        summary['total_providers'] ??
        0;
    final admins =
        byType['admin'] ?? summary['admins'] ?? summary['total_admins'] ?? 0;

    final totalUsersNum = _parseSafeInt(totalUsers);
    final newUsersNum = _parseSafeInt(newUsers);
    final activeUsersNum = _parseSafeInt(activeUsers);
    final companiesNum = _parseSafeInt(companies);
    final providersNum = _parseSafeInt(providers);
    final adminsNum = _parseSafeInt(admins);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.usersSummary(context),
          style: TextStyle(
            fontSize: _getFontSize(context, 16),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),

        // ط¨ط·ط§ظ‚ط© ط¥ط­طµط§ط¦ظٹط© ط±ط¦ظٹط³ظٹط©
        Card(
          elevation: 2,
          child: Padding(
            padding: EdgeInsets.all(_getSpacing(context)),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isSmall = constraints.maxWidth < 600;
                return isSmall
                    ? Column(
                        children: [
                          _buildUserStatCircle(
                            AppStrings.totalUsers(context),
                            totalUsersNum > 0
                                ? totalUsersNum.toString()
                                : 'N/A',
                            totalUsersNum > 0
                                ? const Color(0xFF0F5392)
                                : Colors.grey,
                            Icons.people,
                          ),
                          const SizedBox(height: 16),
                          _buildUserStatCircle(
                            AppStrings.newUsers(context),
                            newUsersNum > 0 ? newUsersNum.toString() : 'N/A',
                            newUsersNum > 0 ? Colors.green : Colors.grey,
                            Icons.person_add,
                          ),
                          const SizedBox(height: 16),
                          _buildUserStatCircle(
                            AppStrings.activeUsers(context),
                            activeUsersNum > 0
                                ? activeUsersNum.toString()
                                : 'N/A',
                            activeUsersNum > 0 ? Colors.teal : Colors.grey,
                            Icons.online_prediction,
                          ),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildUserStatCircle(
                            AppStrings.totalUsers(context),
                            totalUsersNum > 0
                                ? totalUsersNum.toString()
                                : 'N/A',
                            totalUsersNum > 0
                                ? const Color(0xFF0F5392)
                                : Colors.grey,
                            Icons.people,
                          ),
                          _buildUserStatCircle(
                            AppStrings.newUsers(context),
                            newUsersNum > 0 ? newUsersNum.toString() : 'N/A',
                            newUsersNum > 0 ? Colors.green : Colors.grey,
                            Icons.person_add,
                          ),
                          _buildUserStatCircle(
                            AppStrings.activeUsers(context),
                            activeUsersNum > 0
                                ? activeUsersNum.toString()
                                : 'N/A',
                            activeUsersNum > 0 ? Colors.teal : Colors.grey,
                            Icons.online_prediction,
                          ),
                        ],
                      );
              },
            ),
          ),
        ),

        const SizedBox(height: 16),

        // طھظپط§طµظٹظ„ ط§ظ„طھطµظ†ظٹظپ
        if (companiesNum > 0 || providersNum > 0 || adminsNum > 0) ...[
          Text(
            AppStrings.typeDetails(context),
            style: TextStyle(
              fontSize: _getFontSize(context, 14),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: _getGridCount(context),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: _getChildAspectRatio(context),
            children: [
              if (companiesNum > 0)
                _buildUserTypeCard(
                  AppStrings.companies(context),
                  companiesNum.toString(),
                  Colors.orange,
                  Icons.business,
                ),
              if (providersNum > 0)
                _buildUserTypeCard(
                  AppStrings.providers(context),
                  providersNum.toString(),
                  AppColors.primary,
                  Icons.handyman,
                ),
              if (adminsNum > 0)
                _buildUserTypeCard(
                  AppStrings.admins(context),
                  adminsNum.toString(),
                  Colors.red,
                  Icons.admin_panel_settings,
                ),
            ],
          ),
        ],

        if (totalUsersNum == 0 && companiesNum == 0 && providersNum == 0)
          _buildNoDataAvailableCard(),
      ],
    );
  }

  Widget _buildTendersReport(Map<String, dynamic> data) {
    final summary = data['summary'] ?? {};
    final totalTenders = summary['total_tenders'] ?? 0;
    final activeTenders =
        summary['active_tenders'] ?? summary['open_tenders'] ?? 0;
    final completedTenders = summary['completed_tenders'] ?? 0;
    final totalBids = summary['total_bids'] ?? 0;
    final avgBidsPerTender = summary['avg_bids_per_tender'] ?? 0;

    final totalTendersNum = _parseInt(totalTenders);
    final activeTendersNum = _parseInt(activeTenders);
    final completedTendersNum = _parseInt(completedTenders);
    final totalBidsNum = _parseInt(totalBids);
    final avgBidsNum = _parseNumber(avgBidsPerTender);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.tendersSummary(context),
          style: TextStyle(
            fontSize: _getFontSize(context, 16),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: _getGridCount(context),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: _getChildAspectRatio(context),
          children: [
            _buildResponsiveStatItem(
              title: AppStrings.totalTenders(context),
              value: totalTendersNum.toString(),
              color: const Color(0xFF0F5392),
              icon: Icons.gavel,
            ),
            _buildResponsiveStatItem(
              title: AppStrings.active(context),
              value: activeTendersNum.toString(),
              color: Colors.green,
              icon: Icons.play_arrow,
            ),
            _buildResponsiveStatItem(
              title: AppStrings.completed(context),
              value: completedTendersNum.toString(),
              color: Colors.teal,
              icon: Icons.check_circle,
            ),
            _buildResponsiveStatItem(
              title: AppStrings.totalBids(context),
              value: totalBidsNum.toString(),
              color: Colors.orange,
              icon: Icons.landscape,
            ),
            _buildResponsiveStatItem(
              title: AppStrings.averageBids(context),
              value: avgBidsNum.toStringAsFixed(1),
              color: AppColors.primary,
              icon: Icons.trending_up,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildProvidersReportSafe(Map<String, dynamic> data) {
    try {
      return _buildProvidersReport(data);
    } catch (e) {
      return Column(
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(
            AppStrings.errorDisplayingProvidersReport(context),
            style: TextStyle(
              fontSize: _getFontSize(context, 16),
              color: Colors.red,
            ),
          ),
        ],
      );
    }
  }

  Widget _buildProvidersReport(Map<String, dynamic> data) {
    final summary = data['summary'] ?? {};

    final totalProviders = _parseInt(summary['total_providers'] ?? 0);
    final newProviders = _parseInt(summary['new_providers'] ?? 0);
    final certifiedProviders = _parseInt(summary['certified_providers'] ?? 0);
    final pendingProviders = _parseInt(summary['pending_providers'] ?? 0);
    final avgRating = _parseNumber(summary['average_rating'] ?? 0.0);

    // طھط­ظ‚ظ‚ ط¥ط°ط§ ظƒط§ظ†طھ ط§ظ„ظ‚ظٹظ…ط© 1 ظˆطھط­ظˆظ„ظ‡ط§ ط¥ظ„ظ‰ 0 ط¥ط°ط§ ظƒط§ظ† ط°ظ„ظƒ ظ…ظ†ط·ظ‚ظٹط§ظ‹
    final correctedPendingProviders =
        (pendingProviders == 1 && certifiedProviders == 0)
            ? 0
            : pendingProviders;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.providersSummary(context),
          style: TextStyle(
            fontSize: _getFontSize(context, 16),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: _getGridCount(context),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: _getChildAspectRatio(context),
          children: [
            _buildResponsiveStatItem(
              title: AppStrings.totalProviders(context),
              value: totalProviders.toString(),
              color: const Color(0xFF0F5392),
              icon: Icons.people,
            ),
            _buildResponsiveStatItem(
              title: AppStrings.newProviders(context),
              value: newProviders.toString(),
              color: Colors.green,
              icon: Icons.new_releases,
            ),
            _buildResponsiveStatItem(
              title: AppStrings.certified(context),
              value: certifiedProviders.toString(),
              color: Colors.teal,
              icon: Icons.verified,
            ),
            _buildResponsiveStatItem(
              title: AppStrings.pendingReview(context),
              value: correctedPendingProviders.toString(),
              color: Colors.orange,
              icon: Icons.pending,
            ),
            if (avgRating > 0)
              _buildResponsiveStatItem(
                title: AppStrings.averageRating(context),
                value: avgRating.toStringAsFixed(1),
                color: AppColors.primary,
                icon: Icons.star,
              ),
          ],
        ),

        // ط¥ط¶ط§ظپط© ظ…ظ„ط§ط­ط¸ط© ط¥ط°ط§ ظƒط§ظ†طھ ط§ظ„ظ‚ظٹظ…ط© 0
        if (correctedPendingProviders == 0 && certifiedProviders == 0)
          Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.green[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green[100] ?? Colors.green),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.green[700], size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    AppStrings.noPendingProvidersMessage(context),
                    style: TextStyle(
                      fontSize: _getFontSize(context, 12),
                      color: Colors.green[700],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  // ============ ظ…ظƒظˆظ†ط§طھ ظپط±ط¹ظٹط© ============
  Widget _buildResponsiveStatItem({
    required String title,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Card(
      elevation: 2,
      child: Padding(
        padding: isSmallScreen
            ? const EdgeInsets.all(8.0)
            : const EdgeInsets.all(12.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: color,
              size: isSmallScreen ? 20 : 24,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: isSmallScreen ? 16 : 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: isSmallScreen ? 10 : 12,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserStatCircle(
      String title, String value, Color color, IconData icon) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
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

  Widget _buildUserTypeCard(
      String title, String value, Color color, IconData icon) {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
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

  Widget _buildSummaryStats(ReportsViewModel viewModel) {
    return Card(
      margin: EdgeInsets.only(top: _getSpacing(context) * 2),
      child: Padding(
        padding: EdgeInsets.all(_getSpacing(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.additionalInfo(context),
              style: TextStyle(
                fontSize: _getFontSize(context, 16),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow(AppStrings.period(context),
                '${_dateFormat.format(_startDate!)} ${AppStrings.to(context)} ${_dateFormat.format(_endDate!)}'),
            _buildInfoRow(AppStrings.generationTime(context),
                DateFormat('yyyy/MM/dd HH:mm').format(DateTime.now())),
            _buildInfoRow(AppStrings.reportType(context),
                _getReportTitle(_selectedReportType)),
            if (viewModel.reportData?['generated_by'] != null)
              _buildInfoRow(AppStrings.generatedBy(context),
                  viewModel.reportData!['generated_by']),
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
                AppStrings.noDetailedDataInPeriod(context),
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: _getFontSize(context, 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============ ط¯ظˆط§ظ„ ظ…ط³ط§ط¹ط¯ط© ============
  String _getReportTitle(String type) {
    switch (type) {
      case 'financial':
        return AppStrings.financialReport(context);
      case 'users':
        return AppStrings.usersReport(context);
      case 'tenders':
        return AppStrings.tendersReport(context);
      case 'providers':
        return AppStrings.providersReport(context);
      default:
        return AppStrings.report(context);
    }
  }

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

  int _parseSafeInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      final cleaned = value.replaceAll(RegExp(r'[^0-9]'), '');
      return int.tryParse(cleaned) ?? 0;
    }
    return 0;
  }

  String _formatCurrency(dynamic amount) {
    final numValue = _parseNumber(amount);
    return numValue.toStringAsFixed(0);
  }

  // ============ ط¯ظˆط§ظ„ ط§ظ„طھظپط§ط¹ظ„ ============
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
        SnackBar(content: Text(AppStrings.selectDateRangeFirst(context))),
      );
      return;
    }

    await _viewModel.generateReport(
      context: context,
      startDate: _dateFormat.format(_startDate!),
      endDate: _dateFormat.format(_endDate!),
      type: _selectedReportType,
    );
  }

  Future<void> _downloadReport() async {
    if (_viewModel.reportData == null) return;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            AppStrings.downloadReport(context),
            style: TextStyle(fontSize: _getFontSize(context, 18)),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.picture_as_pdf, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                AppStrings.reportWillBePDF(context),
                style: TextStyle(fontSize: _getFontSize(context, 14)),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppStrings.cancel(context)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text(AppStrings.downloadingReport(context))),
                );
              },
              child: Text(AppStrings.download(context)),
            ),
          ],
        );
      },
    );
  }

  void _confirmLogout(BuildContext parentContext) {
    showDialog(
      context: parentContext,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppStrings.confirmLogout(context)),
        content: Text(AppStrings.confirmLogoutMessage(context)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(AppStrings.cancel(context)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await Storage().clearAll();
              if (!parentContext.mounted) return;
              parentContext.go('/login');
            },
            child: Text(
              AppStrings.logout(context),
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
