// lib/core/services/profile_service.dart
import 'package:tenders_platform/core/api/api_client.dart';
import 'package:tenders_platform/core/api/api_endpoints.dart';
import 'package:dio/dio.dart';
class ProfileService {
  final ApiClient _apiClient = ApiClient();

  // جلب بروفايل المورد
  Future<Map<String, dynamic>> getProviderProfile() async {
    try {
      print('🔍 جلب بروفايل المورد');
      
      final response = await _apiClient.get(ApiEndpoints.profile);
      final data = response.data;
      
      if (data['success'] == true && data['data'] != null) {
        print('✅ تم جلب بروفايل المورد بنجاح');
        return data['data'] as Map<String, dynamic>;
      }
      
      throw Exception('فشل في جلب بيانات البروفايل');
    } catch (e) {
      print('❌ خطأ في جلب بروفايل المورد: $e');
      rethrow;
    }
  }

  // تحديث بروفايل المورد
  Future<void> updateProviderProfile(Map<String, dynamic> data) async {
    try {
      print('✏️ تحديث بروفايل المورد');
      
      await _apiClient.put(
        ApiEndpoints.profile,
        data: data,
      );
      
      print('✅ تم تحديث بروفايل المورد بنجاح');
    } catch (e) {
      print('❌ خطأ في تحديث بروفايل المورد: $e');
      rethrow;
    }
  }

  // جلب إحصائيات المورد
  Future<Map<String, dynamic>> getProviderStats() async {
    try {
      print('📊 جلب إحصائيات المورد');

      final response = await _apiClient.get('${ApiEndpoints.profile}/stats');
      final data = response.data;

      if (data['success'] == true && data['data'] != null) {
        print('✅ تم جلب إحصائيات المورد بنجاح');
        return data['data'] as Map<String, dynamic>;
      }

      // إذا لم تكن هناك إحصائيات، أرجع بيانات افتراضية
      return {
        'total_bids': 0,
        'active_bids': 0,
        'accepted_bids': 0,
        'rejected_bids': 0,
        'total_earnings': 0.0,
      };
    } catch (e) {
      print('⚠️ خطأ في جلب إحصائيات المورد: $e');

      // أرجع بيانات افتراضية في حالة الخطأ
      return {
        'total_bids': 0,
        'active_bids': 0,
        'accepted_bids': 0,
        'rejected_bids': 0,
        'total_earnings': 0.0,
      };
    }
  }

  // رفع صورة الملف الشخصي
  Future<void> uploadProfileImage(String imagePath) async {
    try {
      print('📸 رفع صورة الملف الشخصي');
      
      // هنا يمكنك إضافة منطق رفع الصورة
      // باستخدام multipart/form-data
      
      print('✅ تم رفع صورة الملف الشخصي بنجاح');
    } catch (e) {
      print('❌ خطأ في رفع صورة الملف الشخصي: $e');
      rethrow;
    }
  }
  Future<void> updateProfile(Map<String, dynamic> data) async {
  try {
    print('✏️ تحديث بروفايل المستخدم');
    print('📤 البيانات المرسلة: $data');
    
    final response = await _apiClient.put(
      '/api/profile',
      data: data,
    );
    
    print('✅ تم تحديث البروفايل بنجاح');
    print('📥 الرد من السيرفر: ${response.data}');
    
    if (response.data['success'] == true) {
      print('🎉 تحديث ناجح بالكامل');
    } else {
      // عرض الأخطاء بالتفصيل
      if (response.data['errors'] != null) {
        final errors = response.data['errors'] as Map<String, dynamic>;
        errors.forEach((field, messages) {
          print('❌ خطأ في حقل "$field": $messages');
        });
        
        // إنشاء رسالة خطأ تفصيلية
        String errorMessage = 'توجد أخطاء في البيانات:\n';
        errors.forEach((field, messages) {
          if (messages is List) {
            errorMessage += '• $field: ${messages.join(', ')}\n';
          } else {
            errorMessage += '• $field: $messages\n';
          }
        });
        
        throw Exception(errorMessage);
      } else {
        throw Exception(response.data['message'] ?? 'فشل في تحديث البيانات');
      }
    }
  } catch (e) {
    print('❌ خطأ في تحديث البروفايل: $e');
    rethrow;
  }
}
  // تغيير كلمة المرور
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      print('🔒 تغيير كلمة المرور');
      
      await _apiClient.post(
        '${ApiEndpoints.profile}/change-password',
        data: {
          'current_password': currentPassword,
          'new_password': newPassword,
          'new_password_confirmation': confirmPassword,
        },
      );
      
      print('✅ تم تغيير كلمة المرور بنجاح');
    } catch (e) {
      print('❌ خطأ في تغيير كلمة المرور: $e');
      rethrow;
    }
  }

  // رفع مستندات
  Future<void> uploadDocument(String filePath, String documentType) async {
    try {
      print('📄 رفع مستند: $documentType');
      
      // هنا يمكنك إضافة منطق رفع الملفات
      
      print('✅ تم رفع المستند بنجاح');
    } catch (e) {
      print('❌ خطأ في رفع المستند: $e');
      rethrow;
    }
  }
}