// lib/features/profile/data/company_profile_repository.dart
import 'package:tenders_platform/core/services/auth_service.dart';
import 'package:tenders_platform/core/services/profile_service.dart';
import 'package:tenders_platform/shared/models/user_model.dart';

class CompanyProfileRepository {
  final AuthService _authService = AuthService();
  final ProfileService _profileService = ProfileService();

  // جلب بيانات طالب الخدمة
  Future<UserModel> getCompanyProfile() async {
    try {
      return await _authService.getProfile();
    } catch (e) {
      rethrow;
    }
  }

  // تحديث بيانات طالب الخدمة
  Future<UserModel> updateCompanyProfile(Map<String, dynamic> data) async {
    try {
      return await _authService.updateProfile(data);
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
      await _profileService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );
    } catch (e) {
      rethrow;
    }
  }

  // جلب إحصائيات طالب الخدمة
  Future<Map<String, dynamic>> getCompanyStats() async {
    try {
      // يمكن تعديل ProfileService ليدعم طالبي الخدمة أيضاً
      return await _profileService.getProviderStats();
    } catch (e) {
      return {
        'total_tenders': 0,
        'active_tenders': 0,
        'completed_tenders': 0,
        'total_spent': 0.0,
      };
    }
  }

  // رفع صورة الشعار
  Future<void> uploadCompanyLogo(String imagePath) async {
    try {
      await _profileService.uploadProfileImage(imagePath);
    } catch (e) {
      rethrow;
    }
  }

  // رفع مستندات طالب الخدمة
  Future<void> uploadCompanyDocument(
      String filePath, String documentType) async {
    try {
      await _profileService.uploadDocument(filePath, documentType);
    } catch (e) {
      rethrow;
    }
  }
}
