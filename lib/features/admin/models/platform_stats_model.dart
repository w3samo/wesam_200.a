// lib/features/admin/models/platform_stats_model.dart
class PlatformStats {
  final double totalCommission;
  final List<MonthlyCommission> monthlyStats;
  final MonthlyCommission? currentMonth;
  final double companyCommission;
  final double providerCommission;

  PlatformStats({
    required this.totalCommission,
    required this.monthlyStats,
    this.currentMonth,
    required this.companyCommission,
    required this.providerCommission,
  });

  factory PlatformStats.fromJson(Map<String, dynamic> json) {
    return PlatformStats(
      totalCommission:
          double.tryParse(json['total_commission']?.toString() ?? '0') ?? 0.0,
      monthlyStats: (json['monthly_stats'] as List? ?? [])
          .map((item) => MonthlyCommission.fromJson(item))
          .toList(),
      currentMonth: json['current_month'] != null
          ? MonthlyCommission.fromJson(json['current_month'])
          : null,
      companyCommission:
          double.tryParse(json['company_commission']?.toString() ?? '0') ?? 0.0,
      providerCommission:
          double.tryParse(json['provider_commission']?.toString() ?? '0') ??
              0.0,
    );
  }
}

class MonthlyCommission {
  final double totalCommission;
  final int totalTransactions;
  final double companyCommission;
  final double providerCommission;
  final int month;
  final int year;

  MonthlyCommission({
    required this.totalCommission,
    required this.totalTransactions,
    required this.companyCommission,
    required this.providerCommission,
    required this.month,
    required this.year,
  });

  factory MonthlyCommission.fromJson(Map<String, dynamic> json) {
    return MonthlyCommission(
      totalCommission:
          double.tryParse(json['total_commission']?.toString() ?? '0') ?? 0.0,
      totalTransactions: json['total_transactions'] ?? 0,
      companyCommission:
          double.tryParse(json['company_commission']?.toString() ?? '0') ?? 0.0,
      providerCommission:
          double.tryParse(json['provider_commission']?.toString() ?? '0') ??
              0.0,
      month: json['month'] ?? 0,
      year: json['year'] ?? 0,
    );
  }
}
