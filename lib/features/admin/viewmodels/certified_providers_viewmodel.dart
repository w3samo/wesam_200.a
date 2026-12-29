import 'package:flutter/material.dart';
// ✅ إضافة هذا السطر مهم جداً
import 'package:tenders_platform/features/admin/services/admin_service.dart';

class CertifiedProvidersViewModel extends ChangeNotifier {
  final AdminService _adminService = AdminService();

  List<Map<String, dynamic>> _certifiedProviders = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Map<String, dynamic>> get certifiedProviders => _certifiedProviders;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setErrorMessage(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _setProviders(List<Map<String, dynamic>> providers) {
    _certifiedProviders = providers;
    notifyListeners();
  }

  Future<void> fetchCertifiedProviders() async {
    _setLoading(true);
    _setErrorMessage(null);

    try {
      final response = await _adminService.getCertifiedProviders();

      if (response.success && response.data != null) {
        final rawData = response.data!;
        final List<Map<String, dynamic>> providers = [];

        for (var item in rawData) {
          if (item is Map<String, dynamic>) {
            providers.add(item);
          }
        }

        _setProviders(providers);

        if (providers.isEmpty) {
          _setErrorMessage('لا يوجد مزودون معتمدون حالياً');
        }
      } else {
        _setErrorMessage(response.message);
      }
    } catch (e) {
      _setErrorMessage('خطأ في الاتصال: $e');
      // ✅ تم التصحيح
    } finally {
      _setLoading(false);
    }
  }

  Future<void> revokeCertification({
    required int providerId,
    required String reason,
  }) async {
    _setLoading(true);

    try {
      final response = await _adminService.rejectProvider(
        providerId: providerId,
        reason: reason,
      );

      if (response.success) {
        _certifiedProviders.removeWhere(
            (p) => p['id'] == providerId || p['user_id'] == providerId);

        notifyListeners();

        ScaffoldMessenger.of(GlobalContextService.navigatorKey.currentContext!)
            .showSnackBar(
          const SnackBar(
            content: Text('تم إلغاء الاعتماد بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(GlobalContextService.navigatorKey.currentContext!)
            .showSnackBar(
          SnackBar(
            content: Text('فشل إلغاء الاعتماد: ${response.message}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(GlobalContextService.navigatorKey.currentContext!)
          .showSnackBar(
        SnackBar(
          content: Text('خطأ في إلغاء الاعتماد: $e'),
          backgroundColor: Colors.red,
        ),
      );
      // ✅ تم التصحيح
    } finally {
      _setLoading(false);
    }
  }
}

class GlobalContextService {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();
}
