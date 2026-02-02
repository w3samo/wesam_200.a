// lib/features/dashboard/data/dashboard_repository.dart
import 'package:tenders_platform/core/services/tender_service.dart';
import 'package:tenders_platform/core/services/bid_service.dart';
import 'package:tenders_platform/core/services/provider_service.dart';
import 'package:tenders_platform/shared/models/tender_model.dart';
import 'package:tenders_platform/shared/models/bid_model.dart';

class DashboardRepository {
  final TenderService _tenderService = TenderService();
  final BidService _bidService = BidService();
  final ProviderService _providerService = ProviderService();

  Future<Map<String, dynamic>> getCompanyStats() async {
    try {
      print('🏢 جلب إحصائيات الشركة');

      final myTenders = await _tenderService.getMyTenders();
      final pendingBids = await _bidService.getProviderBids(status: 'pending');

      final activeTenders = myTenders.where((t) => t.status == 'open').length;
      final completedTenders = myTenders.where((t) =>
      t.status == 'completed' || t.status == 'closed'
      ).length;

      final pendingBidsCount = pendingBids.length;

      final totalSpent = myTenders
          .where((t) => t.status == 'completed' || t.status == 'closed')
          .fold<double>(0, (sum, tender) => sum + tender.budget);

      print('✅ إحصائيات الشركة: $activeTenders مناقصات نشطة, $completedTenders مكتملة, $pendingBidsCount عروض معلقة');

      return {
        'success': true,
        'activeTenders': activeTenders,
        'completedTenders': completedTenders,
        'pendingBids': pendingBidsCount,
        'totalSpent': totalSpent,
        'recentTenders': myTenders.take(3).toList(),
        'totalTenders': myTenders.length,
      };
    } catch (e) {
      print('❌ خطأ في جلب إحصائيات الشركة: $e');
      return {
        'success': false,
        'activeTenders': 0,
        'completedTenders': 0,
        'pendingBids': 0,
        'totalSpent': 0,
        'recentTenders': [],
        'totalTenders': 0,
      };
    }
  }

  Future<Map<String, dynamic>> getProviderStats() async {
    try {
      print('👷 جلب إحصائيات المورد');

      final stats = await _providerService.getProviderStats();
      final myBids = await _bidService.getProviderBids();
      final availableTenders = await _tenderService.getAllTenders(
        status: 'open',
        perPage: 5, // فقط أول 5 مناقصات للعرض في الداشبورد
      );

      return {
        'success': true,
        'activeBids': stats['activeBids'] ?? 0,
        'wonBids': stats['wonBids'] ?? 0,
        'availableTenders': stats['availableTenders'] ?? 0,
        'totalEarnings': (stats['totalEarnings'] ?? 0).toDouble(),
        'availableTendersList': availableTenders.take(3).toList(),
        'myBids': myBids.take(3).toList(),
        'bidsCount': stats['bidsCount'] ?? 0,
        'tendersCount': stats['tendersCount'] ?? 0,
      };
    } catch (e) {
      print('❌ خطأ في جلب إحصائيات المورد: $e');
      return {
        'success': false,
        'activeBids': 0,
        'wonBids': 0,
        'availableTenders': 0,
        'totalEarnings': 0.0,
        'availableTendersList': [],
        'myBids': [],
        'bidsCount': 0,
        'tendersCount': 0,
      };
    }
  }

  Future<List<TenderModel>> getCompanyTenders() async {
    try {
      return await _tenderService.getMyTenders();
    } catch (e) {
      print('❌ خطأ في جلب مناقصات الشركة: $e');
      return [];
    }
  }

  Future<List<BidModel>> getProviderBids() async {
    try {
      return await _bidService.getProviderBids();
    } catch (e) {
      print('❌ خطأ في جلب عروض المورد: $e');
      return [];
    }
  }

  Future<List<TenderModel>> getAvailableTenders() async {
    try {
      return await _tenderService.getAllTenders(status: 'open');
    } catch (e) {
      print('❌ خطأ في جلب المناقصات المتاحة: $e');
      return [];
    }
  }

  Future<BidModel> submitBid(
      int tenderId,
      double financialAmount,
      String technicalProposal,
      int durationDays,
      String? notes,
      ) async {
    try {
      return await _bidService.submitBid(
        tenderId,
        financialAmount,
        technicalProposal,
        durationDays,
        notes,
      );
    } catch (e) {
      print('❌ خطأ في تقديم العرض: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getDashboardData(String userType) async {
    if (userType == 'provider') {
      return await getProviderStats();
    } else if (userType == 'company') {
      return await getCompanyStats();
    } else {
      return {'success': false, 'message': 'نوع مستخدم غير معروف'};
    }
  }
}