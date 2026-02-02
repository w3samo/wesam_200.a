// lib/core/services/auth_service.dart
import 'dart:convert';
import 'package:tenders_platform/core/api/api_client.dart';
import 'package:tenders_platform/core/api/api_endpoints.dart';
import 'package:tenders_platform/core/api/api_response.dart'; // إذا كان لديك هذا الملف
import 'package:tenders_platform/shared/models/user_model.dart';
import 'package:tenders_platform/core/utils/storage.dart';

class AuthService {
  final ApiClient _apiClient = ApiClient();
  final Storage _storage = Storage();

  // ============== الدوال الحالية (القديمة) ==============

  Future<UserModel> registerCompany({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String bankName,
    required String bankAccountNumber,
    required String authorizedPersonName,
    required String authorizedPersonTitle,
  }) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.register,
        data: {
          'name': name,
          'email': email,
          'phone': phone,
          'password': password,
          'password_confirmation': password,
          'type': 'company',
          'bank_name': bankName,
          'bank_account_number': bankAccountNumber,
          'authorized_person_name': authorizedPersonName,
          'authorized_person_title': authorizedPersonTitle,
        },
      );

      final userData = response.data['data'];
      await _saveAuthData(userData);

      return UserModel.fromJson(userData['user']);
    } catch (e) {
      print('Error registering company: $e');
      rethrow;
    }
  }

  Future<UserModel> registerProvider({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String specialization,
  }) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.register,
        data: {
          'name': name,
          'email': email,
          'phone': phone,
          'password': password,
          'password_confirmation': password,
          'type': 'provider',
          'specialization': specialization,
        },
      );

      final userData = response.data['data'];
      await _saveAuthData(userData);

      return UserModel.fromJson(userData['user']);
    } catch (e) {
      print('Error registering provider: $e');
      rethrow;
    }
  }

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.login,
        data: {
          'email': email,
          'password': password,
        },
      );

      final userData = response.data['data'];
      await _saveAuthData(userData);

      return UserModel.fromJson(userData['user']);
    } catch (e) {
      print('Error logging in: $e');
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      await _apiClient.post(ApiEndpoints.logout);
    } catch (e) {
      print('Error logging out: $e');
    } finally {
      await _storage.clearUserData();
    }
  }

  Future<UserModel> getProfile() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.profile);
      return UserModel.fromJson(response.data['data']);
    } catch (e) {
      print('Error fetching profile: $e');
      rethrow;
    }
  }

  Future<UserModel> updateProfile(Map<String, dynamic> profileData) async {
    try {
      final response = await _apiClient.put(
        ApiEndpoints.profile,
        data: profileData,
      );
      return UserModel.fromJson(response.data['data']);
    } catch (e) {
      print('Error updating profile: $e');
      rethrow;
    }
  }

  Future<void> _saveAuthData(Map<String, dynamic> authData) async {
    await _storage.saveToken(authData['token']);
    await _storage.saveUserId(authData['user']['id'].toString());
    await _storage.saveUserType(authData['user']['type']);
    await _storage.saveUserData(jsonEncode(authData['user']));
  }

  Future<bool> isLoggedIn() async {
    final token = await _storage.getToken();
    return token != null && token.isNotEmpty;
  }

  Future<String?> getUserType() async {
    return _storage.getUserType();
  }

  // ============== الدوال الجديدة التي تريد إضافتها ==============

  Future<ApiResponse<Map<String, dynamic>>> loginWithResponse(
      String email,
      String password,
      ) async {
    try {
      final response = await _apiClient.post(
        '/api/login',
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final token = data['access_token'] ?? data['token'];
        final user = data['user'];

        if (token != null) {
          await _storage.setToken(token);
          await _storage.setUserType(user['type'] ?? 'user');
          await _storage.setUserData(json.encode(user));
        }

        return ApiResponse<Map<String, dynamic>>(
          success: true,
          message: data['message'] ?? 'تم تسجيل الدخول بنجاح',
          data: user,
        );
      }

      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: response.data['message'] ?? 'فشل تسجيل الدخول',
      );
    } catch (e) {
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'خطأ في الاتصال: $e',
      );
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> registerWithResponse({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String type,
    String? phone,
    String? companyName,
    String? businessName,
  }) async {
    try {
      final data = {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
        'type': type,
        if (phone != null) 'phone': phone,
        if (type == 'company' && companyName != null)
          'company_name': companyName,
        if (type == 'provider' && businessName != null)
          'business_name': businessName,
      };

      final response = await _apiClient.post(
        '/api/register',
        data: data,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        final token = data['access_token'] ?? data['token'];
        final user = data['user'];

        if (token != null) {
          await _storage.setToken(token);
          await _storage.setUserType(user['type'] ?? 'user');
          await _storage.setUserData(json.encode(user));
        }

        return ApiResponse<Map<String, dynamic>>(
          success: true,
          message: data['message'] ?? 'تم إنشاء الحساب بنجاح',
          data: user,
        );
      }

      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: response.data['message'] ?? 'فشل إنشاء الحساب',
        errors: response.data['errors'],
      );
    } catch (e) {
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'خطأ في الاتصال: $e',
      );
    }
  }

  // دالة تسجيل الخروج المحسنة
  Future<ApiResponse<void>> logoutWithResponse() async {
    try {
      await _apiClient.post('/api/logout');
      await _storage.deleteToken();
      await _storage.deleteUserData();

      return ApiResponse<void>(
        success: true,
        message: 'تم تسجيل الخروج بنجاح',
      );
    } catch (e) {
      await _storage.deleteToken();
      await _storage.deleteUserData();

      return ApiResponse<void>(
        success: true,
        message: 'تم تسجيل الخروج محلياً',
      );
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> getProfileWithResponse() async {
    try {
      final response = await _apiClient.get('/api/profile');

      if (response.statusCode == 200) {
        final data = response.data;
        final user = data['data'] ?? data;

        return ApiResponse<Map<String, dynamic>>(
          success: true,
          message: data['message'] ?? 'تم تحميل الملف الشخصي',
          data: user,
        );
      }

      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: response.data['message'] ?? 'فشل تحميل الملف الشخصي',
      );
    } catch (e) {
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'خطأ في الاتصال: $e',
      );
    }
  }

  Future<bool> isAuthenticated() async {
    final token = await _storage.getToken();
    return token != null;
  }

  // ============== دوال مساعدة ==============

  // دالة للحصول على نوع المستخدم مع القيمة الافتراضية
  Future<String> getUserTypeWithDefault() async {
    final type = await _storage.getUserType();
    return type ?? 'user';
  }

  // دالة للتحقق إذا كان المستخدم هو admin
  Future<bool> isAdmin() async {
    final type = await getUserTypeWithDefault();
    return type == 'admin';
  }

  // دالة للتحقق إذا كان المستخدم هو company
  Future<bool> isCompany() async {
    final type = await getUserTypeWithDefault();
    return type == 'company';
  }

  // دالة للتحقق إذا كان المستخدم هو provider
  Future<bool> isProvider() async {
    final type = await getUserTypeWithDefault();
    return type == 'provider';
  }

  // دالة للحصول على بيانات المستخدم المخزنة
  Future<Map<String, dynamic>?> getUserData() async {
    try {
      final data = await _storage.getUserData();
      if (data != null) {
        return json.decode(data) as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}