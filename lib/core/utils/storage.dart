// lib/core/utils/storage.dart
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import 'package:tenders_platform/core/api/api_client.dart';

class Storage {
  static final Storage _instance = Storage._internal();
  factory Storage() => _instance;
  Storage._internal();

  // مفاتيح التخزين
  static const String _tokenKey = 'token';
  static const String _userIdKey = 'user_id';
  static const String _userDataKey = 'user_data';
  static const String _userTypeKey = 'user_type';
  static const String _originalUserTypeKey = 'original_user_type';
  static const String _switchRequestKey = 'switch_request';

  Future<SharedPreferences> get _prefs async => await SharedPreferences.getInstance();

  Future<void> init() async {
    // يمكنك إضافة أي تهيئة تحتاجها هنا
  }

  // ============== دوال الحصول على البيانات ==============

  Future<String?> getToken() async {
    final prefs = await _prefs;
    return prefs.getString(_tokenKey);
  }

  Future<String?> getUserId() async {
    final prefs = await _prefs;
    return prefs.getString(_userIdKey);
  }

  Future<String?> getUserType() async {
    final prefs = await _prefs;
    return prefs.getString(_userTypeKey);
  }

  Future<String?> getUserData() async {
    final prefs = await _prefs;
    return prefs.getString(_userDataKey);
  }

  Future<String?> getOriginalUserType() async {
    final prefs = await _prefs;
    return prefs.getString(_originalUserTypeKey);
  }

  // ============== دوال حفظ البيانات ==============
// في storage.dart - إضافة دالة للتحقق من نوع المستخدم الحالي
  Future<bool> isUserType(String type) async {
    final currentType = await getUserType();
    return currentType == type;
  }
// في storage.dart - إصلاح دالة getUserData
  Future<Map<String, dynamic>?> getUserDataMap() async {
    try {
      final dataString = await getUserData();
      if (dataString != null && dataString.isNotEmpty) {
        final decoded = jsonDecode(dataString);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
      }
      return null;
    } catch (e) {
      print('❌ خطأ في تحليل بيانات المستخدم: $e');
      return null;
    }
  }

// دالة مساعدة للتأكد من التحديث المتزامن
  Future<void> syncUserTypeWithServer() async {
    try {
      final currentType = await getUserType();
      final apiClient = ApiClient();

      final response = await apiClient.get('/api/profile');
      if (response.statusCode == 200) {
        final serverType = response.data['data']['type'];

        if (currentType != serverType) {
          print('🔄 مزامنة نوع المستخدم: $currentType -> $serverType');
          await setUserType(serverType);
        }
      }
    } catch (e) {
      print('⚠️ لا يمكن المزامنة مع الخادم: $e');
    }
  }
// إضافة دالة للحصول على معلومات كاملة
  Future<Map<String, dynamic>> getUserFullInfo() async {
    final userData = await getUserData();
    final currentType = await getUserType();
    final originalType = await getOriginalUserType();

    return {
      'current_type': currentType,
      'original_type': originalType,
      'is_switched': currentType != originalType && originalType != null,
      'user_data': userData != null ? jsonDecode(userData) : {},
      'has_token': (await getToken()) != null,
    };
  }
  Future<void> saveToken(String token) async {
    final prefs = await _prefs;
    await prefs.setString(_tokenKey, token);
  }

  Future<void> saveUserId(String userId) async {
    final prefs = await _prefs;
    await prefs.setString(_userIdKey, userId);
  }

  Future<void> saveUserType(String userType) async {
    final prefs = await _prefs;
    await prefs.setString(_userTypeKey, userType);

    // إذا لم يكن هناك نوع أصلي محفوظ، احفظه كنوع أصلي
    if (await getOriginalUserType() == null) {
      await prefs.setString(_originalUserTypeKey, userType);
    }
  }

  Future<void> saveUserData(String userData) async {
    final prefs = await _prefs;
    await prefs.setString(_userDataKey, userData);
  }

  // ============== دوال جديدة تحتاجها ==============

  Future<void> setToken(String token) async {
    await saveToken(token);
  }

  Future<void> setUserType(String type) async {
    await saveUserType(type);
  }

  Future<void> setUserData(String data) async {
    await saveUserData(data);
  }

  Future<void> setOriginalUserType(String userType) async {
    final prefs = await _prefs;
    await prefs.setString(_originalUserTypeKey, userType);
  }

  // ============== دوال إدارة تحويل نوع الحساب ==============

  Future<void> saveSwitchRequest(Map<String, dynamic> request) async {
    final prefs = await _prefs;
    await prefs.setString(_switchRequestKey, jsonEncode(request));
  }

  Future<Map<String, dynamic>?> getSwitchRequest() async {
    final prefs = await _prefs;
    final request = prefs.getString(_switchRequestKey);
    if (request != null) {
      return jsonDecode(request);
    }
    return null;
  }

  Future<void> clearSwitchRequest() async {
    final prefs = await _prefs;
    await prefs.remove(_switchRequestKey);
  }

  Future<bool> isSwitchedUser() async {
    final currentType = await getUserType();
    final originalType = await getOriginalUserType();
    return currentType != originalType && originalType != null;
  }

  Future<void> restoreOriginalUserType() async {
    final originalType = await getOriginalUserType();
    if (originalType != null) {
      await setUserType(originalType);
    }
  }

  // ============== دوال حذف البيانات ==============

  Future<void> deleteToken() async {
    final prefs = await _prefs;
    await prefs.remove(_tokenKey);
  }

  Future<void> deleteUserData() async {
    final prefs = await _prefs;
    await prefs.remove(_userDataKey);
    await prefs.remove(_userTypeKey);
    await prefs.remove(_userIdKey);
    await prefs.remove(_originalUserTypeKey);
    await prefs.remove(_switchRequestKey);
  }

  // ============== دوال التحقق ==============

  Future<bool> isAdmin() async {
    final userType = await getUserType();
    return userType == 'admin';
  }

  Future<bool> isCompany() async {
    final userType = await getUserType();
    return userType == 'company';
  }

  Future<bool> isProvider() async {
    final userType = await getUserType();
    return userType == 'provider';
  }

  Future<bool> isServiceSeeker() async {
    final userType = await getUserType();
    return userType == 'seeker' || userType == 'service_seeker';
  }

  // ============== دوال عامة ==============

  Future<void> setString(String key, String value) async {
    final prefs = await _prefs;
    await prefs.setString(key, value);
  }

  Future<String?> getString(String key) async {
    final prefs = await _prefs;
    return prefs.getString(key);
  }

  Future<void> setBool(String key, bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(key, value);
  }

  Future<bool?> getBool(String key) async {
    final prefs = await _prefs;
    return prefs.getBool(key);
  }

  Future<void> setInt(String key, int value) async {
    final prefs = await _prefs;
    await prefs.setInt(key, value);
  }

  Future<int?> getInt(String key) async {
    final prefs = await _prefs;
    return prefs.getInt(key);
  }

  Future<void> remove(String key) async {
    final prefs = await _prefs;
    await prefs.remove(key);
  }

  Future<void> clear() async {
    final prefs = await _prefs;
    await prefs.clear();
  }

  Future<void> clearAll() async {
    await clear();
  }

  Future<void> clearUserData() async {
    await deleteUserData();
  }

  // ============== دوال مساعدة إضافية ==============

  Future<void> switchUserType(String newUserType) async {
    final currentType = await getUserType();
    final originalType = await getOriginalUserType();

    // إذا لم يكن هناك نوع أصلي محفوظ، احفظ النوع الحالي كنوع أصلي
    if (originalType == null && currentType != null) {
      await setOriginalUserType(currentType);
    }

    // حفظ النوع الجديد
    await setUserType(newUserType);
  }

  Future<bool> canSwitchBackToOriginal() async {
    final originalType = await getOriginalUserType();
    return originalType != null;
  }

  Future<Map<String, String>> getUserInfo() async {
    return {
      'token': await getToken() ?? '',
      'user_id': await getUserId() ?? '',
      'user_type': await getUserType() ?? '',
      'original_user_type': await getOriginalUserType() ?? '',
    };
  }
  // في lib/core/utils/storage.dart - أضف هذه الدالة
  Future<void> clearTokenOnly() async {
    final prefs = await _prefs;
    await prefs.remove(_tokenKey);
    // لا تمسح type أو original_type
  }

  Future<void> updateUserTypeInStorage(String newType) async {
    final prefs = await _prefs;

    // تحديث user_type فقط
    await prefs.setString(_userTypeKey, newType);

    // تحديث بيانات المستخدم إذا كانت موجودة
    final userDataString = prefs.getString(_userDataKey);
    if (userDataString != null && userDataString.isNotEmpty) {
      try {
        final userMap = jsonDecode(userDataString);
        userMap['user_type'] = newType;
        userMap['type'] = newType;
        await prefs.setString(_userDataKey, jsonEncode(userMap));
      } catch (e) {
        print('⚠️ خطأ في تحديث بيانات المستخدم: $e');
      }
    }
  }
}