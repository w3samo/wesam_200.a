// lib/features/admin/viewmodels/admin_users_viewmodel.dart
import 'package:flutter/material.dart';
import '../services/admin_service.dart';
import '../models/user_model.dart';

class AdminUsersViewModel extends ChangeNotifier {
  final AdminService _adminService = AdminService();

  List<AdminUser> _users = [];
  bool _isLoading = false;
  bool _isLoadingDetails = false;
  String? _errorMessage;
  int _currentPage = 1;
  bool _hasMore = true;
  UserFilter? _currentFilter;

  List<AdminUser> get users => _users;
  bool get isLoading => _isLoading;
  bool get isLoadingDetails => _isLoadingDetails;
  String? get errorMessage => _errorMessage;
  bool get hasMore => _hasMore;

  Future<void> loadUsers({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _users.clear();
      _hasMore = true;
    }

    if (!_hasMore && !refresh) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final response = await _adminService.getUsersList(
      page: _currentPage,
      perPage: 20,
      filter: _currentFilter,
    );

    if (response.success) {
      final newUsers = response.data ?? [];
      _users.addAll(newUsers);
      _hasMore = newUsers.length >= 20;
      _currentPage++;
    } else {
      _errorMessage = response.message;
    }

    _isLoading = false;
    notifyListeners();
  }

  // إضافة دالة loadUserDetails الجديدة
  Future<void> loadUserDetails(int userId) async {
    try {
      _isLoadingDetails = true;
      notifyListeners();

      print('🔄 جلب تفاصيل المستخدم: $userId');

      final response = await _adminService.getUserDetails(userId);

      if (response.success && response.data != null) {
        // تحديث المستخدم في القائمة
        final index = _users.indexWhere((user) => user.id == userId);
        if (index != -1) {
          _users[index] = response.data!;
          print('✅ تم تحديث بيانات المستخدم: ${response.data!.name}');
          print('📊 عدد المناقصات: ${response.data!.tenderCount}');
          print('📊 عدد العروض: ${response.data!.bidCount}');
          notifyListeners();
        }
      } else {
        print('❌ فشل في جلب تفاصيل المستخدم: ${response.message}');
      }
    } catch (e) {
      _errorMessage = 'فشل في تحميل تفاصيل المستخدم';
      print('💥 Error loading user details: $e');
    } finally {
      _isLoadingDetails = false;
      notifyListeners();
    }
  }

  Future<void> applyFilter(UserFilter filter) async {
    _currentFilter = filter;
    await loadUsers(refresh: true);
  }

  Future<void> updateUserStatus({
    required int userId,
    required String status,
    String? notes,
  }) async {
    final response = await _adminService.updateUserStatus(
      userId: userId,
      status: status,
      notes: notes,
    );

    if (response.success) {
      // إعادة تحميل المستخدم بعد تحديث حالته
      await loadUserDetails(userId);
    }

    return;
  }

  void clearFilter() {
    _currentFilter = null;
    loadUsers(refresh: true);
  }
}