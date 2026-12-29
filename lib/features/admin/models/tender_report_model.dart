// lib/features/admin/models/tender_report_model.dart
class TenderReport {
  final int totalTenders;
  final int activeTenders;
  final int completedTenders;
  final int cancelledTenders;
  final double totalBudget;
  final double averageBudget;
  final int totalBids;
  final double averageBidsPerTender;
  final List<Map<String, dynamic>> categoryDistribution;
  final List<Map<String, dynamic>> monthlyTrend;

  TenderReport({
    required this.totalTenders,
    required this.activeTenders,
    required this.completedTenders,
    required this.cancelledTenders,
    required this.totalBudget,
    required this.averageBudget,
    required this.totalBids,
    required this.averageBidsPerTender,
    required this.categoryDistribution,
    required this.monthlyTrend,
  });

  factory TenderReport.fromJson(Map<String, dynamic> json) {
    return TenderReport(
      totalTenders: json['total_tenders'] ?? 0,
      activeTenders: json['active_tenders'] ?? 0,
      completedTenders: json['completed_tenders'] ?? 0,
      cancelledTenders: json['cancelled_tenders'] ?? 0,
      totalBudget: double.parse((json['total_budget'] ?? 0).toString()),
      averageBudget: double.parse((json['average_budget'] ?? 0).toString()),
      totalBids: json['total_bids'] ?? 0,
      averageBidsPerTender:
          double.parse((json['average_bids_per_tender'] ?? 0).toString()),
      categoryDistribution:
          List<Map<String, dynamic>>.from(json['category_distribution'] ?? []),
      monthlyTrend:
          List<Map<String, dynamic>>.from(json['monthly_trend'] ?? []),
    );
  }
}
