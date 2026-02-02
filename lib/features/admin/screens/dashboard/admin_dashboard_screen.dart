import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:tenders_platform/features/admin/screens/dashboard/widgets/recent_activity_item.dart';
import 'package:tenders_platform/features/admin/screens/dashboard/widgets/stat_card.dart';
import 'package:universal_html/js.dart';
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

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late AdminDashboardViewModel _viewModel;
  int _currentIndex = 0;
  DateTime? _lastRefreshTime;

  final List<Widget> _screens = [
    const AdminHomeScreen(),
    const AdminUsersScreen(),
    const PendingProvidersScreen(),
    const FinancialTransactionsScreen(),
    const ReportsScreen(),
    const ContractsScreen(),
    const CommissionStatsScreen(),
    const FinancialOverviewScreen(),
  ];

  final List<BottomNavigationBarItem> _bottomNavItems = [
    const BottomNavigationBarItem(
      icon: Icon(Icons.dashboard_outlined),
      activeIcon: Icon(Icons.dashboard),
      label: 'الرئيسية',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.people_outline),
      activeIcon: Icon(Icons.people),
      label: 'المستخدمين',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.business_outlined),
      activeIcon: Icon(Icons.business),
      label: 'المزودين',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.attach_money_outlined),
      activeIcon: Icon(Icons.attach_money),
      label: 'المالية',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.assessment_outlined),
      activeIcon: Icon(Icons.assessment),
      label: 'التقارير',
    ),
  ];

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
    ScaffoldMessenger.of(context as BuildContext).showSnackBar(
      const SnackBar(
        content: Text('تم تحديث البيانات'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'لوحة تحكم المسؤول',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (_lastRefreshTime != null)
                Text(
                  'آخر تحديث: ${_lastRefreshTime!.toString().substring(11, 16)}',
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
              tooltip: 'تحديث البيانات',
              color: Colors.white,
            ),
            PopupMenuButton<String>(
              iconColor: Colors.white,
              onSelected: (value) {
                _handleMenuAction(context, value); // تمرير context هنا
              },
              itemBuilder: (BuildContext context) {
                return [
                  const PopupMenuItem(
                    value: 'contracts',
                    child: Row(
                      children: [
                        Icon(Icons.contrast, size: 20),
                        SizedBox(width: 8),
                        Text('العقود'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'commission',
                    child: Row(
                      children: [
                        Icon(Icons.bar_chart, size: 20),
                        SizedBox(width: 8),
                        Text('إحصائيات العمولة'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'financial_overview',
                    child: Row(
                      children: [
                        Icon(Icons.money, size: 20),
                        SizedBox(width: 8),
                        Text('نظرة مالية شاملة'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'certified_providers',
                    child: Row(
                      children: [
                        Icon(Icons.verified, size: 20),
                        SizedBox(width: 8),
                        Text('المزودين المعتمدين'),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  const PopupMenuItem(
                    value: 'logout',
                    child: Row(
                      children: [
                        Icon(Icons.logout, size: 20, color: Colors.red),
                        SizedBox(width: 8),
                        Text('تسجيل الخروج', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ];
              },
            )
          ],
        ),
        body: _screens[_currentIndex],
        bottomNavigationBar: _buildBottomNavigationBar(),
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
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
        items: _bottomNavItems,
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
          MaterialPageRoute(builder: (context) => const CommissionStatsScreen()),
        );
        break;
      case 'financial_overview':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const FinancialOverviewScreen()),
        );
        break;
      case 'certified_providers':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CertifiedProvidersScreen()),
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
        title: const Text('تأكيد تسجيل الخروج'),
        content: const Text('هل أنت متأكد من تسجيل الخروج؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext); // إغلاق الـ Dialog

              // تنظيف بيانات ViewModel أو أي بيانات مستخدم
              _viewModel.logout();

              // مسح الـ storage إذا عندك توكن أو بيانات
              await Storage().clearAll();

              // التوجيه لشاشة تسجيل الدخول مع مسح كل الشاشة السابقة
              parentContext.go('/login');
            },
            child: const Text(
              'تسجيل الخروج',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  // دالة عرض تفاصيل النشاط
  void _showActivityDetails(BuildContext context, Map<String, dynamic> activity) {
    final type = activity['type'] ?? 'system';
    final fullData = Map<String, dynamic>.from(activity['fullData'] ?? {});

    // === تعريف الدوال المساعدة أولاً ===

    // دالة بناء بطاقة تفصيل (يجب تعريفها أولاً)
    Widget buildDetailCard({
      required IconData icon,
      required String title,
      required String value,
      required Color color,
    }) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[100]!),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14), // زد padding قليلاً
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center, // مركزي المحتوى
            mainAxisSize: MainAxisSize.min,
            children: [
              // الصف العلوي: الأيقونة والعنوان
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // الأيقونة
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      icon,
                      size: 16,
                      color: color,
                    ),
                  ),
                  const SizedBox(width: 8),

                  // العنوان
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

              // القيمة (سطر منفصل)
              Text(
                value,
                style: TextStyle(
                  fontSize: 15, // حجم أكبر للقيمة
                  fontWeight: FontWeight.bold,
                  color: color, // استخدم نفس لون الأيقونة
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      );
    }

    // دالة الحصول على التصميم
    Map<String, dynamic> getActivityStyle(String type) {
      switch (type) {
        case 'user':
          return {
            'icon': Icons.person,
            'color': const Color(0xFF4361EE),
            'name': 'مستخدم',
          };
        case 'tender':
          return {
            'icon': Icons.gavel,
            'color': const Color(0xFF2E7D32),
            'name': 'مناقصة',
          };
        case 'bid':
          return {
            'icon': Icons.attach_money,
            'color': const Color(0xFFF9A826),
            'name': 'عرض',
          };
        case 'financial':
          return {
            'icon': Icons.payment,
            'color': const Color(0xFF9C27B0),
            'name': 'معاملة',
          };
        case 'provider':
          return {
            'icon': Icons.business,
            'color': const Color(0xFF00BFA5),
            'name': 'مزود',
          };
        default:
          return {
            'icon': Icons.notifications,
            'color': const Color(0xFF757575),
            'name': 'نشاط',
          };
      }
    }

    // دالة تنسيق التاريخ
    String formatDate(String dateString) {
      try {
        DateTime date = DateTime.parse(dateString);
        return '${date.day}/${date.month}/${date.year}';
      } catch (e) {
        return dateString;
      }
    }

    // دالة لون الحالة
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

    // دالة اسم النوع
    String getActivityTypeName(String type) {
      switch (type) {
        case 'user': return 'مستخدم';
        case 'tender': return 'مناقصة';
        case 'bid': return 'عرض';
        case 'financial': return 'معاملة';
        case 'provider': return 'مزود';
        default: return 'نشاط';
      }
    }

    // دالة بناء بطاقات التفاصيل (تعريفها بعد الدوال الأساسية)
    List<Widget> buildDetailCards(String type, Map<String, dynamic> data, Color primaryColor) {
      List<Widget> cards = [];

      // الخانة 1: النوع
      cards.add(buildDetailCard(
        icon: Icons.category,
        title: 'النوع',
        value: getActivityTypeName(type),
        color: primaryColor,
      ));

      // الخانة 2: المعرف
      if (data['id'] != null) {
        cards.add(buildDetailCard(
          icon: Icons.tag,
          title: 'المعرف',
          value: '#${data['id']}',
          color: Colors.blueGrey,
        ));
      }

      // الخانة 3: التاريخ
      if (data['created_at'] != null) {
        cards.add(buildDetailCard(
          icon: Icons.date_range,
          title: 'التاريخ',
          value: formatDate(data['created_at']),
          color: const Color(0xFF6A1B9A),
        ));
      }

      // الخانة 4: الحالة
      if (data['status'] != null) {
        cards.add(buildDetailCard(
          icon: Icons.circle,
          title: 'الحالة',
          value: data['status'],
          color: getStatusColor(data['status']),
        ));
      }

      // حسب النوع
      if (type == 'user' && data['email'] != null) {
        cards.add(buildDetailCard(
          icon: Icons.email,
          title: 'البريد',
          value: data['email'],
          color: const Color(0xFF00796B),
        ));
      }

      if (type == 'tender' && data['budget'] != null) {
        cards.add(buildDetailCard(
          icon: Icons.attach_money,
          title: 'الميزانية',
          value: '${data['budget']} ₪',
          color: Colors.green,
        ));
      }

      if ((type == 'bid' || type == 'financial') && data['amount'] != null) {
        cards.add(buildDetailCard(
          icon: Icons.money,
          title: 'المبلغ',
          value: '${data['amount']} ₪',
          color: Colors.green,
        ));
      }

      return cards;
    }

    // دالة التحقق من وجود معلومات إضافية
    bool hasAdditionalInfo(Map<String, dynamic> data) {
      return data['notes'] != null ||
          data['reason'] != null ||
          data['phone'] != null;
    }

    // دالة بناء معلومات إضافية
    List<Widget> buildAdditionalInfo(String type, Map<String, dynamic> data) {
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
                  'ملاحظات: ${data['notes']}',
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
                  'السبب: ${data['reason']}',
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
                'الهاتف: ${data['phone']}',
                style: TextStyle(color: Colors.amber[800]),
              ),
            ],
          ),
        ));
      }

      return widgets;
    }

    // === تنفيذ البوتوم شيت ===

    Map<String, dynamic> styleInfo = getActivityStyle(type);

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
              // === رأس أنيق ===
              Container(
                padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 25),
                decoration: BoxDecoration(
                  color: styleInfo['color'],
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(25),
                    topRight: Radius.circular(25),
                  ),
                ),
                child: Row(
                  children: [
                    // أيقونة دائرية بيضاء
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

                    // المعلومات الأساسية
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            activity['title'] ?? 'نشاط جديد',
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
                                activity['time'] ?? 'الآن',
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

                    // زر الإغلاق الأنيق
                    CircleAvatar(
                      backgroundColor: Colors.white.withOpacity(0.2),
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

              // === محتوى البطاقة ===
              Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // === بطاقة الوصف ===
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
                                  'الوصف',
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
                              activity['description'] ?? 'لا يوجد وصف مفصل',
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

                    // === عنوان القسم ===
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
                        const Text(
                          'تفاصيل النشاط',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // === شبكة التفاصيل ===
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.8, // زد هذه النسبة
                      children: buildDetailCards(type, fullData, styleInfo['color']),
                    ),

                    // === قسم المعلومات الإضافية ===
                    if (hasAdditionalInfo(fullData)) ...[
                      const SizedBox(height: 30),

                      // عنوان القسم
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
                          const Text(
                            'معلومات إضافية',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // البطاقة الذهبية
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
                                    'تفاصيل إضافية',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.amber[800],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              ...buildAdditionalInfo(type, fullData),
                            ],
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 30),

                    // === تذييل أنيق ===
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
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
                            'تم عرض جميع التفاصيل المتاحة',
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
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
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
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  badge,
                  style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              )
            else
              Text(
                value,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: color),
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildExtraInfo(Map<String, dynamic> data, String type) {
    final List<Widget> widgets = [];
    switch (type) {
      case 'user':
        if (data['email'] != null) {
          widgets.add(Text('📧 البريد: ${data['email']}'));
        }
        if (data['phone'] != null) {
          widgets.add(Text('📞 الهاتف: ${data['phone']}'));
        }
        break;
      case 'tender':
        if (data['budget'] != null) {
          widgets.add(Text('💰 الميزانية: ${data['budget']} ₪'));
        }
        if (data['status'] != null) {
          widgets.add(Text('📊 الحالة: ${data['status']}'));
        }
        break;
      case 'bid':
        if (data['tender']?['title'] != null) {
          widgets.add(Text('📋 المناقصة: ${data['tender']['title']}'));
        }
        break;
    }
    return widgets;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AdminDashboardViewModel>(
      builder: (context, viewModel, child) {
        final stats = viewModel.dashboardStats;
        return Scaffold(
          body: _buildBody(context, viewModel, stats),
          floatingActionButton: viewModel.isLoading
              ? null
              : FloatingActionButton(
            onPressed: () => viewModel.loadDashboardStats(),
            backgroundColor: AppColors.primaryDark,
            child: const Icon(Icons.refresh, color: AppColors.white),
            tooltip: 'تحديث البيانات',
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, AdminDashboardViewModel viewModel, AdminDashboardStats? stats) {
    if (viewModel.isLoading) {
      return _buildLoadingState();
    }
    if (viewModel.errorMessage != null) {
      return _buildErrorState(viewModel);
    }
    if (stats == null) {
      return _buildEmptyState(viewModel);
    }
    return RefreshIndicator(
      onRefresh: () async => await viewModel.loadDashboardStats(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWelcomeCard(),
            const SizedBox(height: 20),
            _buildMainStatsSection(stats),
            const SizedBox(height: 20),
            _buildFinancialInfoCard(stats),
            const SizedBox(height: 20),
            _buildRecentActivitiesSection(viewModel),
            const SizedBox(height: 20),
            _buildQuickActionsSection(context),
            const SizedBox(height: 20),
            _buildAdditionalStatsCard(stats),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: AppColors.primary),
          const SizedBox(height: 20),
          const Text('جاري تحميل البيانات...', style: TextStyle(fontSize: 16)),
          const SizedBox(height: 10),
          Text(
            'آخر تحديث: ${DateTime.now().toString().substring(11, 16)}',
            style: TextStyle(color: AppColors.lightGray),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(AdminDashboardViewModel viewModel) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 80, color: AppColors.error.withOpacity(0.7)),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              viewModel.errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: AppColors.error),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => viewModel.loadDashboardStats(),
            icon: const Icon(Icons.refresh),
            label: const Text('إعادة المحاولة'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryDark,
              foregroundColor: AppColors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(AdminDashboardViewModel viewModel) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.data_exploration, size: 80, color: AppColors.lightGray),
          const SizedBox(height: 20),
          const Text('لا توجد بيانات متاحة', style: TextStyle(fontSize: 18)),
          const SizedBox(height: 10),
          Text('يبدو أن النظام لا يحتوي على بيانات بعد', style: TextStyle(color: AppColors.lightGray)),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => viewModel.loadDashboardStats(),
            icon: const Icon(Icons.refresh),
            label: const Text('تحميل البيانات'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryDark,
              foregroundColor: AppColors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeCard() {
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
                  backgroundColor: AppColors.white.withOpacity(0.2),
                  child: const Icon(Icons.admin_panel_settings, color: AppColors.white),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'مرحباً بك، المسؤول 👑',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.white,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'آخر دخول: ${DateTime.now().toString().substring(0, 16)}',
                        style: TextStyle(color: AppColors.white),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            const Text(
              'لديك صلاحيات كاملة لإدارة النظام ومتابعة جميع العمليات',
              style: TextStyle(color: AppColors.white, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainStatsSection(AdminDashboardStats stats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.analytics, color: AppColors.primary),
            const SizedBox(width: 8),
            const Text(
              'الإحصائيات الرئيسية',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
              childAspectRatio = 1.35;
            } else if (screenWidth < 800) {
              crossAxisCount = 2;
              childAspectRatio = 1.45;
            } else if (screenWidth < 1100) {
              crossAxisCount = 3;
              childAspectRatio = 1.55;
            } else {
              crossAxisCount = 4;
              childAspectRatio = 1.65;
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
                  title: 'المستخدمون',
                  value: stats.totalUsers.toString(),
                  icon: Icons.people,
                  color: AppColors.info,
                  subtitle: 'إجمالي المستخدمين',
                ),
                StatCard(
                  title: 'طالبي الخدمة',
                  value: stats.totalCompanies.toString(),
                  icon: Icons.business,
                  color: AppColors.success,
                  subtitle: 'طالبي الخدمة المسجلين',
                ),
                StatCard(
                  title: 'المزودون',
                  value: stats.totalProviders.toString(),
                  icon: Icons.handyman,
                  color: AppColors.warning,
                  subtitle: 'مقدمي الخدمة',
                  badge: stats.pendingProviders > 0 ? '${stats.pendingProviders}' : null,
                ),
                StatCard(
                  title: 'المناقصات',
                  value: stats.totalTenders.toString(),
                  icon: Icons.gavel,
                  color: AppColors.primary,
                  subtitle: 'إجمالي المناقصات',
                ),
                StatCard(
                  title: 'المفتوحة',
                  value: stats.openTenders.toString(),
                  icon: Icons.play_arrow,
                  color: AppColors.tenderOpen,
                  subtitle: 'قيد الاستقبال',
                ),
                StatCard(
                  title: 'الممنوحة',
                  value: stats.awardedTenders.toString(),
                  icon: Icons.emoji_events,
                  color: AppColors.warning,
                  subtitle: 'تم إسنادها',
                ),
                StatCard(
                  title: 'العروض',
                  value: stats.totalBids.toString(),
                  icon: Icons.attach_money,
                  color: AppColors.primaryLight,
                  subtitle: 'إجمالي العروض',
                ),
                StatCard(
                  title: 'المعاملات',
                  value: stats.totalFinancial.toString(),
                  icon: Icons.payment,
                  color: AppColors.error,
                  subtitle: 'المعاملات المالية',
                  badge: stats.pendingFinancial > 0 ? '${stats.pendingFinancial}' : null,
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildFinancialInfoCard(AdminDashboardStats stats) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.lightGray),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.monetization_on, color: AppColors.success),
                const SizedBox(width: 8),
                const Text(
                  'المعلومات المالية',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildFinancialItem(
                  title: 'إيرادات المنصة',
                  value: '${stats.platformRevenue.toStringAsFixed(2)} ₪',
                  icon: Icons.bar_chart,
                  color: AppColors.success,
                ),
                _buildFinancialItem(
                  title: 'المعاملات المعلقة',
                  value: '${stats.pendingFinancial}',
                  icon: Icons.pending,
                  color: AppColors.warning,
                ),
                _buildFinancialItem(
                  title: 'المعاملات الكلية',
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
            color: color.withOpacity(0.1),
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
          style: TextStyle(fontSize: 12, color: AppColors.lightGray),
        ),
      ],
    );
  }

  Widget _buildRecentActivitiesSection(AdminDashboardViewModel viewModel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.history, color: AppColors.info),
            const SizedBox(width: 8),
            const Text(
              'النشاطات الحديثة',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
              physics: const NeverScrollableScrollPhysics(),
              itemCount: viewModel.recentActivities.length,
              separatorBuilder: (context, index) => Divider(height: 1, color: AppColors.lightGray),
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
            Icon(Icons.bolt, color: AppColors.warning),
            const SizedBox(width: 8),
            const Text(
              'إجراءات سريعة',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
              label: 'المستخدمين',
              color: AppColors.info,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminUsersScreen())),
            ),
            _buildActionChip(
              icon: Icons.verified_user,
              label: 'مراجعة المزودين',
              color: AppColors.warning,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const PendingProvidersScreen())),
            ),
            _buildActionChip(
              icon: Icons.payment,
              label: 'المعاملات',
              color: AppColors.error,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const FinancialTransactionsScreen())),
            ),
            _buildActionChip(
              icon: Icons.assessment,
              label: 'التقارير',
              color: AppColors.primary,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ReportsScreen())),
            ),
            _buildActionChip(
              icon: Icons.contrast,
              label: 'العقود',
              color: AppColors.success,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ContractsScreen())),
            ),
            _buildActionChip(
              icon: Icons.bar_chart,
              label: 'العمولة',
              color: AppColors.tenderInProgress,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CommissionStatsScreen())),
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
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3)),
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

  Widget _buildAdditionalStatsCard(AdminDashboardStats stats) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info, color: AppColors.lightGray),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'معلومات إضافية',
                    style: TextStyle(fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              icon: Icons.admin_panel_settings,
              label: 'المسؤولون:',
              value: '${stats.totalAdmins}',
              color: AppColors.primary,
            ),
            _buildInfoRow(
              icon: Icons.check_circle,
              label: 'المزودون المعتمدون:',
              value: '${stats.certifiedProviders}',
              color: stats.certifiedProviders > 0 ? AppColors.success : AppColors.lightGray,
              badge: stats.certifiedProviders == 0 ? 'لا يوجد' : null,
            ),
            _buildInfoRow(
              icon: Icons.pending_actions,
              label: 'المناقصات المغلقة:',
              value: '${stats.closedTenders}',
              subtitle: 'من إجمالي ${stats.totalTenders} مناقصة',
              color: AppColors.lightGray,
            ),
            _buildInfoRow(
              icon: Icons.attach_money,
              label: 'إجمالي القيمة:',
              value: _formatRevenue(stats.platformRevenue),
              color: AppColors.warning,
            ),
            const SizedBox(height: 8),
            if (stats.totalTenders > 0)
              _buildProgressRow(
                label: 'نسبة نجاح المناقصات:',
                value: (stats.awardedTenders / stats.totalTenders) * 100,
                icon: Icons.emoji_events,
                color: AppColors.success,
              ),
            _buildInfoRow(
              icon: Icons.assessment,
              label: 'معدل العروض/مناقصة:',
              value: stats.totalTenders > 0 ? '${(stats.totalBids / stats.totalTenders).toStringAsFixed(1)}' : '0',
              color: AppColors.info,
            ),
            _buildInfoRow(
              icon: Icons.pending,
              label: 'بانتظار المراجعة:',
              value: '${stats.pendingProviders}',
              color: AppColors.warning,
              badge: stats.pendingProviders > 0 ? 'جديد' : null,
              onTap: stats.pendingProviders > 0
                  ? () => Navigator.push(context as BuildContext, MaterialPageRoute(builder: (_) => const PendingProvidersScreen()))
                  : null,
            ),
            _buildInfoRow(
              icon: Icons.payment,
              label: 'معاملات معلقة:',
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

  Widget _buildMiniStat({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      padding: const EdgeInsets.all(6),
      child: Row(
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 10),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalysisRow({
    required String label,
    required double value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 11),
            ),
          ),
          SizedBox(
            width: 60,
            child: LinearProgressIndicator(
              value: value / 100,
              backgroundColor: Colors.grey[200],
              color: _getAnalysisColor(value),
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${value.toStringAsFixed(1)}%',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: _getAnalysisColor(value),
            ),
          ),
        ],
      ),
    );
  }

  Color _getAnalysisColor(double value) {
    if (value >= 70) return Colors.green;
    if (value >= 30) return Colors.orange;
    return Colors.red;
  }

  bool _shouldShowDetailedStats(AdminDashboardStats stats) {
    return stats.totalTenders > 3 ||
        stats.totalUsers > 5 ||
        stats.totalBids > 5;
  }

  String _formatRevenue(double revenue) {
    if (revenue >= 1000000) {
      return '${(revenue / 1000000).toStringAsFixed(1)} مليون ₪';
    } else if (revenue >= 1000) {
      return '${(revenue / 1000).toStringAsFixed(1)} ألف ₪';
    }
    return '${revenue.toStringAsFixed(0)} ₪';
  }
}