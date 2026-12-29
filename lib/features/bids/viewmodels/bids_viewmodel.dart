import 'package:flutter/material.dart';
import 'package:tenders_platform/core/services/bid_service.dart';
import 'package:tenders_platform/shared/models/bid_model.dart';
import 'package:tenders_platform/core/utils/storage.dart'; // ✅ إضافة هذا السطر

class BidsViewModel extends ChangeNotifier {
  final BidService _bidService = BidService();
  final Storage _storage = Storage(); // ✅ إضافة هذا المتغير

  final List<BidModel> _bids = [];
  final Map<int, List<BidModel>> _tenderBidsCache = {};
  final Set<int> _loadedBidIds = {};

  List<BidModel> get bids => _bids;

  // جلب عروض لمناقصة محددة مع منع التكرار
  Future<List<BidModel>> getBidsForTender(int tenderId,
      {bool forceRefresh = false}) async {
    try {
      if (!forceRefresh && _tenderBidsCache.containsKey(tenderId)) {
        return _tenderBidsCache[tenderId]!;
      }

      // ✅ التحقق من نوع المستخدم قبل جلب العروض
      final userType = await _storage.getUserType();

      List<BidModel> bids;
      if (userType == 'company') {
        // للشركات - استخدم getTenderBidsForCompany
        bids = await _bidService.getTenderBidsForCompany(tenderId);
      } else {
        // للمزودين - استخدم getProviderBids مع tenderId
        bids = await _bidService.getProviderBids(tenderId: tenderId);
      }

      // منع التكرار باستخدام Set
      final uniqueBids = _removeDuplicates(bids);

      // تحديث الذاكرة المؤقتة
      _tenderBidsCache[tenderId] = uniqueBids;

      // تحديث مجموعة IDs
      _loadedBidIds.addAll(uniqueBids.map((b) => b.id));

      notifyListeners();
      return uniqueBids;
    } catch (e) {
      return [];
    }
  }

  // إزالة العروض المكررة
  List<BidModel> _removeDuplicates(List<BidModel> bids) {
    final seenIds = <int>{};
    return bids.where((bid) {
      if (seenIds.contains(bid.id)) {
        return false; // مكرر
      }
      seenIds.add(bid.id);
      return true;
    }).toList();
  }

  // تقديم عرض جديد
  Future<BidModel?> submitBid({
    required int tenderId,
    required double financialAmount,
    required String technicalProposal,
    required int durationDays,
    String? notes,
    String? currency,
  }) async {
    try {
      final newBid = await _bidService.submitBid(
        tenderId,
        financialAmount,
        technicalProposal,
        durationDays,
        notes,
        currency,
      );

      // التحقق من عدم وجود العرض مسبقاً
      if (!_loadedBidIds.contains(newBid.id)) {
        // تحديث الذاكرة المؤقتة للمناقصة
        if (_tenderBidsCache.containsKey(tenderId)) {
          _tenderBidsCache[tenderId] = [newBid, ..._tenderBidsCache[tenderId]!];
          _loadedBidIds.add(newBid.id);
        }

        notifyListeners();
      } else {}

      return newBid;
    } catch (e) {
      rethrow;
    }
  }

  // مسح الذاكرة المؤقتة
  void clearCache() {
    _tenderBidsCache.clear();
    _loadedBidIds.clear();
    notifyListeners();
  }

  // تحديث عرض معين
  void updateBidInCache(BidModel updatedBid) {
    // تحديث في جميع القوائم المخزنة
    _tenderBidsCache.forEach((tenderId, bids) {
      final index = bids.indexWhere((b) => b.id == updatedBid.id);
      if (index != -1) {
        bids[index] = updatedBid;
      }
    });

    notifyListeners();
  }

  // حذف عرض من الذاكرة المؤقتة
  void removeBidFromCache(int bidId) {
    _tenderBidsCache.forEach((tenderId, bids) {
      bids.removeWhere((b) => b.id == bidId);
    });

    _loadedBidIds.remove(bidId);
    notifyListeners();
  }
}
