// lib/core/utils/storage.dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data' as typed_data; // 🔥 استيراد صحيح

import 'package:dio/dio.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  static const String _providerUserDataKey = 'user_data_provider';
  static const String _companyUserDataKey = 'user_data_company';

  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();

  Future<SharedPreferences> get _prefs async =>
      await SharedPreferences.getInstance();

  Future<void> init() async {
    // يمكنك إضافة أي تهيئة تحتاجها هنا
  }

  // ============== دوال الحصول على البيانات ==============

  Future<String?> getToken() async {
    final secure = await _secureStorage.read(key: _tokenKey);
    if (secure != null && secure.isNotEmpty) return secure;
    // Migrate tokens saved by older builds in SharedPreferences
    // (both historical keys) into secure storage, then erase them.
    final prefs = await _prefs;
    final legacy = prefs.getString(_tokenKey) ?? prefs.getString('auth_token');
    if (legacy != null && legacy.isNotEmpty) {
      await _secureStorage.write(key: _tokenKey, value: legacy);
      await prefs.remove(_tokenKey);
      await prefs.remove('auth_token');
      return legacy;
    }
    return null;
  }

  static Future<void> clearToken() async {
    await _secureStorage.delete(key: _tokenKey);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove('auth_token');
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

  Future<bool> isUserType(String type) async {
    final currentType = await getUserType();
    return currentType == type;
  }

  Future<Map<String, dynamic>?> getUserDataMap() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dataString = prefs.getString(_userDataKey);

      if (dataString != null && dataString.isNotEmpty) {
        final decoded = jsonDecode(dataString);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<void> syncUserTypeWithServer() async {
    try {
      final currentType = await getUserType();
      final apiClient = ApiClient();

      final response = await apiClient.get('/api/profile');
      if (response.statusCode == 200) {
        final serverType = response.data['data']['type'];

        if (currentType != serverType) {
          await setUserType(serverType);
        }
      }
    } catch (e) {
      // Best-effort: failure is intentionally ignored here.
    }
  }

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
    await _secureStorage.write(key: _tokenKey, value: token);
    final prefs = await _prefs;
    await prefs.remove(_tokenKey);
    await prefs.remove('auth_token');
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

    final currentType = await getUserType();
    if (currentType == 'provider') {
      await prefs.setString(_providerUserDataKey, userData);
    } else if (currentType == 'company') {
      await prefs.setString(_companyUserDataKey, userData);
    }
  }

  Future<void> saveUserDataForType(String userType, String userData) async {
    final prefs = await _prefs;
    if (userType == 'provider') {
      await prefs.setString(_providerUserDataKey, userData);
    } else if (userType == 'company') {
      await prefs.setString(_companyUserDataKey, userData);
    }
  }

  Future<String?> getUserDataForType(String userType) async {
    final prefs = await _prefs;
    if (userType == 'provider') {
      return prefs.getString(_providerUserDataKey);
    }
    if (userType == 'company') {
      return prefs.getString(_companyUserDataKey);
    }
    return null;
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
    await clearToken();
  }

  Future<void> deleteUserData() async {
    await clearToken();
    final prefs = await _prefs;
    await prefs.remove(_userDataKey);
    await prefs.remove(_userTypeKey);
    await prefs.remove(_userIdKey);
    await prefs.remove(_originalUserTypeKey);
    await prefs.remove(_switchRequestKey);
    await prefs.remove(_providerUserDataKey);
    await prefs.remove(_companyUserDataKey);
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
    await _secureStorage.delete(key: _tokenKey);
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

  Future<void> clearTokenOnly() async {
    await clearToken();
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
        // Best-effort: failure is intentionally ignored here.
      }
    }
  }

  Future<int?> getUserIntId() async {
    try {
      final userData = await getUserDataMap();
      if (userData != null) {
        final id = userData['id'];
        if (id is int) return id;
        if (id is String) return int.tryParse(id);
        if (id is num) return id.toInt();
      }

      // محاولة بديلة من userId المخزن
      final userIdString = await getUserId();
      if (userIdString != null) {
        return int.tryParse(userIdString);
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>> getUserProfile() async {
    final userData = await getUserDataMap() ?? {};
    return {
      'id': await getUserIntId(),
      'name': await getUserName(),
      'type': await getUserType(),
      'original_type': await getOriginalUserType(),
      'is_switched': await isSwitchedUser(),
      ...userData,
    };
  }

  Future<void> saveUserName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', name);
  }

  Future<String?> getUserName() async {
    try {
      final userData = await getUserDataMap();
      if (userData != null) {
        // محاولة أسماء مختلفة
        return userData['name']?.toString() ??
            userData['username']?.toString() ??
            userData['full_name']?.toString() ??
            userData['email']?.toString() ??
            'مستخدم';
      }
      return 'مستخدم';
    } catch (e) {
      return 'مستخدم';
    }
  }

  // 🔥 دالة جديدة لفتح الملف بعد تنزيله
  static Future<void> openFile(String filePath) async {
    try {
      await OpenFilex.open(filePath);
    } catch (e) {
      throw Exception('تعذر فتح الملف: $e');
    }
  }

  // 🔥 دالة للتحقق من صلاحيات التخزين
  static Future<bool> requestStoragePermission() async {
    // على Web ليس مطلوباً
    if (!Platform.isAndroid && !Platform.isIOS) {
      return true;
    }

    if (Platform.isAndroid) {
      final status = await Permission.storage.request();
      return status.isGranted;
    }
    return true; // على iOS
  }

  // 🔥 دالة لحفظ الملف مع اختيار المكان - محدثة للـ Web
  static Future<String?> saveFileWithPicker(
    typed_data.Uint8List bytes, // 🔥 استخدام typed_data.Uint8List
    String fileName,
  ) async {
    try {
      // على Web، لا يمكننا الوصول إلى نظام الملفات مباشرة
      if (Platform.isAndroid || Platform.isIOS) {
        final directory = await getApplicationDocumentsDirectory();
        final filePath = '${directory.path}/$fileName';
        final file = File(filePath);

        await file.writeAsBytes(bytes);
        return filePath;
      } else {
        // على Web، يمكننا استخدام التنزيل أو التخزين المؤقت
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  // 🔥 دالة لتنزيل الملف من رابط مباشر - محدثة للـ Web
  static Future<String?> downloadFromUrl(
    String url,
    String fileName,
    String? authToken,
  ) async {
    try {
      final dio = Dio();

      if (authToken != null) {
        dio.options.headers['Authorization'] = 'Bearer $authToken';
      }

      // على Web، يمكننا استخدام التنزيل المباشر
      if (Platform.isAndroid || Platform.isIOS) {
        final directory = await getApplicationDocumentsDirectory();
        final filePath = '${directory.path}/$fileName';
        await dio.download(url, filePath);
        return filePath;
      } else {
        // على Web، نعيد الرابط فقط
        return url;
      }
    } catch (e) {
      return null;
    }
  }
}
