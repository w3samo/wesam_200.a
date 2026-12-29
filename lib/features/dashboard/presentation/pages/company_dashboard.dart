import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/constants/strings.dart'; // ✅ إضافة
import 'package:tenders_platform/core/services/tender_service.dart';
import 'package:tenders_platform/core/services/notification_service.dart';
import 'package:tenders_platform/core/utils/storage.dart';
import 'package:tenders_platform/features/dashboard/data/dashboard_repository.dart';
import 'package:tenders_platform/shared/models/tender_model.dart';
import 'package:tenders_platform/shared/models/bid_model.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';
import 'package:tenders_platform/shared/widgets/layout/dashboard_page_background.dart';
import 'package:tenders_platform/features/tenders/presentation/pages/tender_bids_page.dart';
import 'package:tenders_platform/features/financial/presentation/pages/company_payments_page.dart';
import 'package:tenders_platform/features/financial/presentation/pages/payment_proof_upload_page.dart';
import 'package:tenders_platform/features/tenders/presentation/pages/close_tender_page.dart';

// أنواع الشاشات للتفاعل
enum ScreenSize { small, medium, large }

class CompanyDashboard extends StatefulWidget {
  const CompanyDashboard({super.key});

  @override
  State<CompanyDashboard> createState() => _CompanyDashboardState();
}

class _CompanyDashboardState extends State<CompanyDashboard> {
  final DashboardRepository _dashboardRepository = DashboardRepository();
  final Storage _storage = Storage();
  final NotificationService _notificationService = NotificationService();
  TenderService? _tenderService;

  // Data Variables
  int _activeTenders = 0;
  int _pendingBids = 0;
  int _completedTenders = 0;
  double _totalSpent = 0.0;
  int _totalTenders = 0;

  List<TenderModel> _recentTenders = [];
  List<BidModel> _recentBids = [];

  final Map<int, int> _bidsCounts = {};
  bool _isLoadingBidsCount = false;

  bool _isLoading = true;
  bool _hasError = false;
  String _companyName = '';
  Map<String, dynamic>? _userData;

  int _unreadNotifications = 0;
  Timer? _notificationTimer;
  Timer? _statusPollingTimer;
  final int _notificationPollingInterval = 60;
  final int _statusPollingInterval = 30;

  @override
  void initState() {
    super.initState();
    _tenderService = TenderService();
    _initializeDashboard();
    _startNotificationPolling();
    _startStatusPolling();
  }

  @override
  void dispose() {
    _notificationTimer?.cancel();
    _statusPollingTimer?.cancel();
    super.dispose();
  }

  // Helper method to get screen size
  ScreenSize _getScreenSize(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 600) return ScreenSize.small;
    if (width < 1200) return ScreenSize.medium;
    return ScreenSize.large;
  }

  void _startNotificationPolling() {
    _loadNotificationCount();
    _notificationTimer = Timer.periodic(
      Duration(seconds: _notificationPollingInterval),
      (timer) {
        _loadNotificationCount();
      },
    );
  }

  void _startStatusPolling() {
    _statusPollingTimer = Timer.periodic(
      Duration(seconds: _statusPollingInterval),
      (timer) {
        _checkTenderStatusUpdates();
      },
    );
  }

  Future<void> _checkTenderStatusUpdates() async {
    if (!mounted || _recentTenders.isEmpty || _tenderService == null) return;

    try {
      bool needsUpdate = false;

      for (var tender in _recentTenders) {
        // تتبع كل الحالات التي تحتاج تحديث
        if (tender.isPaymentPending ||
            tender.isPaymentRejected ||
            tender.isUnderReview ||
            tender.isPaymentConfirmed ||
            tender.isInProgress) {
          final updatedTender =
              await _tenderService!.getTenderDetails(tender.id);

          if (updatedTender.status != tender.status) {
            final index = _recentTenders.indexWhere((t) => t.id == tender.id);
            if (index != -1) {
              _recentTenders[index] = updatedTender;
              needsUpdate = true;

              // إشعارات التحديثات
              if (mounted) {
                if (updatedTender.status == TenderModel.underReview) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(AppStrings.tenderClosed(context)), // ✅
                      backgroundColor: AppColors.info,
                      duration: const Duration(seconds: 3),
                    ),
                  );
                } else if (updatedTender.status ==
                    TenderModel.paymentConfirmed) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(AppStrings.paymentConfirmed(context)), // ✅
                      backgroundColor: AppColors.success,
                      duration: const Duration(seconds: 3),
                    ),
                  );
                } else if (updatedTender.status ==
                    TenderModel.paymentRejected) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(AppStrings.paymentRejected(context)), // ✅
                      backgroundColor: AppColors.warning,
                      duration: const Duration(seconds: 3),
                    ),
                  );
                }
              }
            }
          }
        }
      }

      if (needsUpdate && mounted) {
        setState(() {});
      }
    } catch (e) {
      // Best-effort: failure is intentionally ignored here.
    }
  }

  Future<void> _loadNotificationCount() async {
    try {
      final stats = await _notificationService.getNotificationStats();
      if (mounted) {
        setState(() {
          if (stats['success'] == true) {
            _unreadNotifications = stats['unread'] ?? 0;
          }
        });
      }
    } catch (e) {
      // Best-effort: failure is intentionally ignored here.
    }
  }

  Future<void> _initializeDashboard() async {
    await Future.delayed(const Duration(milliseconds: 300));
    await _loadUserData();
    await _loadDashboardData();
  }

  void _navigateToFinancial() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const CompanyPaymentsPage(),
      ),
    );
  }

  Future<void> _loadUserData() async {
    final userDataString = _storage.getUserData();
    try {
      _userData = jsonDecode(userDataString as String);
      _companyName = _userData?['name'] ?? AppStrings.company(context);
    } catch (e) {
      // Best-effort: failure is intentionally ignored here.
    }
  }

  Future<void> _loadDashboardData() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final stats = await _dashboardRepository.getCompanyStats();

      if (!mounted) return;

      if (stats['success'] == true) {
        setState(() {
          _activeTenders = stats['activeTenders'] ?? 0;
          _completedTenders = stats['completedTenders'] ?? 0;
          _pendingBids = stats['pendingBids'] ?? 0;
          _totalSpent = (stats['totalSpent'] ?? 0).toDouble();
          _recentTenders = (stats['recentTenders'] as List<TenderModel>?) ?? [];
          _totalTenders = stats['totalTenders'] ?? 0;
          _isLoading = false;
        });

        _loadRecentBids();

        if (_recentTenders.isNotEmpty) {
          _loadBidsCounts();
        }
      } else {
        setState(() {
          _hasError = true;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  Future<void> _loadRecentBids() async {
    try {
      final activeTenders = _recentTenders.where((t) => t.isActive).toList();
      if (activeTenders.isEmpty) return;

      List<BidModel> allRecentBids = [];
      for (var tender in activeTenders) {
        try {
          final bids = await _dashboardRepository.getProviderBids();
          final tenderBids =
              bids.where((bid) => bid.tender?.id == tender.id).toList();
          allRecentBids.addAll(tenderBids);
        } catch (e) {
          // Best-effort: failure is intentionally ignored here.
        }
      }

      if (mounted) {
        setState(() {
          _recentBids = allRecentBids.take(5).toList();
        });
      }
    } catch (e) {
      // Best-effort: failure is intentionally ignored here.
    }
  }

  Future<void> _loadBidsCounts() async {
    if (_recentTenders.isEmpty || _tenderService == null) {
      return;
    }

    setState(() {
      _isLoadingBidsCount = true;
    });

    try {
      for (var tender in _recentTenders) {
        if (!_bidsCounts.containsKey(tender.id)) {
          final count = await _tenderService!.getTenderBidsCount(tender.id);

          if (mounted) {
            setState(() {
              _bidsCounts[tender.id] = count;
            });
          }

          await Future.delayed(const Duration(milliseconds: 50));
        }
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingBidsCount = false;
        });
      }
    }
  }

  // Navigation Methods
  void _navigateToTenders() => context.push('/company/tenders');
  void _navigateToCreateTender() => context.push('/company/tenders/create');
  void _navigateToBids() => context.push('/company/bids');
  void _navigateToProfile() => context.push('/company/profile');
  void _navigateToTenderDetails(int tenderId) =>
      context.push('/company/tenders/$tenderId');
  void _navigateToBidDetails(int bidId) => context.push('/company/bids/$bidId');

  void _navigateToTenderBids(int tenderId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => TenderBidsPage(tenderId: tenderId),
      ),
    );
  }

  void _navigateToPaymentProofUpload(int tenderId) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PaymentProofUploadPage(
          tenderId: tenderId,
          tenderTitle: '',
        ),
      ),
    );

    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.uploadSuccess(context)), // ✅
          backgroundColor: AppColors.success,
        ),
      );
      _refreshData();
    }
  }

  void _navigateToCloseTender(int tenderId) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CloseTenderPage(tenderId: tenderId),
      ),
    );

    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.tenderClosed(context)), // ✅
          backgroundColor: AppColors.success,
        ),
      );
      _refreshData();
    }
  }

  void _navigateToNotifications() async {
    await context.push('/notifications');
    _loadNotificationCount();
  }

  void _logout() async {
    try {
      await _storage.clearUserData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.logout(context)), // ✅
            backgroundColor: AppColors.success,
          ),
        );
        context.go('/login');
      }
    } catch (e) {
      // Best-effort: failure is intentionally ignored here.
    }
  }

  Future<void> _refreshData() async {
    setState(() {
      _bidsCounts.clear();
      _recentBids.clear();
    });

    await _loadDashboardData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: AppStrings.dashboard(context), // ✅
        actions: [
          _buildNotificationsButton(),
          IconButton(
            icon: const Icon(Icons.logout_outlined,
                size: 24, color: AppColors.black),
            onPressed: _logout,
            tooltip: AppStrings.logout(context), // ✅
          ),
        ],
      ),
      body: DashboardPageBackground(
        child: _buildBody(),
      ),
    );
  }

  Widget _buildNotificationsButton() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          icon: Icon(
            _unreadNotifications > 0
                ? Icons.notifications
                : Icons.notifications_outlined,
            size: 24,
            color: AppColors.black,
          ),
          onPressed: _navigateToNotifications,
          tooltip: AppStrings.notifications(context), // ✅
        ),
        if (_unreadNotifications > 0)
          Positioned(
            right: 5,
            top: 5,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: AppColors.error,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  _unreadNotifications > 9 ? '9+' : '$_unreadNotifications',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildBody() {
    if (_isLoading) return _buildShimmerLoading();
    if (_hasError) return _buildErrorView();

    return RefreshIndicator(
      onRefresh: _refreshData,
      color: AppColors.primary,
      backgroundColor: AppColors.background,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: _buildDashboardContent(),
      ),
    );
  }

  Widget _buildDashboardContent() {
    final screenSize = _getScreenSize(context);

    return Center(
      child: Container(
        constraints: BoxConstraints(
          maxWidth: screenSize == ScreenSize.large ? 1400 : double.infinity,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: screenSize == ScreenSize.large
              ? 48
              : screenSize == ScreenSize.medium
                  ? 32
                  : 16,
          vertical: 24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWelcomeSection(),
            const SizedBox(height: 32),
            _buildQuickStatsSection(),
            const SizedBox(height: 32),
            _buildQuickActionsSection(),
            const SizedBox(height: 32),
            if (_recentTenders.isNotEmpty) _buildRecentTendersSection(),
            const SizedBox(height: 32),
            if (_recentBids.isNotEmpty) _buildRecentBidsSection(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 120,
            decoration: BoxDecoration(
              color: AppColors.lightGray,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          const SizedBox(height: 24),
          Container(height: 24, width: 150, color: AppColors.lightGray),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.2,
            children: List.generate(
                4,
                (_) => Container(
                      decoration: BoxDecoration(
                        color: AppColors.lightGray,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    )),
          ),
          const SizedBox(height: 24),
          Container(height: 24, width: 120, color: AppColors.lightGray),
          const SizedBox(height: 16),
          for (int i = 0; i < 4; i++)
            Container(
              height: 60,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: AppColors.lightGray,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 80, color: AppColors.error),
            const SizedBox(height: 20),
            Text(
              AppStrings.errorOccurred(context), // ✅
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.black,
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                AppStrings.loadDataFailed(context), // ✅
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.gray,
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: _refreshData,
              icon: const Icon(Icons.refresh, size: 20),
              label: Text(AppStrings.retry(context),
                  style: const TextStyle(fontSize: 16)), // ✅
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeSection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenSize = _getScreenSize(context);
        final isLarge = screenSize == ScreenSize.large;
        final isMedium = screenSize == ScreenSize.medium;

        return Container(
          padding: isLarge
              ? const EdgeInsets.all(32)
              : isMedium
                  ? const EdgeInsets.all(24)
                  : const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.primaryLight],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(isLarge ? 30 : 20),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.25),
                blurRadius: 15,
                spreadRadius: 2,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.welcomeBackCompany(context, _companyName), // ✅
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: isLarge
                            ? 28
                            : isMedium
                                ? 22
                                : 20,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppStrings.dashboardSummary(
                          context, _activeTenders, _pendingBids), // ✅
                      style: TextStyle(
                        color: AppColors.white.withValues(alpha: 0.95),
                        fontSize: isLarge
                            ? 18
                            : isMedium
                                ? 16
                                : 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (isLarge) ...[
                      const SizedBox(height: 20),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          _buildWelcomeStat(
                              AppStrings.completedTenders(context),
                              '$_completedTenders'),
                          _buildWelcomeStat(AppStrings.totalTenders(context),
                              '$_totalTenders'),
                          _buildWelcomeStat(AppStrings.totalSpent(context),
                              '${_totalSpent.toStringAsFixed(0)} شيكل'),
                        ],
                      ),
                    ] else if (_completedTenders > 0) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check_circle,
                                color: Colors.green[300], size: 16),
                            const SizedBox(width: 6),
                            Text(
                              AppStrings.completedTendersCount(
                                  context, _completedTenders), // ✅
                              style: TextStyle(
                                color: Colors.green[300],
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (isLarge) const SizedBox(width: 40),
              Container(
                width: isLarge
                    ? 100
                    : isMedium
                        ? 80
                        : 70,
                height: isLarge
                    ? 100
                    : isMedium
                        ? 80
                        : 70,
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(isLarge ? 50 : 35),
                  border: Border.all(
                    color: AppColors.white.withValues(alpha: 0.3),
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.business,
                  color: AppColors.white,
                  size: 42,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWelcomeStat(String title, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: AppColors.white.withValues(alpha: 0.8),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStatsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.quickStats(context), // ✅
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: AppColors.black,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final screenSize = _getScreenSize(context);
            int crossAxisCount;

            if (screenSize == ScreenSize.large) {
              crossAxisCount = 4;
            } else if (screenSize == ScreenSize.medium) {
              crossAxisCount = 2;
            } else {
              crossAxisCount = 2;
            }

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: screenSize == ScreenSize.large ? 1.0 : 1.1,
              ),
              itemCount: 4,
              itemBuilder: (context, index) =>
                  _buildCompanyResponsiveStatCard(index),
            );
          },
        ),
      ],
    );
  }

  Widget _buildCompanyResponsiveStatCard(int index) {
    final List<Map<String, dynamic>> stats = [
      {
        'title': AppStrings.activeTenders(context),
        'value': _activeTenders.toString(),
        'icon': Icons.assignment_outlined,
        'color': AppColors.primary,
      },
      {
        'title': AppStrings.pendingBids(context),
        'value': _pendingBids.toString(),
        'icon': Icons.request_quote_outlined,
        'color': AppColors.warning,
      },
      {
        'title': AppStrings.completed(context),
        'value': _completedTenders.toString(),
        'icon': Icons.check_circle_outline,
        'color': AppColors.success,
      },
      {
        'title': AppStrings.totalSpentShort(context),
        'value': '${_totalSpent.toStringAsFixed(0)} شيكل',
        'icon': Icons.attach_money_outlined,
        'color': AppColors.info,
      },
    ];

    final data = stats[index];

    return _buildStatCard(
      title: data['title'] as String,
      value: data['value'] as String,
      icon: data['icon'] as IconData,
      color: data['color'] as Color,
      iconColor: data['color'] as Color,
      onTap: () {
        if (index == 0 || index == 2) {
          _navigateToTenders();
        } else if (index == 1) {
          _navigateToBids();
        } else {
          _navigateToFinancial();
        }
      },
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    final screenSize = _getScreenSize(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.1),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: color.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
        child: Padding(
          padding: screenSize == ScreenSize.large
              ? const EdgeInsets.all(24)
              : screenSize == ScreenSize.medium
                  ? const EdgeInsets.all(20)
                  : const EdgeInsets.all(18),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: screenSize == ScreenSize.large ? 56 : 46,
                height: screenSize == ScreenSize.large ? 56 : 46,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: color.withValues(alpha: 0.15),
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: screenSize == ScreenSize.large ? 26 : 22,
                ),
              ),
              SizedBox(height: screenSize == ScreenSize.large ? 18 : 14),
              Text(
                value,
                style: TextStyle(
                  fontSize: screenSize == ScreenSize.large ? 26 : 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.black,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: TextStyle(
                  fontSize: screenSize == ScreenSize.large ? 15 : 13,
                  color: AppColors.gray,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.quickActions(context), // ✅
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: AppColors.black,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 16),
        _buildCompanyResponsiveActionButtons(),
      ],
    );
  }

  Widget _buildCompanyResponsiveActionButtons() {
    final screenSize = _getScreenSize(context);

    if (screenSize == ScreenSize.large) {
      return Row(
        children: _buildCompanyActionButtonsList()
            .map((button) => Expanded(child: button))
            .toList(),
      );
    } else if (screenSize == ScreenSize.medium) {
      return Column(
        children: [
          Row(
            children: _buildCompanyActionButtonsList()
                .sublist(0, 2)
                .map((button) => Expanded(child: button))
                .toList(),
          ),
          const SizedBox(height: 12),
          Row(
            children: _buildCompanyActionButtonsList()
                .sublist(2)
                .map((button) => Expanded(child: button))
                .toList(),
          ),
        ],
      );
    } else {
      return Column(
        children: _buildCompanyActionButtonsList()
            .map((button) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: button,
                ))
            .toList(),
      );
    }
  }

  List<Widget> _buildCompanyActionButtonsList() {
    return [
      _buildCompanyActionButton(
        text: AppStrings.myTenders(context), // ✅
        icon: Icons.assignment_outlined,
        color: AppColors.primary,
        onTap: _navigateToTenders,
      ),
      _buildCompanyActionButton(
        text: AppStrings.createTender(context), // ✅
        icon: Icons.add_circle_outline,
        color: AppColors.secondary,
        onTap: _navigateToCreateTender,
      ),
      _buildCompanyActionButton(
        text: AppStrings.profile(context), // ✅
        icon: Icons.person_outline,
        color: AppColors.info,
        onTap: _navigateToProfile,
      ),
      _buildCompanyActionButton(
        text: AppStrings.payments(context), // ✅
        icon: Icons.payments_outlined,
        color: AppColors.success,
        onTap: _navigateToFinancial,
      ),
    ];
  }

  Widget _buildCompanyActionButton({
    required String text,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    int? badgeCount,
  }) {
    final screenSize = _getScreenSize(context);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: Stack(
        children: [
          ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.white,
              foregroundColor: color,
              elevation: 1,
              padding: screenSize == ScreenSize.large
                  ? const EdgeInsets.symmetric(vertical: 22, horizontal: 16)
                  : screenSize == ScreenSize.medium
                      ? const EdgeInsets.symmetric(vertical: 20, horizontal: 12)
                      : const EdgeInsets.symmetric(
                          vertical: 18, horizontal: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: color.withValues(alpha: 0.2),
                  width: 1.5,
                ),
              ),
              shadowColor: color.withValues(alpha: 0.1),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: screenSize == ScreenSize.large ? 26 : 22,
                  color: color,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      fontSize: screenSize == ScreenSize.large ? 16 : 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.black,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          if (badgeCount != null && badgeCount > 0)
            Positioned(
              right: 8,
              top: 8,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: AppColors.error,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    badgeCount > 9 ? '9+' : '$badgeCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRecentTendersSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppStrings.recentTenders(context), // ✅
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: AppColors.black,
                letterSpacing: -0.5,
              ),
            ),
            TextButton(
              onPressed: _navigateToTenders,
              style: TextButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppStrings.viewAll(context), // ✅
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.arrow_back_ios_new,
                      size: 14, color: AppColors.primary),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_isLoadingBidsCount &&
            _recentTenders.any((t) => !_bidsCounts.containsKey(t.id)))
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
              border:
                  Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  AppStrings.loadingBidsCount(context), // ✅
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${_bidsCounts.length}/${_recentTenders.length}',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        LayoutBuilder(
          builder: (context, constraints) {
            final screenSize = _getScreenSize(context);

            if (screenSize == ScreenSize.large) {
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 24,
                  mainAxisSpacing: 24,
                  childAspectRatio: 1.6,
                ),
                itemCount: _recentTenders.length,
                itemBuilder: (context, index) {
                  return _buildWebTenderCard(_recentTenders[index]);
                },
              );
            } else {
              return Column(
                children: _recentTenders.map((tender) {
                  return _buildMobileTenderCard(tender);
                }).toList(),
              );
            }
          },
        ),
      ],
    );
  }

  Widget _buildMobileTenderCard(TenderModel tender) {
    final bidsCount = _bidsCounts[tender.id] ?? 0;
    final isActive = tender.isActive;
    final isPaymentPending = tender.isPaymentPending;
    final isPaymentRejected = tender.isPaymentRejected;
    final isUnderReview = tender.isUnderReview;
    final isPaymentConfirmed = tender.isPaymentConfirmed;
    final isReadyForExecution = tender.isReadyForExecution;
    final isInProgress = tender.isInProgress;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(
          color: AppColors.lightGray.withValues(alpha: 0.5),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tender.title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.black,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.category_outlined,
                            size: 16, color: AppColors.gray),
                        const SizedBox(width: 6),
                        Text(
                          tender.categoryName ??
                              AppStrings.unknown(context), // ✅
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.gray,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: _getStatusColor(tender.status).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color:
                        _getStatusColor(tender.status).withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  '${tender.budget.toStringAsFixed(0)} شيكل',
                  style: TextStyle(
                    fontSize: 13,
                    color: _getStatusColor(tender.status),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildTenderInfo(
                Icons.calendar_today_outlined,
                AppStrings.daysLeftFormat(context, tender.daysLeft), // ✅
                AppColors.gray,
              ),
              const SizedBox(width: 20),
              _buildBidsCountInfo(tender.id, bidsCount, isActive),
              const SizedBox(width: 20),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getStatusColor(tender.status).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _getStatusText(
                      tender.status), // ✅ هذه تستخدم النصوص العربية مباشرة
                  style: TextStyle(
                    fontSize: 12,
                    color: _getStatusColor(tender.status),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 20),
          if (isPaymentConfirmed || isReadyForExecution)
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border:
                    Border.all(color: AppColors.success.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_outlined,
                      color: AppColors.success, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isPaymentConfirmed
                              ? AppStrings.paymentConfirmed(context)
                              : AppStrings.readyForExecution(context), // ✅
                          style: const TextStyle(
                            color: AppColors.success,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isPaymentConfirmed
                              ? AppStrings.paymentConfirmedDesc(context)
                              : AppStrings.readyForExecutionDesc(context), // ✅
                          style: const TextStyle(
                            color: AppColors.gray,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          if (isInProgress)
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.info.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border:
                    Border.all(color: AppColors.info.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.timer_outlined,
                      color: AppColors.info, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.inProgress(context), // ✅
                          style: const TextStyle(
                            color: AppColors.info,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AppStrings.inProgressDesc(context), // ✅
                          style: const TextStyle(
                            color: AppColors.gray,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          if (isPaymentPending || isPaymentRejected || isUnderReview)
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              child: _buildPaymentProofButton(tender),
            ),
          if (isInProgress)
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              child: _buildCloseTenderButton(tender),
            ),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _navigateToTenderDetails(tender.id),
                  style: OutlinedButton.styleFrom(
                    side:
                        const BorderSide(color: AppColors.primary, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    AppStrings.details(context), // ✅
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed:
                      isActive ? () => _navigateToTenderBids(tender.id) : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isActive ? AppColors.primary : AppColors.lightGray,
                    foregroundColor:
                        isActive ? AppColors.white : AppColors.gray,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    elevation: 2,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.request_quote_outlined, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        AppStrings.bids(context), // ✅
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWebTenderCard(TenderModel tender) {
    final bidsCount = _bidsCounts[tender.id] ?? 0;
    final isActive = tender.isActive;
    final isPaymentPending = tender.isPaymentPending;
    final isPaymentRejected = tender.isPaymentRejected;
    final isUnderReview = tender.isUnderReview;
    final isPaymentConfirmed = tender.isPaymentConfirmed;
    final isReadyForExecution = tender.isReadyForExecution;
    final isInProgress = tender.isInProgress;
    final statusColor = _getStatusColor(tender.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 15,
            spreadRadius: 1,
            offset: const Offset(0, 6),
          ),
        ],
        border: Border.all(
          color: AppColors.lightGray.withValues(alpha: 0.5),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tender.title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.black,
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 12),
                    if (tender.description.isNotEmpty)
                      Text(
                        tender.description,
                        style: const TextStyle(
                          fontSize: 15,
                          color: AppColors.gray,
                          height: 1.5,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Container(
                width: 140,
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryLight],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Text(
                      AppStrings.budget(context), // ✅
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.white.withValues(alpha: 0.9),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${tender.budget.toStringAsFixed(0)} شيكل',
                      style: const TextStyle(
                        fontSize: 18,
                        color: AppColors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 16,
            runSpacing: 12,
            children: [
              if (tender.location.isNotEmpty)
                _buildWebInfoChip(
                  icon: Icons.location_on_outlined,
                  text: tender.location,
                ),
              if (tender.categoryName != null &&
                  tender.categoryName!.isNotEmpty)
                _buildWebInfoChip(
                  icon: Icons.category_outlined,
                  text: tender.categoryName!,
                ),
              _buildWebBidsCountChip(tender.id, bidsCount, isActive),
              _buildTenderInfo(
                Icons.calendar_today_outlined,
                AppStrings.daysLeftFormat(context, tender.daysLeft), // ✅
                AppColors.gray,
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: statusColor.withValues(alpha: 0.2)),
                ),
                child: Text(
                  _getStatusText(
                      tender.status), // ✅ هذه تستخدم النصوص العربية مباشرة
                  style: TextStyle(
                    fontSize: 14,
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (isPaymentConfirmed || isReadyForExecution) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border:
                    Border.all(color: AppColors.success.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_outlined,
                      color: AppColors.success, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isPaymentConfirmed
                              ? AppStrings.paymentConfirmedAdmin(context)
                              : AppStrings.readyForExecution(context), // ✅
                          style: const TextStyle(
                            color: AppColors.success,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isPaymentConfirmed
                              ? AppStrings.paymentConfirmedAdminDesc(context)
                              : AppStrings.readyForExecutionDesc(context), // ✅
                          style: const TextStyle(
                            color: AppColors.gray,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (isInProgress) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.info.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border:
                    Border.all(color: AppColors.info.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.timer_outlined,
                      color: AppColors.info, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.inProgressTitle(context), // ✅
                          style: const TextStyle(
                            color: AppColors.info,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AppStrings.inProgressDesc(context), // ✅
                          style: const TextStyle(
                            color: AppColors.gray,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (isPaymentPending || isPaymentRejected || isUnderReview) ...[
            const SizedBox(height: 16),
            _buildPaymentProofButton(tender),
          ],
          if (isInProgress) ...[
            const SizedBox(height: 16),
            _buildCloseTenderButton(tender),
          ],
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: OutlinedButton.icon(
                  onPressed: () => _navigateToTenderDetails(tender.id),
                  icon: const Icon(Icons.visibility_outlined),
                  label: Text(
                    AppStrings.tenderDetails(context), // ✅
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  style: OutlinedButton.styleFrom(
                    side:
                        const BorderSide(color: AppColors.primary, width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 3,
                child: ElevatedButton.icon(
                  onPressed:
                      isActive ? () => _navigateToTenderBids(tender.id) : null,
                  icon: const Icon(Icons.request_quote_outlined),
                  label: Text(
                    isActive
                        ? '${AppStrings.viewBids(context)} ($bidsCount)'
                        : AppStrings.inactive(context), // ✅
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isActive ? AppColors.primary : AppColors.lightGray,
                    foregroundColor:
                        isActive ? AppColors.white : AppColors.gray,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentProofButton(TenderModel tender) {
    final isPaymentRejected = tender.isPaymentRejected;
    final isUnderReview = tender.isUnderReview;

    Color buttonColor;
    String buttonText;

    if (isPaymentRejected) {
      buttonColor = AppColors.error;
      buttonText = AppStrings.uploadReceiptAgain(context); // ✅
    } else if (isUnderReview) {
      buttonColor = AppColors.info;
      buttonText = AppStrings.reviewingReceipt(context); // ✅
    } else {
      buttonColor = AppColors.warning;
      buttonText = AppStrings.uploadReceipt(context); // ✅
    }

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: isUnderReview
            ? null
            : () => _navigateToPaymentProofUpload(tender.id),
        icon: const Icon(
          Icons.receipt_outlined,
          color: AppColors.white,
        ),
        label: Text(
          buttonText,
          style: const TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: buttonColor,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 3,
          disabledBackgroundColor: buttonColor.withValues(alpha: 0.6),
        ),
      ),
    );
  }

  Widget _buildCloseTenderButton(TenderModel tender) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () => _navigateToCloseTender(tender.id),
        icon: const Icon(
          Icons.task_alt_outlined,
          color: AppColors.white,
        ),
        label: Text(
          AppStrings.closeTender(context), // ✅
          style: const TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.success,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 3,
        ),
      ),
    );
  }

  Widget _buildTenderInfo(IconData icon, String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: color),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(
            fontSize: 14,
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildWebInfoChip({required IconData icon, required String text}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.black,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBidsCountInfo(int tenderId, int bidsCount, bool isActive) {
    String displayText;
    Color color;
    bool showLoading = false;

    if (_isLoadingBidsCount && !_bidsCounts.containsKey(tenderId)) {
      displayText = '...';
      color = AppColors.gray;
      showLoading = true;
    } else {
      displayText = AppStrings.bidsCountFormat(context, bidsCount); // ✅
      color = isActive && bidsCount > 0 ? AppColors.primary : AppColors.gray;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.request_quote_outlined,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            displayText,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (showLoading)
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: SizedBox(
                width: 12,
                height: 12,
                child: CircularProgressIndicator(
                  strokeWidth: 1,
                  color: color,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildWebBidsCountChip(int tenderId, int bidsCount, bool isActive) {
    String displayText;
    Color color;
    bool showLoading = false;

    if (_isLoadingBidsCount && !_bidsCounts.containsKey(tenderId)) {
      displayText = AppStrings.loading(context); // ✅
      color = AppColors.gray;
      showLoading = true;
    } else {
      displayText = AppStrings.bidsCountFormat(context, bidsCount); // ✅
      color = isActive && bidsCount > 0 ? AppColors.secondary : AppColors.gray;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.request_quote_outlined, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            displayText,
            style: TextStyle(
              fontSize: 14,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (showLoading)
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: SizedBox(
                width: 12,
                height: 12,
                child: CircularProgressIndicator(
                  strokeWidth: 1,
                  color: color,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRecentBidsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppStrings.recentBids(context), // ✅
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: AppColors.black,
                letterSpacing: -0.5,
              ),
            ),
            TextButton(
              onPressed: _navigateToBids,
              style: TextButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppStrings.viewAll(context), // ✅
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.arrow_back_ios_new,
                      size: 14, color: AppColors.primary),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final screenSize = _getScreenSize(context);

            if (screenSize == ScreenSize.large) {
              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children:
                    _recentBids.map((bid) => _buildWebBidCard(bid)).toList(),
              );
            } else {
              return Column(
                children:
                    _recentBids.map((bid) => _buildMobileBidCard(bid)).toList(),
              );
            }
          },
        ),
      ],
    );
  }

  Widget _buildMobileBidCard(BidModel bid) {
    return GestureDetector(
      onTap: () => _navigateToBidDetails(bid.id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: AppColors.lightGray.withValues(alpha: 0.5),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: _getBidStatusColor(bid.status).withValues(alpha: 0.08),
                shape: BoxShape.circle,
                border: Border.all(
                  color: _getBidStatusColor(bid.status).withValues(alpha: 0.2),
                  width: 1.5,
                ),
              ),
              child: Icon(
                _getBidStatusIcon(bid.status),
                color: _getBidStatusColor(bid.status),
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    bid.tender?.title ?? AppStrings.unknownTender(context), // ✅
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.black,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.person_outline,
                          size: 15, color: AppColors.gray),
                      const SizedBox(width: 4),
                      Text(
                        bid.user?.name ??
                            AppStrings.unknownProvider(context), // ✅
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.gray,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Icon(Icons.attach_money_outlined,
                          size: 15, color: AppColors.gray),
                      const SizedBox(width: 4),
                      Text(
                        '${bid.financialAmount.toStringAsFixed(0)} شيكل',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.gray,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: _getBidStatusColor(bid.status).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _getBidStatusColor(bid.status).withValues(alpha: 0.2),
                ),
              ),
              child: Text(
                _getBidStatusText(
                    bid.status), // ✅ هذه تستخدم النصوص العربية مباشرة
                style: TextStyle(
                  fontSize: 12,
                  color: _getBidStatusColor(bid.status),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWebBidCard(BidModel bid) {
    final statusColor = _getBidStatusColor(bid.status);

    return Container(
      width: 320,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: AppColors.lightGray.withValues(alpha: 0.5),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: statusColor.withValues(alpha: 0.2),
                    width: 2,
                  ),
                ),
                child: Icon(
                  _getBidStatusIcon(bid.status),
                  color: statusColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bid.tender?.title ??
                          AppStrings.unknownTender(context), // ✅
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.black,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 16,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.person_outline,
                                size: 16, color: AppColors.gray),
                            const SizedBox(width: 4),
                            Text(
                              bid.user?.name ??
                                  AppStrings.unknownProvider(context), // ✅
                              style: const TextStyle(
                                fontSize: 15,
                                color: AppColors.gray,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.attach_money_outlined,
                                size: 16, color: AppColors.gray),
                            const SizedBox(width: 4),
                            Text(
                              '${bid.financialAmount.toStringAsFixed(0)} شيكل',
                              style: const TextStyle(
                                fontSize: 15,
                                color: AppColors.gray,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: statusColor.withValues(alpha: 0.2),
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _getBidStatusText(
                      bid.status), // ✅ هذه تستخدم النصوص العربية مباشرة
                  style: TextStyle(
                    fontSize: 15,
                    color: statusColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  _getBidStatusIcon(bid.status),
                  color: statusColor,
                  size: 18,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => _navigateToBidDetails(bid.id),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              AppStrings.viewDetails(context), // ✅
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case TenderModel.paymentPending:
      case TenderModel.paymentRejected:
        return AppColors.warning;
      case TenderModel.underReview:
        return AppColors.info;
      case TenderModel.paymentConfirmed:
      case TenderModel.readyForExecution:
        return Colors.orange;
      case TenderModel.open:
        return AppColors.success;
      case TenderModel.draft:
        return AppColors.gray;
      case TenderModel.inProgress:
        return AppColors.info;
      case TenderModel.completed:
      case TenderModel.awarded:
        return AppColors.success;
      case TenderModel.closed:
      case TenderModel.cancelled:
        return AppColors.error;
      default:
        return AppColors.gray;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case TenderModel.paymentPending:
        return AppStrings.tenderStatusPaymentPending(context);
      case TenderModel.paymentRejected:
        return AppStrings.tenderStatusPaymentRejected(context);
      case TenderModel.underReview:
        return AppStrings.tenderStatusUnderReview(context);
      case TenderModel.paymentConfirmed:
        return AppStrings.tenderStatusPaymentConfirmed(context);
      case TenderModel.readyForExecution:
        return AppStrings.tenderStatusReadyForExecution(context);
      case TenderModel.open:
        return AppStrings.tenderStatusOpen(context);
      case TenderModel.draft:
        return AppStrings.tenderStatusDraft(context);
      case TenderModel.inProgress:
        return AppStrings.tenderStatusInProgress(context);
      case TenderModel.completed:
        return AppStrings.tenderStatusCompleted(context);
      case TenderModel.awarded:
        return AppStrings.tenderStatusAwarded(context);
      case TenderModel.closed:
        return AppStrings.tenderStatusClosed(context);
      case TenderModel.cancelled:
        return AppStrings.tenderStatusCancelled(context);
      default:
        return status;
    }
  }

  Color _getBidStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
      case 'submitted':
      case 'تحت المراجعة':
        return AppColors.warning;
      case 'accepted':
      case 'approved':
      case 'winner':
      case 'مقبول':
        return AppColors.success;
      case 'rejected':
      case 'declined':
      case 'مرفوض':
        return AppColors.error;
      default:
        return AppColors.gray;
    }
  }

  String _getBidStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
      case 'submitted':
      case 'تحت المراجعة':
        return AppStrings.bidStatusPending(context);
      case 'accepted':
      case 'approved':
      case 'winner':
      case 'مقبول':
        return AppStrings.bidStatusAccepted(context);
      case 'rejected':
      case 'declined':
      case 'مرفوض':
        return AppStrings.bidStatusRejected(context);
      default:
        return status;
    }
  }

  IconData _getBidStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
      case 'submitted':
      case 'تحت المراجعة':
        return Icons.access_time_outlined;
      case 'accepted':
      case 'approved':
      case 'winner':
      case 'مقبول':
        return Icons.check_circle_outlined;
      case 'rejected':
      case 'declined':
      case 'مرفوض':
        return Icons.cancel_outlined;
      default:
        return Icons.help_outline;
    }
  }
}
