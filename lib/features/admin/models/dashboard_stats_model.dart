// lib/features/admin/models/dashboard_stats_model.dart
class DashboardStats {
  final int totalUsers;
  final int totalCompanies;
  final int totalProviders;
  final int pendingProviders;
  final int totalTenders;
  final int activeTenders;
  final int completedTenders;
  final double totalRevenue;
  final int pendingTransactions;

  DashboardStats({
    required this.totalUsers,
    required this.totalCompanies,
    required this.totalProviders,
    required this.pendingProviders,
    required this.totalTenders,
    required this.activeTenders,
    required this.completedTenders,
    required this.totalRevenue,
    required this.pendingTransactions,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalUsers: json['total_users'] ?? 0,
      totalCompanies: json['total_companies'] ?? 0,
      totalProviders: json['total_providers'] ?? 0,
      pendingProviders: json['pending_providers'] ?? 0,
      totalTenders: json['total_tenders'] ?? 0,
      activeTenders: json['active_tenders'] ?? 0,
      completedTenders: json['completed_tenders'] ?? 0,
      totalRevenue:
          double.tryParse(json['total_revenue']?.toString() ?? '0') ?? 0.0,
      pendingTransactions: json['pending_transactions'] ?? 0,
    );
  }
}
