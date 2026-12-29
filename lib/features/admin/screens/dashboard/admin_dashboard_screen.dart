import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:tenders_platform/core/constants/strings.dart'; // âœ… ط¥ط¶ط§ظپط©
import 'package:tenders_platform/features/admin/screens/dashboard/widgets/recent_activity_item.dart';
import 'package:tenders_platform/features/admin/screens/dashboard/widgets/stat_card.dart';
import 'package:tenders_platform/shared/widgets/layout/dashboard_page_background.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/utils/storage.dart';
import '../../models/admin_dashboard_model.dart';
import '../../viewmodels/admin_dashboard_viewmodel.dart';
import '../analytics/commission_stats_screen.dart';
import '../contracts/contracts_screen.dart';
import '../financial/financial_overview_screen.dart';
import '../providers/certified_providers_screen.dart';
import '../users/admin_users_screen.dart';
import '../providers/pending_providers_screen.dart';
import '../financial/financial_transactions_screen.dart';
import '../reports/reports_screen.dart';

export 'admin_dashboard_screen.dart' show AdminDashboardScreen;

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late AdminDashboardViewModel _viewModel;
  int _currentIndex = 0;
  DateTime? _lastRefreshTime;

  List<Widget> _buildScreens(BuildContext context) => [
        AdminHomeScreen(onLogout: () => _logout(context)),
        const AdminUsersScreen(),
        const PendingProvidersScreen(),
        const FinancialTransactionsScreen(),
        const ReportsScreen(),
        const ContractsScreen(),
        const CommissionStatsScreen(),
        const FinancialOverviewScreen(),
      ];

  List<BottomNavigationBarItem> _bottomNavItems(BuildContext context) {
    return [
      BottomNavigationBarItem(
        icon: const Icon(Icons.dashboard_outlined),
        activeIcon: const Icon(Icons.dashboard),
        label: AppStrings.home(context),
      ),
      BottomNavigationBarItem(
        icon: const Icon(Icons.people_outline),
        activeIcon: const Icon(Icons.people),
        label: AppStrings.users(context),
      ),
      BottomNavigationBarItem(
        icon: const Icon(Icons.business_outlined),
        activeIcon: const Icon(Icons.business),
        label: AppStrings.providers(context),
      ),
      BottomNavigationBarItem(
        icon: const Icon(Icons.attach_money_outlined),
        activeIcon: const Icon(Icons.attach_money),
        label: AppStrings.financial(context),
      ),
      BottomNavigationBarItem(
        icon: const Icon(Icons.assessment_outlined),
        activeIcon: const Icon(Icons.assessment),
        label: AppStrings.reports(context),
      ),
    ];
  }

  @override
  void initState() {
    super.initState();
    _viewModel = AdminDashboardViewModel();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    await _viewModel.loadDashboardStats();
    _lastRefreshTime = DateTime.now();
  }

  Future<void> _refreshData() async {
    await _viewModel.loadDashboardStats();
    _lastRefreshTime = DateTime.now();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppStrings.dataUpdated(context)), // âœ…
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: Scaffold(
        backgroundColor: Colors.transparent, // âœ… ط¥ط¶ط§ظپط© ظ‡ط°ط§ ط§ظ„ط³ط·ط±
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.adminDashboard(context), // âœ…
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (_lastRefreshTime != null)
                Text(
                  '${AppStrings.lastUpdate(context)}: ${_lastRefreshTime!.toString().substring(11, 16)}', // âœ…
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
            ],
          ),
          backgroundColor: AppColors.primaryDark,
          elevation: 4,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _refreshData,
              tooltip: AppStrings.refreshData(context), // âœ…
              color: Colors.white,
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () => _logout(context),
              tooltip: AppStrings.logout(context), // âœ…
              color: Colors.white,
            ),
            PopupMenuButton<String>(
              iconColor: Colors.white,
              onSelected: (value) {
                _handleMenuAction(context, value);
              },
              itemBuilder: (BuildContext context) {
                return [
                  PopupMenuItem(
                    value: 'contracts',
                    child: Row(
                      children: [
                        const Icon(Icons.contrast, size: 20),
                        const SizedBox(width: 8),
                        Text(AppStrings.contracts(context)), // âœ…
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'commission',
                    child: Row(
                      children: [
                        const Icon(Icons.bar_chart, size: 20),
                        const SizedBox(width: 8),
                        Text(AppStrings.commissionStats(context)), // âœ…
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'financial_overview',
                    child: Row(
                      children: [
                        const Icon(Icons.money, size: 20),
                        const SizedBox(width: 8),
                        Text(AppStrings.financialOverview(context)), // âœ…
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'certified_providers',
                    child: Row(
                      children: [
                        const Icon(Icons.verified, size: 20),
                        const SizedBox(width: 8),
                        Text(AppStrings.certifiedProviders(context)), // âœ…
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  PopupMenuItem(
                    value: 'logout',
                    child: Row(
                      children: [
                        const Icon(Icons.logout, size: 20, color: Colors.red),
                        const SizedBox(width: 8),
                        Text(AppStrings.logout(context),
                            style: const TextStyle(color: Colors.red)), // âœ…
                      ],
                    ),
                  ),
                ];
              },
            )
          ],
        ),
        body: _buildScreens(context)[_currentIndex],
        bottomNavigationBar: _buildBottomNavigationBar(),
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: _bottomNavItems(context),
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.lightGray,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
        type: BottomNavigationBarType.fixed,
        showUnselectedLabels: true,
        backgroundColor: AppColors.white,
        elevation: 8,
      ),
    );
  }

  void _handleMenuAction(BuildContext context, String value) {
    switch (value) {
      case 'contracts':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ContractsScreen()),
        );
        break;
      case 'commission':
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => const CommissionStatsScreen()),
        );
        break;
      case 'financial_overview':
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => const FinancialOverviewScreen()),
        );
        break;
      case 'certified_providers':
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => const CertifiedProvidersScreen()),
        );
        break;
      case 'logout':
        _logout(context);
        break;
    }
  }

  void _logout(BuildContext parentContext) {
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

              _viewModel.logout();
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

class AdminHomeScreen extends StatelessWidget {
  final VoidCallback? onLogout;

  const AdminHomeScreen({super.key, this.onLogout});

  // ط¯ط§ظ„ط© ط¹ط±ط¶ طھظپط§طµظٹظ„ ط§ظ„ظ†ط´ط§ط· - ظ…ط¹ ط¥ط¶ط§ظپط© context ظƒظ…ط¹ط§ظ…ظ„
  void _showActivityDetails(
      BuildContext context, Map<String, dynamic> activity) {
    final type = activity['type'] ?? 'system';
    final fullData = Map<String, dynamic>.from(activity['fullData'] ?? {});

    // === طھط¹ط±ظٹظپ ط§ظ„ط¯ظˆط§ظ„ ط§ظ„ظ…ط³ط§ط¹ط¯ط© ظ…ط¹ طھظ…ط±ظٹط± context ===

    // ط¯ط§ظ„ط© ط¨ظ†ط§ط، ط¨ط·ط§ظ‚ط© طھظپطµظٹظ„ (طھط£ط®ط° context ظƒظ…ط¹ط§ظ…ظ„)
    Widget buildDetailCard({
      required IconData icon,
      required String title,
      required String value,
      required Color color,
      required BuildContext context,
    }) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[100]!),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              // ط§ظ„طµظپ ط§ظ„ط¹ظ„ظˆظٹ: ط§ظ„ط£ظٹظ‚ظˆظ†ط© ظˆط§ظ„ط¹ظ†ظˆط§ظ†
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // ط§ظ„ط£ظٹظ‚ظˆظ†ط©
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      icon,
                      size: 16,
                      color: color,
                    ),
                  ),
                  const SizedBox(width: 8),

                  // ط§ظ„ط¹ظ†ظˆط§ظ†
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // ط§ظ„ظ‚ظٹظ…ط© (ط³ط·ط± ظ…ظ†ظپطµظ„)
              Text(
                value,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      );
    }

    // ط¯ط§ظ„ط© ط§ظ„ط­طµظˆظ„ ط¹ظ„ظ‰ ط§ظ„طھطµظ…ظٹظ… - طھط£ط®ط° context ظƒظ…ط¹ط§ظ…ظ„
    Map<String, dynamic> getActivityStyle(String type, BuildContext context) {
      switch (type) {
        case 'user':
          return {
            'icon': Icons.person,
            'color': const Color(0xFF4361EE),
            'name': AppStrings.user(context), // âœ…
          };
        case 'tender':
          return {
            'icon': Icons.gavel,
            'color': const Color(0xFF2E7D32),
            'name': AppStrings.tender(context), // âœ…
          };
        case 'bid':
          return {
            'icon': Icons.attach_money,
            'color': const Color(0xFFF9A826),
            'name': AppStrings.bid(context), // âœ…
          };
        case 'financial':
          return {
            'icon': Icons.payment,
            'color': AppColors.primary,
            'name': AppStrings.transaction(context), // âœ…
          };
        case 'provider':
          return {
            'icon': Icons.business,
            'color': const Color(0xFF00BFA5),
            'name': AppStrings.provider(context), // âœ…
          };
        default:
          return {
            'icon': Icons.notifications,
            'color': const Color(0xFF757575),
            'name': AppStrings.activity(context), // âœ…
          };
      }
    }

    // ط¯ط§ظ„ط© طھظ†ط³ظٹظ‚ ط§ظ„طھط§ط±ظٹط® - ظ„ط§ طھط­طھط§ط¬ context
    String formatDate(String dateString) {
      try {
        DateTime date = DateTime.parse(dateString);
        return '${date.day}/${date.month}/${date.year}';
      } catch (e) {
        return dateString;
      }
    }

    // ط¯ط§ظ„ط© ظ„ظˆظ† ط§ظ„ط­ط§ظ„ط© - ظ„ط§ طھط­طھط§ط¬ context
    Color getStatusColor(String status) {
      String statusLower = status.toLowerCase();
      if (statusLower.contains('active') ||
          statusLower.contains('completed') ||
          statusLower.contains('approved')) {
        return Colors.green;
      } else if (statusLower.contains('pending') ||
          statusLower.contains('waiting')) {
        return Colors.orange;
      } else if (statusLower.contains('rejected') ||
          statusLower.contains('cancelled')) {
        return Colors.red;
      } else {
        return Colors.grey;
      }
    }

    // ط¯ط§ظ„ط© ط§ط³ظ… ط§ظ„ظ†ظˆط¹ - طھط£ط®ط° context ظƒظ…ط¹ط§ظ…ظ„
    String getActivityTypeName(String type, BuildContext context) {
      switch (type) {
        case 'user':
          return AppStrings.user(context); // âœ…
        case 'tender':
          return AppStrings.tender(context); // âœ…
        case 'bid':
          return AppStrings.bid(context); // âœ…
        case 'financial':
          return AppStrings.transaction(context); // âœ…
        case 'provider':
          return AppStrings.provider(context); // âœ…
        default:
          return AppStrings.activity(context); // âœ…
      }
    }

    // ط¯ط§ظ„ط© ط¨ظ†ط§ط، ط¨ط·ط§ظ‚ط§طھ ط§ظ„طھظپط§طµظٹظ„ - طھط£ط®ط° context ظƒظ…ط¹ط§ظ…ظ„
    List<Widget> buildDetailCards(String type, Map<String, dynamic> data,
        Color primaryColor, BuildContext context) {
      List<Widget> cards = [];

      // ط§ظ„ط®ط§ظ†ط© 1: ط§ظ„ظ†ظˆط¹
      cards.add(buildDetailCard(
        icon: Icons.category,
        title: AppStrings.type(context), // âœ…
        value: getActivityTypeName(type, context),
        color: primaryColor,
        context: context,
      ));

      // ط§ظ„ط®ط§ظ†ط© 2: ط§ظ„ظ…ط¹ط±ظپ
      if (data['id'] != null) {
        cards.add(buildDetailCard(
          icon: Icons.tag,
          title: AppStrings.id(context), // âœ…
          value: '#${data['id']}',
          color: const Color(0xFF0F5392),
          context: context,
        ));
      }

      // ط§ظ„ط®ط§ظ†ط© 3: ط§ظ„طھط§ط±ظٹط®
      if (data['created_at'] != null) {
        cards.add(buildDetailCard(
          icon: Icons.date_range,
          title: AppStrings.date(context), // âœ…
          value: formatDate(data['created_at']),
          color: const Color(0xFF6A1B9A),
          context: context,
        ));
      }

      // ط§ظ„ط®ط§ظ†ط© 4: ط§ظ„ط­ط§ظ„ط©
      if (data['status'] != null) {
        cards.add(buildDetailCard(
          icon: Icons.circle,
          title: AppStrings.status(context), // âœ…
          value: data['status'],
          color: getStatusColor(data['status']),
          context: context,
        ));
      }

      // ط­ط³ط¨ ط§ظ„ظ†ظˆط¹
      if (type == 'user' && data['email'] != null) {
        cards.add(buildDetailCard(
          icon: Icons.email,
          title: AppStrings.email(context), // âœ…
          value: data['email'],
          color: const Color(0xFF00796B),
          context: context,
        ));
      }

      if (type == 'tender' && data['budget'] != null) {
        cards.add(buildDetailCard(
          icon: Icons.attach_money,
          title: AppStrings.budget(context), // âœ…
          value: '${data['budget']} شيكل',
          color: Colors.green,
          context: context,
        ));
      }

      if ((type == 'bid' || type == 'financial') && data['amount'] != null) {
        cards.add(buildDetailCard(
          icon: Icons.money,
          title: AppStrings.amount(context), // âœ…
          value: '${data['amount']} شيكل',
          color: Colors.green,
          context: context,
        ));
      }

      return cards;
    }

    // ط¯ط§ظ„ط© ط§ظ„طھط­ظ‚ظ‚ ظ…ظ† ظˆط¬ظˆط¯ ظ…ط¹ظ„ظˆظ…ط§طھ ط¥ط¶ط§ظپظٹط© - ظ„ط§ طھط­طھط§ط¬ context
    bool hasAdditionalInfo(Map<String, dynamic> data) {
      return data['notes'] != null ||
          data['reason'] != null ||
          data['phone'] != null;
    }

    // ط¯ط§ظ„ط© ط¨ظ†ط§ط، ظ…ط¹ظ„ظˆظ…ط§طھ ط¥ط¶ط§ظپظٹط© - طھط£ط®ط° context ظƒظ…ط¹ط§ظ…ظ„
    List<Widget> buildAdditionalInfo(
        String type, Map<String, dynamic> data, BuildContext context) {
      List<Widget> widgets = [];

      if (data['notes'] != null) {
        widgets.add(Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.sticky_note_2, size: 16, color: Colors.amber[700]),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${AppStrings.notes(context)}: ${data['notes']}', // âœ…
                  style: TextStyle(color: Colors.amber[800]),
                ),
              ),
            ],
          ),
        ));
      }

      if (data['reason'] != null) {
        widgets.add(Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.receipt, size: 16, color: Colors.amber[700]),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${AppStrings.reason(context)}: ${data['reason']}', // âœ…
                  style: TextStyle(color: Colors.amber[800]),
                ),
              ),
            ],
          ),
        ));
      }

      if (type == 'user' && data['phone'] != null) {
        widgets.add(Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Icon(Icons.phone, size: 16, color: Colors.amber[700]),
              const SizedBox(width: 8),
              Text(
                '${AppStrings.phone(context)}: ${data['phone']}', // âœ…
                style: TextStyle(color: Colors.amber[800]),
              ),
            ],
          ),
        ));
      }

      return widgets;
    }

    // === طھظ†ظپظٹط° ط§ظ„ط¨ظˆطھظˆظ… ط´ظٹطھ ===

    Map<String, dynamic> styleInfo = getActivityStyle(type, context);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      isScrollControlled: true,
      builder: (context) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.75,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // === ط±ط£ط³ ط£ظ†ظٹظ‚ ===
              Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 25, horizontal: 25),
                decoration: BoxDecoration(
                  color: styleInfo['color'],
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(25),
                    topRight: Radius.circular(25),
                  ),
                ),
                child: Row(
                  children: [
                    // ط£ظٹظ‚ظˆظ†ط© ط¯ط§ط¦ط±ظٹط© ط¨ظٹط¶ط§ط،
                    Container(
                      width: 60,
                      height: 60,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        styleInfo['icon'],
                        color: styleInfo['color'],
                        size: 28,
                      ),
                    ),

                    const SizedBox(width: 16),

                    // ط§ظ„ظ…ط¹ظ„ظˆظ…ط§طھ ط§ظ„ط£ط³ط§ط³ظٹط©
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            activity['title'] ??
                                AppStrings.newActivity(context), // âœ…
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(
                                Icons.access_time_filled,
                                size: 16,
                                color: Colors.white70,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                activity['time'] ??
                                    AppStrings.now(context), // âœ…
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // ط²ط± ط§ظ„ط¥ط؛ظ„ط§ظ‚ ط§ظ„ط£ظ†ظٹظ‚
                    CircleAvatar(
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                      radius: 20,
                      child: IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 20,
                        ),
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ),

              // === ظ…ط­طھظˆظ‰ ط§ظ„ط¨ط·ط§ظ‚ط© ===
              Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // === ط¨ط·ط§ظ‚ط© ط§ظ„ظˆطµظپ ===
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.description,
                                  color: styleInfo['color'],
                                  size: 22,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  AppStrings.description(context), // âœ…
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: styleInfo['color'],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              activity['description'] ??
                                  AppStrings.noDetailedDescription(
                                      context), // âœ…
                              style: const TextStyle(
                                fontSize: 15,
                                height: 1.6,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    // === ط¹ظ†ظˆط§ظ† ط§ظ„ظ‚ط³ظ… ===
                    Row(
                      children: [
                        Container(
                          width: 4,
                          height: 24,
                          decoration: BoxDecoration(
                            color: styleInfo['color'],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          AppStrings.activityDetails(context), // âœ…
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // === ط´ط¨ظƒط© ط§ظ„طھظپط§طµظٹظ„ ===
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.8,
                      children: buildDetailCards(
                          type, fullData, styleInfo['color'], context),
                    ),

                    // === ظ‚ط³ظ… ط§ظ„ظ…ط¹ظ„ظˆظ…ط§طھ ط§ظ„ط¥ط¶ط§ظپظٹط© ===
                    if (hasAdditionalInfo(fullData)) ...[
                      const SizedBox(height: 30),

                      // ط¹ظ†ظˆط§ظ† ط§ظ„ظ‚ط³ظ…
                      Row(
                        children: [
                          Container(
                            width: 4,
                            height: 24,
                            decoration: BoxDecoration(
                              color: Colors.amber[600]!,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            AppStrings.additionalInfo(context), // âœ…
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // ط§ظ„ط¨ط·ط§ظ‚ط© ط§ظ„ط°ظ‡ط¨ظٹط©
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.amber[50]!,
                              Colors.amber[100]!,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.amber[200]!),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.info,
                                    color: Colors.amber[800],
                                    size: 22,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    AppStrings.extraDetails(context), // âœ…
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.amber[800],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              ...buildAdditionalInfo(type, fullData, context),
                            ],
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 30),

                    // === طھط°ظٹظٹظ„ ط£ظ†ظٹظ‚ ===
                    Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 16, horizontal: 20),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: styleInfo['color'],
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            AppStrings.allDetailsDisplayed(context), // âœ…
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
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

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    String? subtitle,
    Color color = Colors.black87,
    VoidCallback? onTap,
    String? badge,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                    ),
                ],
              ),
            ),
            if (badge != null)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  badge,
                  style: const TextStyle(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 12),
                ),
              )
            else
              Text(
                value,
                style: TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 15, color: color),
              ),
          ],
        ),
      ),
    );
  }

  // ط¯ط§ظ„ط© ط¨ظ†ط§ط، ظ…ط¹ظ„ظˆظ…ط§طھ ط¥ط¶ط§ظپظٹط© - ظ…ط¹ ط¥ط¶ط§ظپط© context ظƒظ…ط¹ط§ظ…ظ„

  @override
  @override
  Widget build(BuildContext context) {
    // âœ… ظ†ط¶ظٹظپ Builder ظ‡ظ†ط§
    return Builder(
      builder: (context) {
        return Consumer<AdminDashboardViewModel>(
          builder: (context, viewModel, child) {
            final stats = viewModel.dashboardStats;
            return Scaffold(
              body: DashboardPageBackground(
                maxWidth: 1200,
                child: _buildBody(context, viewModel, stats),
              ),
              floatingActionButton: viewModel.isLoading
                  ? null
                  : FloatingActionButton(
                      onPressed: () => viewModel.loadDashboardStats(),
                      backgroundColor: AppColors.primaryDark,
                      tooltip: AppStrings.refreshData(context),
                      child: const Icon(Icons.refresh, color: AppColors.white),
                    ),
            );
          },
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    AdminDashboardViewModel viewModel,
    AdminDashboardStats? stats,
  ) {
    if (viewModel.isLoading) {
      return _buildLoadingState(context);
    }
    if (viewModel.errorMessage != null) {
      return _buildErrorState(context, viewModel);
    }
    if (stats == null) {
      return _buildEmptyState(context, viewModel);
    }
    return RefreshIndicator(
      onRefresh: () async => await viewModel.loadDashboardStats(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWelcomeCard(context),
            const SizedBox(height: 20),
            _buildMainStatsSection(context, stats),
            const SizedBox(height: 20),
            _buildFinancialInfoCard(context, stats),
            const SizedBox(height: 20),
            _buildRecentActivitiesSection(context, viewModel),
            const SizedBox(height: 20),
            _buildQuickActionsSection(context),
            const SizedBox(height: 20),
            _buildAdditionalStatsCard(context, stats),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: AppColors.primary),
          const SizedBox(height: 20),
          Text(AppStrings.loadingData(context),
              style: const TextStyle(fontSize: 16)), // âœ…
          const SizedBox(height: 10),
          Text(
            '${AppStrings.lastUpdate(context)}: ${DateTime.now().toString().substring(11, 16)}', // âœ…
            style: const TextStyle(color: AppColors.lightGray),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(
    BuildContext context,
    AdminDashboardViewModel viewModel,
  ) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline,
              size: 80, color: AppColors.error.withValues(alpha: 0.7)),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              viewModel.errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: AppColors.error),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => viewModel.loadDashboardStats(),
            icon: const Icon(Icons.refresh),
            label: Text(AppStrings.retry(context)), // âœ…
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryDark,
              foregroundColor: AppColors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    AdminDashboardViewModel viewModel,
  ) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.data_exploration,
              size: 80, color: AppColors.lightGray),
          const SizedBox(height: 20),
          Text(AppStrings.noDataAvailable(context),
              style: const TextStyle(fontSize: 18)), // âœ…
          const SizedBox(height: 10),
          Text(AppStrings.noDataInSystem(context),
              style: const TextStyle(color: AppColors.lightGray)), // âœ…
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => viewModel.loadDashboardStats(),
            icon: const Icon(Icons.refresh),
            label: Text(AppStrings.loadData(context)), // âœ…
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryDark,
              foregroundColor: AppColors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeCard(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Container(
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(15),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.white.withValues(alpha: 0.2),
                  child: const Icon(Icons.admin_panel_settings,
                      color: AppColors.white),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.welcomeAdmin(context), // âœ…
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.white,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${AppStrings.lastLogin(context)}: ${DateTime.now().toString().substring(0, 16)}', // âœ…
                        style: const TextStyle(color: AppColors.white),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Text(
              AppStrings.adminPermissions(context), // âœ…
              style: const TextStyle(color: AppColors.white, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainStatsSection(
    BuildContext context,
    AdminDashboardStats stats,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.analytics, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(
              AppStrings.mainStatistics(context), // âœ…
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 15),
        LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;
            int crossAxisCount;
            double childAspectRatio;
            if (screenWidth < 500) {
              crossAxisCount = 2;
              childAspectRatio = 0.95;
            } else if (screenWidth < 800) {
              crossAxisCount = 2;
              childAspectRatio = 1.05;
            } else if (screenWidth < 1100) {
              crossAxisCount = 3;
              childAspectRatio = 1.15;
            } else {
              crossAxisCount = 4;
              childAspectRatio = 1.25;
            }
            return GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: childAspectRatio,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              children: [
                StatCard(
                  title: AppStrings.users(context), // âœ…
                  value: stats.totalUsers.toString(),
                  icon: Icons.people,
                  color: AppColors.info,
                  subtitle: AppStrings.totalUsersSubtitle(context), // âœ…
                ),
                StatCard(
                  title: AppStrings.serviceSeekers(context), // âœ…
                  value: stats.totalCompanies.toString(),
                  icon: Icons.business,
                  color: AppColors.success,
                  subtitle: AppStrings.serviceSeekersSubtitle(context), // âœ…
                ),
                StatCard(
                  title: AppStrings.providers(context), // âœ…
                  value: stats.totalProviders.toString(),
                  icon: Icons.handyman,
                  color: AppColors.warning,
                  subtitle: AppStrings.serviceProvidersSubtitle(context), // âœ…
                  badge: stats.pendingProviders > 0
                      ? '${stats.pendingProviders}'
                      : null,
                ),
                StatCard(
                  title: AppStrings.tenders(context), // âœ…
                  value: stats.totalTenders.toString(),
                  icon: Icons.gavel,
                  color: AppColors.primary,
                  subtitle: AppStrings.totalTendersSubtitle(context), // âœ…
                ),
                StatCard(
                  title: AppStrings.openTenders(context), // âœ…
                  value: stats.openTenders.toString(),
                  icon: Icons.play_arrow,
                  color: AppColors.tenderOpen,
                  subtitle: AppStrings.openTendersSubtitle(context), // âœ…
                ),
                StatCard(
                  title: AppStrings.awardedTenders(context), // âœ…
                  value: stats.awardedTenders.toString(),
                  icon: Icons.emoji_events,
                  color: AppColors.warning,
                  subtitle: AppStrings.awardedTendersSubtitle(context), // âœ…
                ),
                StatCard(
                  title: AppStrings.bids(context), // âœ…
                  value: stats.totalBids.toString(),
                  icon: Icons.attach_money,
                  color: AppColors.primaryLight,
                  subtitle: AppStrings.totalBidsSubtitle(context), // âœ…
                ),
                StatCard(
                  title: AppStrings.transactions(context), // âœ…
                  value: stats.totalFinancial.toString(),
                  icon: Icons.payment,
                  color: AppColors.error,
                  subtitle:
                      AppStrings.financialTransactionsSubtitle(context), // âœ…
                  badge: stats.pendingFinancial > 0
                      ? '${stats.pendingFinancial}'
                      : null,
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildFinancialInfoCard(
    BuildContext context,
    AdminDashboardStats stats,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.lightGray),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.monetization_on, color: AppColors.success),
                const SizedBox(width: 8),
                Text(
                  AppStrings.financialInfo(context), // âœ…
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildFinancialItem(
                  title: AppStrings.platformRevenue(context), // âœ…
                  value: '${stats.platformRevenue.toStringAsFixed(2)} شيكل',
                  icon: Icons.bar_chart,
                  color: AppColors.success,
                ),
                _buildFinancialItem(
                  title: AppStrings.pendingTransactions(context), // âœ…
                  value: '${stats.pendingFinancial}',
                  icon: Icons.pending,
                  color: AppColors.warning,
                ),
                _buildFinancialItem(
                  title: AppStrings.totalTransactions(context), // âœ…
                  value: '${stats.totalFinancial}',
                  icon: Icons.check_circle,
                  color: AppColors.info,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFinancialItem({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: const TextStyle(fontSize: 12, color: AppColors.lightGray),
        ),
      ],
    );
  }

  Widget _buildRecentActivitiesSection(
    BuildContext context,
    AdminDashboardViewModel viewModel,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.history, color: AppColors.info),
            const SizedBox(width: 8),
            Text(
              AppStrings.recentActivities(context), // âœ…
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 2,
          child: Container(
            constraints: const BoxConstraints(maxHeight: 300),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const ClampingScrollPhysics(),
              primary: false,
              itemCount: viewModel.recentActivities.length,
              separatorBuilder: (context, index) =>
                  const Divider(height: 1, color: AppColors.lightGray),
              itemBuilder: (context, index) {
                final activity = viewModel.recentActivities[index];
                return RecentActivityItem(
                  title: activity['title'],
                  description: activity['description'],
                  time: activity['time'],
                  type: activity['type'],
                  onTap: () => _showActivityDetails(context, activity),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.bolt, color: AppColors.warning),
            const SizedBox(width: 8),
            Text(
              AppStrings.quickActions(context), // âœ…
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _buildActionChip(
              icon: Icons.people,
              label: AppStrings.users(context), // âœ…
              color: AppColors.info,
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const AdminUsersScreen())),
            ),
            _buildActionChip(
              icon: Icons.verified_user,
              label: AppStrings.reviewProviders(context), // âœ…
              color: AppColors.warning,
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const PendingProvidersScreen())),
            ),
            _buildActionChip(
              icon: Icons.payment,
              label: AppStrings.transactions(context), // âœ…
              color: AppColors.error,
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>
                          const FinancialTransactionsScreen())),
            ),
            _buildActionChip(
              icon: Icons.assessment,
              label: AppStrings.reports(context), // âœ…
              color: AppColors.primary,
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const ReportsScreen())),
            ),
            _buildActionChip(
              icon: Icons.contrast,
              label: AppStrings.contracts(context), // âœ…
              color: AppColors.success,
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const ContractsScreen())),
            ),
            _buildActionChip(
              icon: Icons.verified,
              label: AppStrings.certifiedProviders(context), // ✅
              color: AppColors.success,
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const CertifiedProvidersScreen())),
            ),
            _buildActionChip(
              icon: Icons.bar_chart,
              label: AppStrings.commission(context), // âœ…
              color: AppColors.tenderInProgress,
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const CommissionStatsScreen())),
            ),
            _buildActionChip(
              icon: Icons.money,
              label: AppStrings.financialOverview(context), // ✅
              color: AppColors.info,
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const FinancialOverviewScreen())),
            ),
            if (onLogout != null)
              _buildActionChip(
                icon: Icons.logout,
                label: AppStrings.logout(context), // ✅
                color: Colors.red,
                onTap: onLogout!,
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionChip({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdditionalStatsCard(
    BuildContext context,
    AdminDashboardStats stats,
  ) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.info, color: AppColors.lightGray),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    AppStrings.extraDetails(context), // ✅
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              icon: Icons.admin_panel_settings,
              label: '${AppStrings.admins(context)}:', // âœ…
              value: '${stats.totalAdmins}',
              color: AppColors.primary,
            ),
            _buildInfoRow(
              icon: Icons.check_circle,
              label: '${AppStrings.certifiedProviders(context)}:', // âœ…
              value: '${stats.certifiedProviders}',
              color: stats.certifiedProviders > 0
                  ? AppColors.success
                  : AppColors.lightGray,
              badge: stats.certifiedProviders == 0
                  ? AppStrings.none(context)
                  : null, // âœ…
            ),
            _buildInfoRow(
              icon: Icons.pending_actions,
              label: '${AppStrings.closedTenders(context)}:', // âœ…
              value: '${stats.closedTenders}',
              subtitle:
                  '${AppStrings.outOfTotal(context)} ${stats.totalTenders} ${AppStrings.tenders(context)}', // âœ…
              color: AppColors.lightGray,
            ),
            _buildInfoRow(
              icon: Icons.attach_money,
              label: '${AppStrings.totalValue(context)}:', // âœ…
              value: _formatRevenue(stats.platformRevenue, context),
              color: AppColors.warning,
            ),
            const SizedBox(height: 8),
            if (stats.totalTenders > 0)
              _buildProgressRow(
                label: AppStrings.tenderSuccessRate(context), // âœ…
                value: (stats.awardedTenders / stats.totalTenders) * 100,
                icon: Icons.emoji_events,
                color: AppColors.success,
              ),
            _buildInfoRow(
              icon: Icons.assessment,
              label: '${AppStrings.bidsPerTender(context)}:', // âœ…
              value: stats.totalTenders > 0
                  ? (stats.totalBids / stats.totalTenders).toStringAsFixed(1)
                  : '0',
              color: AppColors.info,
            ),
            _buildInfoRow(
              icon: Icons.pending,
              label: '${AppStrings.pendingReview(context)}:', // âœ…
              value: '${stats.pendingProviders}',
              color: AppColors.warning,
              badge: stats.pendingProviders > 0
                  ? AppStrings.new_(context)
                  : null, // âœ…
              onTap: stats.pendingProviders > 0
                  ? () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const PendingProvidersScreen()))
                  : null,
            ),
            _buildInfoRow(
              icon: Icons.payment,
              label: '${AppStrings.pendingTransactions(context)}:', // âœ…
              value: '${stats.pendingFinancial}',
              color: Colors.orange,
            ),
            if (_shouldShowDetailedStats(stats)) _buildDetailedStatsCard(stats),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressRow({
    required String label,
    required double value,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${value.toStringAsFixed(1)}%',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        Container(
          height: 4,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            color: Colors.grey[200],
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: value / 100,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                color: color,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildDetailedStatsCard(AdminDashboardStats stats) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(top: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: Colors.grey[200]!),
      ),
    );
  }

  bool _shouldShowDetailedStats(AdminDashboardStats stats) {
    return stats.totalTenders > 3 ||
        stats.totalUsers > 5 ||
        stats.totalBids > 5;
  }

  String _formatRevenue(double revenue, BuildContext context) {
    if (revenue >= 1000000) {
      return '${(revenue / 1000000).toStringAsFixed(1)} ${AppStrings.millionSYP(context)}'; // âœ…
    } else if (revenue >= 1000) {
      return '${(revenue / 1000).toStringAsFixed(1)} ${AppStrings.thousandSYP(context)}'; // âœ…
    }
    return '${revenue.toStringAsFixed(0)} شيكل';
  }
}
