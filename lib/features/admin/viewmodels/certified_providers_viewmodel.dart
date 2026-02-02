import 'package:flutter/material.dart';

import '../services/admin_service.dart';

class CertifiedProvidersViewModel extends ChangeNotifier {
  final AdminService _adminService = AdminService();

  List<Map<String, dynamic>> _certifiedProviders = [];
  bool _isLoading = false;

  List<Map<String, dynamic>> get certifiedProviders => _certifiedProviders;
  bool get isLoading => _isLoading;

  Future<void> fetchCertifiedProviders() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _adminService.getCertifiedProviders();
      if (response.success) {
        _certifiedProviders = List<Map<String, dynamic>>.from(response.data as Iterable);
      }
    } catch (e) {
      debugPrint(e.toString());
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> revokeCertification({
    required int providerId,
    required String reason,
  }) async {
    try {
      final response = await _adminService.rejectProvider(
        providerId: providerId,
        reason: reason,
      );

      if (response.success) {
        _certifiedProviders.removeWhere((p) => p['id'] == providerId);
        notifyListeners();
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }
}
