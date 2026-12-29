import 'package:flutter/material.dart';
import 'package:tenders_platform/shared/models/bid_model.dart';
import 'package:tenders_platform/core/services/bid_service.dart';

class BidProvider extends ChangeNotifier {
  final BidService _bidService = BidService();

  List<BidModel> _bids = [];
  List<BidModel> get bids => _bids;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  // لا نحتاج addListener هنا لأن NotificationService لا يمتد ChangeNotifier
  // سنستخدم نهج مختلف للتحديث

  Future<void> refreshTenderBids(int tenderId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final bids = await _bidService.getTenderBidsForCompany(tenderId);
      _bids = bids;
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addBid(BidModel bid) {
    _bids.insert(0, bid);
    notifyListeners();
    return Future.value();
  }

  Future<void> updateBid(BidModel bid) {
    final index = _bids.indexWhere((b) => b.id == bid.id);
    if (index != -1) {
      _bids[index] = bid;
      notifyListeners();
    }
    return Future.value();
  }

  Future<void> removeBid(int bidId) {
    _bids.removeWhere((b) => b.id == bidId);
    notifyListeners();
    return Future.value();
  }

  void clear() {
    _bids.clear();
    _error = null;
    notifyListeners();
  }
}
