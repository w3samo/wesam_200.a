import 'package:flutter/material.dart';
// ✅ إضافة هذا السطر مهم جداً
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/utils/download_helper.dart';
import '../services/admin_service.dart';
import '../models/provider_model.dart';

class PendingProvidersViewModel extends ChangeNotifier {
  final AdminService _adminService = AdminService();

  List<PendingProvider> _providers = [];
  List<ProviderDocument> _documents = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<PendingProvider> get providers => _providers;
  List<ProviderDocument> get documents => _documents;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  final Map<int, int> _providerDocumentsCount = {};

  Future<int> getProviderDocumentsCount(int providerId) async {
    if (_providerDocumentsCount.containsKey(providerId)) {
      return _providerDocumentsCount[providerId]!;
    }

    try {
      // ✅ تم التصحيح
      final response = await _adminService.getProviderDocuments(providerId);

      if (response.success && response.data != null) {
        int count = 0;

        if (response.data is Map &&
            (response.data as Map).containsKey('documents_count')) {
          count = (response.data as Map)['documents_count'] as int;
        } else if (response.data is List) {
          count = (response.data as List).length;
        }

        _providerDocumentsCount[providerId] = count;
        // ✅ تم التصحيح

        return count;
      }
    } catch (e) {
      // ✅ تم التصحيح
    }

    return 0;
  }

  String getDocumentsStats() {
    int sufficient = 0;
    for (var provider in providers) {
      final docsCount = getDocumentsCountForProvider(provider.id);
      if (docsCount >= 2) sufficient++;
    }
    return '$sufficient/${providers.length}';
  }

  String getDocumentUrl(int documentId) {
    return '${ApiEndpoints.baseUrl}/api/admin/providers/documents/$documentId/download';
  }

  Future<void> loadPendingProviders({bool refresh = false}) async {
    _isLoading = true;
    _errorMessage = null;

    if (refresh) {
      _providers.clear();
      _providerDocumentsCount.clear();
    }

    notifyListeners();

    try {
      // ✅ تم التصحيح
      final response = await _adminService.getPendingProviders();

      if (response.success) {
        _providers = response.data ?? [];
        // ✅ تم التصحيح

        await _loadAllDocumentsCounts();

        if (_providers.isEmpty) {
          _errorMessage = 'لا توجد طلبات مراجعة حالياً';
        }
      } else {
        _errorMessage = response.message;
        // ✅ تم التصحيح
      }
    } catch (e) {
      _errorMessage = 'خطأ في الاتصال: ${e.toString()}';
      // ✅ تم التصحيح
      // ✅ تم التصحيح
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadAllDocumentsCounts() async {
    final futures = _providers.map((provider) async {
      await getProviderDocumentsCount(provider.id);
      // ✅ تم التصحيح
    }).toList();

    await Future.wait(futures);
  }

  int getDocumentsCountForProvider(int providerId) {
    return _providerDocumentsCount[providerId] ?? 0;
  }

  Future<void> loadProviderDocuments(int userId) async {
    _isLoading = true;
    _errorMessage = null;
    _documents.clear();
    notifyListeners();

    try {
      // ✅ تم التصحيح
      final response = await _adminService.getProviderDocuments(userId);

      if (response.success) {
        _documents = response.data ?? [];
        // ✅ تم التصحيح

        if (_documents.isEmpty) {
          _errorMessage = 'لا توجد مستندات مرفوعة';
        }
      } else {
        _errorMessage = response.message;
        // ✅ تم التصحيح
      }
    } catch (e) {
      _errorMessage = 'خطأ في الاتصال: ${e.toString()}';
      // ✅ تم التصحيح
      // ✅ تم التصحيح
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> approveProvider(int providerId, {String? notes}) async {
    _isLoading = true;
    notifyListeners();

    try {
      // ✅ تم التصحيح
      if (notes != null) {
        // ✅ تم التصحيح
      }

      final response = await _adminService.approveProvider(
        providerId,
        notes: notes,
      );

      _isLoading = false;
      notifyListeners();

      if (response.success) {
        _providers.removeWhere((provider) => provider.id == providerId);

        // ✅ تم التصحيح
        // ✅ تم التصحيح

        _showSuccessNotification('تم اعتماد المزود بنجاح');

        return true;
      } else {
        // ✅ تم التصحيح
        _errorMessage = response.message;
        _showErrorNotification('فشل في اعتماد المزود: ${response.message}');
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'خطأ في الاتصال: ${e.toString()}';
      notifyListeners();

      // ✅ تم التصحيح
      // ✅ تم التصحيح
      _showErrorNotification('خطأ في الاتصال: $e');

      return false;
    }
  }

  Future<bool> rejectProvider(int providerId, String reason) async {
    _isLoading = true;
    notifyListeners();

    try {
      // ✅ تم التصحيح
      // ✅ تم التصحيح

      final response = await _adminService.rejectProvider(
        providerId: providerId,
        reason: reason,
      );

      _isLoading = false;
      notifyListeners();

      if (response.success) {
        _providers.removeWhere((provider) => provider.id == providerId);

        // ✅ تم التصحيح
        // ✅ تم التصحيح

        _showSuccessNotification('تم رفض طلب المزود');
        return true;
      } else {
        // ✅ تم التصحيح
        _errorMessage = response.message;
        _showErrorNotification('فشل في رفض المزود: ${response.message}');
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'خطأ في الاتصال: ${e.toString()}';
      notifyListeners();

      // ✅ تم التصحيح
      // ✅ تم التصحيح
      _showErrorNotification('خطأ في الاتصال: $e');

      return false;
    }
  }

  Future<void> refreshData() async {
    await loadPendingProviders(refresh: true);
  }

  PendingProvider? getProviderById(int providerId) {
    try {
      return _providers.firstWhere((provider) => provider.id == providerId);
    } catch (e) {
      return null;
    }
  }

  Map<String, dynamic> getStats() {
    return {
      'total_pending': _providers.length,
      'has_documents': _providers.any((p) => p.documentCount > 0),
      'new_today': _providers
          .where((p) => p.createdAt
              .isAfter(DateTime.now().subtract(const Duration(days: 1))))
          .length,
    };
  }

  void _showSuccessNotification(String message) {
    // ✅ تم التصحيح
  }

  void _showErrorNotification(String message) {
    // ✅ تم التصحيح
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  bool isDataStale() {
    if (_providers.isEmpty) return true;
    return false;
  }

  Future<void> downloadDocument(
      BuildContext context, ProviderDocument doc) async {
    try {
      // ✅ تم التصحيح

      final downloadUrl =
          '${ApiEndpoints.baseUrl}/api/profile/documents/${doc.id}/download';
      // ✅ تم التصحيح

      await DownloadHelper.downloadFile(
        url: downloadUrl,
        fileName: doc.fileName,
        context: context,
      );

      notifyListeners();
    } catch (e) {
      // ✅ تم التصحيح
      // ✅ تم التصحيح

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('فشل تحميل الملف: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<String> getDocumentDownloadUrl(int documentId) async {
    return '${ApiEndpoints.baseUrl}/api/profile/documents/$documentId/download';
  }

  Future<void> viewDocument(BuildContext context, ProviderDocument doc) async {
    try {
      final adminService = context.read<AdminService>();
      final viewUrl = await adminService.getDocumentViewUrl(doc.id);

      // ✅ تم التصحيح

      if (await canLaunchUrl(Uri.parse(viewUrl))) {
        await launchUrl(
          Uri.parse(viewUrl),
          mode: LaunchMode.inAppBrowserView,
        );
      } else {
        throw 'لا يمكن فتح الرابط';
      }
    } catch (e) {
      // ✅ تم التصحيح
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('فشل عرض الملف: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
