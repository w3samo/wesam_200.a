class AdminDashboardStats {
  // إحصائيات المستخدمين
  final int totalUsers;
  final int totalCompanies;
  final int totalProviders;
  final int totalAdmins;

  // إحصائيات المناقصات
  final int totalTenders;
  final int openTenders;
  final int closedTenders;
  final int awardedTenders;

  // إحصائيات العروض
  final int totalBids;

  // إحصائيات المالية
  final int totalFinancial;
  final int pendingFinancial;

  // إحصائيات المزودين
  final int pendingProviders;
  final int certifiedProviders;

  // إيرادات المنصة
  final double platformRevenue;

  // Properties محسوبة
  int get activeTenders => openTenders;
  double get totalTransactions => totalFinancial.toDouble();
  int get pendingPayments => pendingFinancial;
  int get completedTenders => 0; // يمكنك إضافته إذا كان موجوداً في الـ API

  AdminDashboardStats({
    required this.totalUsers,
    required this.totalCompanies,
    required this.totalProviders,
    required this.totalAdmins,
    required this.totalTenders,
    required this.openTenders,
    required this.closedTenders,
    required this.awardedTenders,
    required this.totalBids,
    required this.totalFinancial,
    required this.pendingFinancial,
    required this.pendingProviders,
    required this.certifiedProviders,
    required this.platformRevenue,
  });

  factory AdminDashboardStats.fromJson(Map<String, dynamic> json) {
    print('📊 JSON المستلم في fromJson: $json');

    // البيانات تأتي بهذا الشكل:
    // stats: {
    //   users: { total: 3, companies: 1, providers: 1, admins: 1 },
    //   tenders: { total: 4, open: 1, closed: 0, awarded: 0 },
    //   bids: 3,
    //   financial: { pending: 0, total: 0 },
    //   providers: { certified: 0, pending: 1 }
    // }

    final stats = json['stats'] ?? {};
    final users = stats['users'] ?? {};
    final tenders = stats['tenders'] ?? {};
    final financial = stats['financial'] ?? {};
    final providers = stats['providers'] ?? {};

    return AdminDashboardStats(
      totalUsers: users['total'] ?? 0,
      totalCompanies: users['companies'] ?? 0,
      totalProviders: users['providers'] ?? 0,
      totalAdmins: users['admins'] ?? 0,
      totalTenders: tenders['total'] ?? 0,
      openTenders: tenders['open'] ?? 0,
      closedTenders: tenders['closed'] ?? 0,
      awardedTenders: tenders['awarded'] ?? 0,
      totalBids: stats['bids'] ?? 0,
      totalFinancial: financial['total'] ?? 0,
      pendingFinancial: financial['pending'] ?? 0,
      pendingProviders: providers['pending'] ?? 0,
      certifiedProviders: providers['certified'] ?? 0,
      platformRevenue: 0.0, // غير موجود في البيانات الحالية
    );
  }

  // factory أخرى للبيانات القديمة (إذا احتجتيها)
  factory AdminDashboardStats.fromLegacyJson(Map<String, dynamic> json) {
    return AdminDashboardStats(
      totalUsers: json['total_users'] ?? 0,
      totalCompanies: json['total_companies'] ?? 0,
      totalProviders: json['total_providers'] ?? 0,
      totalAdmins: json['total_admins'] ?? 1,
      totalTenders: json['total_tenders'] ?? 0,
      openTenders: json['open_tenders'] ?? 0,
      closedTenders: json['closed_tenders'] ?? 0,
      awardedTenders: json['awarded_tenders'] ?? 0,
      totalBids: json['total_bids'] ?? 0,
      totalFinancial: json['total_financial'] ?? 0,
      pendingFinancial: json['pending_financial'] ?? 0,
      pendingProviders: json['pending_providers'] ?? 0,
      certifiedProviders: 0,
      platformRevenue: double.tryParse((json['platform_revenue'] ?? 0).toString()) ?? 0.0,
    );
  }
}