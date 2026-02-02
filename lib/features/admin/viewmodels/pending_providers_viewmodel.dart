import 'package:flutter/material.dart';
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
  final Map<int, int> _providerDocumentsCount = {}; // cache لعدد المستندات

// دالة لجلب عدد المستندات لمزود محدد
  Future<int> getProviderDocumentsCount(int providerId) async {
    // إذا كان لدينا القيمة في الكاش، أرجعها
    if (_providerDocumentsCount.containsKey(providerId)) {
      return _providerDocumentsCount[providerId]!;
    }

    try {
      print('📊 جلب عدد مستندات للمزود ID: $providerId');
      final response = await _adminService.getProviderDocuments(providerId);

      if (response.success && response.data != null) {
        int count = 0;

        // البحث عن documents_count في الاستجابة
        if (response.data is Map && (response.data as Map).containsKey('documents_count')) {
          count = (response.data as Map)['documents_count'] as int;
        }
        // أو إذا كان data عبارة عن مصفوفة
        else if (response.data is List) {
          count = (response.data as List).length;
        }

        // تخزين في الكاش
        _providerDocumentsCount[providerId] = count;
        print('✅ عدد مستندات المزود $providerId: $count');

        return count;
      }
    } catch (e) {
      print('❌ خطأ في جلب عدد المستندات: $e');
    }

    return 0;
  }

  // تحديث loadPendingProviders لجلب عدد المستندات للجميع
  Future<void> loadPendingProviders({bool refresh = false}) async {
    _isLoading = true;
    _errorMessage = null;

    if (refresh) {
      _providers.clear();
      _providerDocumentsCount.clear(); // مسح الكاش
    }

    notifyListeners();

    try {
      print('🔄 بدء تحميل المزودين بانتظار المراجعة...');
      final response = await _adminService.getPendingProviders();

      if (response.success) {
        _providers = response.data ?? [];
        print('✅ تم تحميل ${_providers.length} مزود بانتظار المراجعة');

        // جلب عدد المستندات لكل مزود
        await _loadAllDocumentsCounts();

        if (_providers.isEmpty) {
          _errorMessage = 'لا توجد طلبات مراجعة حالياً';
        }
      } else {
        _errorMessage = response.message ?? 'فشل في تحميل المزودين';
        print('❌ $errorMessage');
      }
    } catch (e, stackTrace) {
      _errorMessage = 'خطأ في الاتصال: ${e.toString()}';
      print('💥 خطأ في loadPendingProviders: $e');
      print('📄 Stack trace: $stackTrace');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadAllDocumentsCounts() async {
    // جلب عدد المستندات لكل مزود بشكل متوازي
    final futures = _providers.map((provider) async {
      final count = await getProviderDocumentsCount(provider.id);
      print('📋 المزود ${provider.businessName} (ID: ${provider.id}): $count مستند');
    }).toList();

    await Future.wait(futures);
  }

  // دالة للحصول على عدد مستندات مزود معين
  int getDocumentsCountForProvider(int providerId) {
    return _providerDocumentsCount[providerId] ?? 0;
  }

  Future<void> loadProviderDocuments(int userId) async {  // تغيير المتغير
    _isLoading = true;
    _errorMessage = null;
    _documents.clear();
    notifyListeners();

    try {
      print('🔄 بدء تحميل مستندات المستخدم ID: $userId...');
      final response = await _adminService.getProviderDocuments(userId);  // تمرير userId

      if (response.success) {
        _documents = response.data ?? [];
        print('✅ تم تحميل ${_documents.length} مستند للمستخدم ID: $userId');

        if (_documents.isEmpty) {
          _errorMessage = 'لا توجد مستندات مرفوعة';
        }
      } else {
        _errorMessage = response.message ?? 'فشل في تحميل المستندات';
        print('❌ $errorMessage');
      }
    } catch (e, stackTrace) {
      _errorMessage = 'خطأ في الاتصال: ${e.toString()}';
      print('💥 خطأ في loadProviderDocuments: $e');
      print('📄 Stack trace: $stackTrace');
    }

    _isLoading = false;
    notifyListeners();
  }
  Future<bool> approveProvider(int providerId, {String? notes}) async {
    _isLoading = true;
    notifyListeners();

    try {
      print('🔄 بدء اعتماد المزود ID: $providerId...');
      if (notes != null) {
        print('📝 ملاحظات الاعتماد: $notes');
      }

      final response = await _adminService.approveProvider(
        providerId,
        notes: notes,
      );

      _isLoading = false;
      notifyListeners();

      if (response.success) {
        // إزالة المزود من القائمة
        _providers.removeWhere((provider) => provider.id == providerId);

        print('✅ تم اعتماد المزود ID: $providerId بنجاح');
        print('📋 رسالة الرد: ${response.message}');

        // إرسال إشعار للمستخدم إذا لزم الأمر
        _showSuccessNotification('تم اعتماد المزود بنجاح');

        return true;
      } else {
        print('❌ فشل اعتماد المزود: ${response.message}');
        _errorMessage = response.message;
        _showErrorNotification('فشل في اعتماد المزود: ${response.message}');
        return false;
      }
    } catch (e, stackTrace) {
      _isLoading = false;
      _errorMessage = 'خطأ في الاتصال: ${e.toString()}';
      notifyListeners();

      print('💥 خطأ في approveProvider: $e');
      print('📄 Stack trace: $stackTrace');
      _showErrorNotification('خطأ في الاتصال: $e');

      return false;
    }
  }

  Future<bool> rejectProvider(int providerId, String reason) async {
    _isLoading = true;
    notifyListeners();

    try {
      print('🔄 بدء رفض المزود ID: $providerId...');
      print('📝 سبب الرفض: $reason');

      final response = await _adminService.rejectProvider(
        providerId: providerId,
        reason: reason,
      );

      _isLoading = false;
      notifyListeners();

      if (response.success) {
        // إزالة المزود من القائمة
        _providers.removeWhere((provider) => provider.id == providerId);

        print('✅ تم رفض المزود ID: $providerId بنجاح');
        print('📋 رسالة الرد: ${response.message}');

        _showSuccessNotification('تم رفض طلب المزود');
        return true;
      } else {
        print('❌ فشل رفض المزود: ${response.message}');
        _errorMessage = response.message;
        _showErrorNotification('فشل في رفض المزود: ${response.message}');
        return false;
      }
    } catch (e, stackTrace) {
      _isLoading = false;
      _errorMessage = 'خطأ في الاتصال: ${e.toString()}';
      notifyListeners();

      print('💥 خطأ في rejectProvider: $e');
      print('📄 Stack trace: $stackTrace');
      _showErrorNotification('خطأ في الاتصال: $e');

      return false;
    }
  }

  // دالة مساعدة لإعادة التحميل
  Future<void> refreshData() async {
    await loadPendingProviders(refresh: true);
  }

  // دالة مساعدة للبحث عن مزود معين
  PendingProvider? getProviderById(int providerId) {
    try {
      return _providers.firstWhere((provider) => provider.id == providerId);
    } catch (e) {
      return null;
    }
  }

  // دالة مساعدة للحصول على إحصائيات
  Map<String, dynamic> getStats() {
    return {
      'total_pending': _providers.length,
      'has_documents': _providers.any((p) => p.documentCount > 0),
      'new_today': _providers
          .where((p) => p.createdAt.isAfter(DateTime.now().subtract(const Duration(days: 1))))
          .length,
    };
  }

  // دوال مساعدة للإشعارات (يمكن استخدامها مع context في الـ UI)
  void _showSuccessNotification(String message) {
    debugPrint('✅ $message');
    // يمكن إضافة منطق لإظهار SnackBar هنا إذا كان context متاحاً
  }

  void _showErrorNotification(String message) {
    debugPrint('❌ $message');
    // يمكن إضافة منطق لإظهار SnackBar هنا إذا كان context متاحاً
  }

  // دالة لمسح الأخطاء
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // دالة للتأكد من أن البيانات محدثة
  bool isDataStale() {
    if (_providers.isEmpty) return true;
    // يمكن إضافة منطق للتحقق من تاريخ آخر تحديث
    return false;
  }
}