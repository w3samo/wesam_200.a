import 'package:flutter/material.dart';
import '../services/admin_service.dart';
import '../models/admin_dashboard_model.dart';

class AdminDashboardViewModel extends ChangeNotifier {
  final AdminService _adminService = AdminService();

  AdminDashboardStats? _dashboardStats;
  bool _isLoading = false;
  String? _errorMessage;

  List<Map<String, dynamic>> _recentActivities = [];
  Map<String, dynamic>? _financialOverview;
  Map<String, dynamic>? _platformCommissionStats;
  List<dynamic>? _contracts;
  List<dynamic>? _certifiedProviders;

  // ================= GETTERS =================
  AdminDashboardStats? get dashboardStats => _dashboardStats;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Map<String, dynamic>> get recentActivities => _recentActivities;
  Map<String, dynamic>? get financialOverview => _financialOverview;
  Map<String, dynamic>? get platformCommissionStats => _platformCommissionStats;
  List<dynamic>? get contracts => _contracts;
  List<dynamic>? get certifiedProviders => _certifiedProviders;

  // ================= DASHBOARD =================
  Future<void> loadDashboardStats({bool silent = false}) async {
    if (!silent) {
      _isLoading = true;
      notifyListeners();
    }

    try {
      final response = await _adminService.getDashboardStats();

      if (response.success) {
        _dashboardStats = response.data;
        await _loadRecentActivities();
      } else {
        _errorMessage = response.message;
      }
    } catch (e) {
      _errorMessage = 'خطأ في الاتصال: $e';
    }

    if (!silent) {
      _isLoading = false;
      notifyListeners();
    }
  }

  double _asDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  // ================= RECENT ACTIVITIES =================
  Future<void> _loadRecentActivities() async {
    try {
      final response = await _adminService.getRecentActivities();

      if (response.success && response.data != null) {
        final data = response.data!;
        _recentActivities = [];

        void addItem(String title, String desc, String? time, String type) {
          _recentActivities.add({
            'title': title,
            'description': desc,
            'time': _formatTime(time),
            'rawTime': time ?? DateTime.now().toIso8601String(),
            'type': type,
          });
        }

        for (var u in (data['users'] ?? []).take(2)) {
          addItem('👤 مستخدم جديد', u['name'], u['created_at'], 'user');
        }

        for (var t in (data['tenders'] ?? []).take(2)) {
          addItem('📋 مناقصة جديدة', t['title'], t['created_at'], 'tender');
        }

        for (var b in (data['bids'] ?? []).take(2)) {
          addItem('💰 عرض مالي', '${b['amount']}', b['created_at'], 'bid');
        }

        _recentActivities.sort((a, b) => DateTime.parse(b['rawTime'])
            .compareTo(DateTime.parse(a['rawTime'])));
      } else {
        _generateFallbackActivities();
      }
    } catch (_) {
      _generateFallbackActivities();
    }
  }

  String _formatTime(String? value) {
    if (value == null) return 'قريباً';
    final d = DateTime.parse(value);
    final diff = DateTime.now().difference(d);

    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعة';
    return 'منذ ${diff.inDays} يوم';
  }

  void _generateFallbackActivities() {
    _recentActivities = [
      {
        'title': '📊 لوحة التحكم',
        'description': 'تم تحديث البيانات',
        'time': 'الآن',
        'rawTime': DateTime.now().toIso8601String(),
        'type': 'system',
      }
    ];
  }

  // ================= EXTRA DATA =================
  Future<void> loadAllData() async {
    _isLoading = true;
    notifyListeners();

    try {
      await Future.wait([
        loadDashboardStats(silent: true),
        loadFinancialOverview(),
        loadPlatformCommissionStats(),
        loadContracts(),
        loadCertifiedProviders(),
      ]);
    } catch (e) {
      _errorMessage = 'خطأ في تحميل البيانات';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadFinancialOverview() async {
    final res = await _adminService.getFinancialOverview();
    if (res.success) _financialOverview = res.data;
  }

  Future<void> loadPlatformCommissionStats() async {
    final res = await _adminService.getPlatformCommissionStats();

    if (res.success && res.data != null) {
      final data = res.data as Map<String, dynamic>;

      _platformCommissionStats = {
        'total_commission': _asDouble(data['total_commission']),
        'company_commission': _asDouble(data['company_commission']),
        'provider_commission': _asDouble(data['provider_commission']),
        'monthly_stats': (data['monthly_stats'] as List<dynamic>? ?? [])
            .map((e) => {
                  ...e,
                  'total_commission': _asDouble(e['total_commission']),
                  'company_commission': _asDouble(e['company_commission']),
                  'provider_commission': _asDouble(e['provider_commission']),
                })
            .toList(),
        'current_month': {
          'commission': _asDouble(data['current_month']?['commission']),
        }
      };

      notifyListeners();
    }
  }

  Future<void> loadContracts() async {
    final res = await _adminService.getContracts();
    if (res.success) _contracts = res.data;
  }

// في AdminDashboardViewModel.dart - أصلح دالة loadCertifiedProviders()
  Future<void> loadCertifiedProviders() async {
    try {
      final res = await _adminService.getCertifiedProviders();

      if (res.success && res.data != null) {
        _certifiedProviders = res.data!;

        // طباعة للتصحيح
        if (_certifiedProviders!.isNotEmpty) {
          final firstProvider = _certifiedProviders!.first;
          if (firstProvider is Map<String, dynamic>) {}
        }
      } else {
        _certifiedProviders = []; // تأكد أنها ليست null
      }

      notifyListeners();
    } catch (e) {
      _certifiedProviders = []; // تأكد أنها ليست null
    }
  }

  Future<void> refreshData() async {
    _dashboardStats = null;
    _recentActivities.clear();
    await loadAllData();
  }

  void logout() {
    _dashboardStats = null;
    _recentActivities.clear();
    notifyListeners();
  }

  void onActivityTap(Map<String, dynamic> activity) {
    // هنا بتحدد شو بدك تعمل حسب نوع النشاط
    final type = activity['type'];

    switch (type) {
      case 'user':
        // افتح صفحة تفاصيل المستخدم
        break;
      case 'tender':
        // افتح صفحة تفاصيل المناقصة
        break;
      case 'bid':
        // افتح صفحة تفاصيل العرض
        break;
      case 'financial':
        // افتح صفحة تفاصيل المعاملة
        break;
      default:
    }
  }
}
