// lib/core/services/profile_service.dart
import 'package:tenders_platform/core/api/api_client.dart';
import 'package:tenders_platform/core/api/api_endpoints.dart';

class ProfileService {
  final ApiClient _apiClient = ApiClient();

  // جلب بروفايل مزود الخدمة
  Future<Map<String, dynamic>> getProviderProfile() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.profile);
      final data = response.data;

      if (data['success'] == true && data['data'] != null) {
        return data['data'] as Map<String, dynamic>;
      }

      throw Exception('فشل في جلب بيانات البروفايل');
    } catch (e) {
      rethrow;
    }
  }

  // تحديث بروفايل مزود الخدمة
  Future<void> updateProviderProfile(Map<String, dynamic> data) async {
    try {
      await _apiClient.put(
        ApiEndpoints.profile,
        data: data,
      );
    } catch (e) {
      rethrow;
    }
  }

  // جلب إحصائيات مزود الخدمة
  Future<Map<String, dynamic>> getProviderStats() async {
    try {
      final response = await _apiClient.get('${ApiEndpoints.profile}/stats');
      final data = response.data;

      if (data['success'] == true && data['data'] != null) {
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
      // هنا يمكنك إضافة منطق رفع الصورة
      // باستخدام multipart/form-data
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.put(
        '/api/profile',
        data: data,
      );

      if (response.data['success'] == true) {
      } else {
        // عرض الأخطاء بالتفصيل
        if (response.data['errors'] != null) {
          final errors = response.data['errors'] as Map<String, dynamic>;
          errors.forEach((field, messages) {});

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
      await _apiClient.post(
        '${ApiEndpoints.profile}/change-password',
        data: {
          'current_password': currentPassword,
          'new_password': newPassword,
          'new_password_confirmation': confirmPassword,
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  // رفع مستندات
  Future<void> uploadDocument(String filePath, String documentType) async {
    try {
      // هنا يمكنك إضافة منطق رفع الملفات
    } catch (e) {
      rethrow;
    }
  }
}
