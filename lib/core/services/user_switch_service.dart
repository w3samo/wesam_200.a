// lib/core/services/user_switch_service.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:tenders_platform/core/api/api_client.dart';
import 'package:tenders_platform/core/api/api_endpoints.dart';
import 'package:tenders_platform/core/utils/storage.dart';

import '../constants/colors.dart';

class UserSwitchService {
  final ApiClient _apiClient = ApiClient();
  final Storage _storage = Storage();

  // طلب التحويل إلى نوع مستخدم مختلف
  Future<Map<String, dynamic>> requestUserTypeSwitch(
      String targetUserType) async {
    try {
      // جلب نوع المستخدم الحالي
      final currentType = await _storage.getUserType();
      final userData = await _storage.getUserData();
      final userMap = userData != null ? jsonDecode(userData) : {};

      // إرسال الطلب إلى الخادم
      final response = await _apiClient.post(
        ApiEndpoints.switchUserType,
        data: {
          'user_id': userMap['id'],
          'current_user_type': currentType,
          'target_user_type': targetUserType,
          'requested_at': DateTime.now().toIso8601String(),
        },
      );

      final data = response.data;

      if (data['success'] == true) {
        // حفظ طلب التحويل محلياً
        await _storage.saveSwitchRequest({
          'target_user_type': targetUserType,
          'requested_at': DateTime.now().toIso8601String(),
          'status': 'pending',
          'request_id': data['data']['request_id'],
        });

        return {
          'success': true,
          'message': 'تم إرسال طلب التحويل بنجاح',
          'request_id': data['data']['request_id'],
        };
      } else {
        throw Exception(data['message'] ?? 'فشل في إرسال طلب التحويل');
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'تعذر إرسال طلب التحويل: $e',
      };
    }
  }

  // التحقق من حالة طلب التحويل
  Future<Map<String, dynamic>> checkSwitchRequestStatus() async {
    try {
      final request = await _storage.getSwitchRequest();
      if (request == null) {
        return {
          'success': false,
          'message': 'لا يوجد طلب تحويل',
          'has_request': false,
        };
      }

      final response = await _apiClient.get(
        '${ApiEndpoints.switchRequestStatus}/${request['request_id']}',
      );

      final data = response.data;

      if (data['success'] == true) {
        // تحديث حالة الطلب محلياً
        await _storage.saveSwitchRequest({
          ...request,
          'status': data['data']['status'],
          'updated_at': DateTime.now().toIso8601String(),
        });

        return {
          'success': true,
          'has_request': true,
          'status': data['data']['status'],
          'request_data': data['data'],
        };
      }

      return {
        'success': false,
        'message': 'فشل في جلب حالة الطلب',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'تعذر التحقق من حالة الطلب',
      };
    }
  }

  // تحويل نوع المستخدم مباشرة (بدون انتظار موافقة)
  Future<Map<String, dynamic>> switchUserTypeDirectly(
      String targetUserType) async {
    try {
      final previousUserType = await _storage.getUserType();
      final userData = await _storage.getUserData();
      final userMap = userData != null ? jsonDecode(userData) : {};

      if (previousUserType != null && userData != null) {
        await _storage.saveUserDataForType(previousUserType, userData);
      }

      // حفظ النوع الجديد مؤقتاً
      await _storage.setUserType(targetUserType);

      final response = await _apiClient.post(
        ApiEndpoints.switchUserTypeDirect,
        data: {
          'user_id': userMap['id'],
          'new_user_type': targetUserType,
        },
      );

      final data = response.data;

      if (data['success'] == true) {
        final targetSnapshot =
            await _storage.getUserDataForType(targetUserType);
        final targetMap =
            targetSnapshot != null ? jsonDecode(targetSnapshot) : {};

        // تحديث بيانات المستخدم مع النوع الجديد
        final updatedUserData = {
          ...targetMap,
          ...userMap,
          'user_type': targetUserType,
          'type': targetUserType,
          'is_switched': true,
          'original_user_type': await _storage.getOriginalUserType(),
        };

        await _storage.saveUserData(jsonEncode(updatedUserData));

        return {
          'success': true,
          'message': 'تم تحويل نوع المستخدم بنجاح',
          'user_type': targetUserType,
        };
      } else {
        // استعادة النوع القديم في حالة الفشل
        if (previousUserType != null) {
          await _storage.setUserType(previousUserType);
        } else {
          await _storage.restoreOriginalUserType();
        }
        throw Exception(data['message'] ?? 'فشل في تحويل نوع المستخدم');
      }
    } catch (e) {
      // استعادة النوع القديم
      await _storage.restoreOriginalUserType();
      return {
        'success': false,
        'message': 'تعذر تحويل نوع المستخدم: $e',
      };
    }
  }

  // العودة إلى النوع الأصلي
  Future<Map<String, dynamic>> revertToOriginalType() async {
    try {
      final originalType = await _storage.getOriginalUserType();
      if (originalType == null) {
        return {
          'success': false,
          'message': 'لا يوجد نوع أصلي محفوظ',
        };
      }

      // إعادة تعيين النوع الأصلي
      await _storage.restoreOriginalUserType();

      // إرسال إشعار إلى الخادم
      final userData = await _storage.getUserData();
      final userMap = userData != null ? jsonDecode(userData) : {};

      await _apiClient.post(
        ApiEndpoints.revertUserType,
        data: {
          'user_id': userMap['id'],
          'original_user_type': originalType,
        },
      );

      // تحديث بيانات المستخدم
      final originalSnapshot = await _storage.getUserDataForType(originalType);
      final originalMap =
          originalSnapshot != null ? jsonDecode(originalSnapshot) : {};
      final updatedUserData = {
        ...originalMap,
        ...userMap,
        'user_type': originalType,
        'type': originalType,
        'is_switched': false,
      };

      await _storage.saveUserData(jsonEncode(updatedUserData));

      // مسح طلب التحويل
      await _storage.clearSwitchRequest();

      return {
        'success': true,
        'message': 'تم العودة إلى النوع الأصلي',
        'user_type': originalType,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'تعذر العودة إلى النوع الأصلي: $e',
      };
    }
  }

  // الحصول على أنواع التحويل المتاحة
  Future<List<Map<String, dynamic>>> getAvailableSwitches() async {
    final currentType = await _storage.getUserType();
    final switches = <Map<String, dynamic>>[];

    if (currentType == 'provider') {
      switches.add({
        'type': 'company',
        'title': 'التحول إلى طالب خدمة',
        'description': 'عرض خدماتك على طالبي الخدمة الأخرى',
        'icon': Icons.business,
        'color': AppColors.secondary,
      });
    } else if (currentType == 'company') {
      switches.add({
        'type': 'provider',
        'title': 'التحول إلى مزود خدمة',
        'description': 'العثور على خدمات لمشروعك',
        'icon': Icons.engineering,
        'color': AppColors.primary,
      });
    }

    return switches;
  }

  // التحقق من صلاحية التحويل
  Future<bool> canSwitchTo(String targetUserType) async {
    try {
      final response = await _apiClient.get(
        '${ApiEndpoints.canSwitchUserType}?target_type=$targetUserType',
      );

      final data = response.data;
      return data['success'] == true && data['data']['can_switch'] == true;
    } catch (e) {
      return false;
    }
  }
}
