import 'dart:convert';
import 'package:dio/dio.dart'; // تأكد من استيراد Dio
import 'package:tenders_platform/core/api/api_client.dart';
import 'package:tenders_platform/core/api/api_endpoints.dart';

class AuthRepository {
  final ApiClient _apiClient = ApiClient();

  // تسجيل الدخول الحقيقي
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      print('🔄 إرسال طلب تسجيل الدخول إلى: ${ApiEndpoints.login}');
      print('📧 البريد: $email');
      
      final response = await _apiClient.post(
        ApiEndpoints.login,
        data: {
          'email': email,
          'password': password,
        },
      );
      
      print('✅ استجابة تسجيل الدخول: ${response.data}');
      return response.data;
    } catch (e) {
      print('❌ خطأ في تسجيل الدخول: $e');
      if (e is DioException) { // تم تصحيح الاسم
        print('📊 تفاصيل الخطأ:');
        print('   Status: ${e.response?.statusCode}');
        print('   Response: ${e.response?.data}');
        print('   URL: ${e.requestOptions.uri}');
      }
      rethrow;
    }
  }

  // إنشاء حساب حقيقي
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
    required String type,
    String? bankName,
    String? bankAccountNumber,
    String? authorizedPersonName,
    String? authorizedPersonTitle,
    String? specialization,
  }) async {
    try {
      print('🔄 إرسال طلب إنشاء حساب إلى: ${ApiEndpoints.register}');
      print('👤 نوع المستخدم: $type');
      
      // بناء بيانات التسجيل
      Map<String, dynamic> registerData = {
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
        'password_confirmation': passwordConfirmation,
        'type': type,
      };

      // إضافة بيانات إضافية حسب نوع المستخدم
      if (type == 'company') {
        registerData.addAll({
          'bank_name': bankName ?? '',
          'bank_account_number': bankAccountNumber ?? '',
          'authorized_person_name': authorizedPersonName ?? '',
          'authorized_person_title': authorizedPersonTitle ?? '',
        });
      } else if (type == 'provider') {
        registerData.addAll({
          'specialization': specialization ?? 'other',
        });
      }

      print('📦 بيانات التسجيل: $registerData');
      
      final response = await _apiClient.post(
        ApiEndpoints.register,
        data: registerData,
      );
      
      print('✅ استجابة إنشاء الحساب: ${response.data}');
      return response.data;
    } catch (e) {
      print('❌ خطأ في إنشاء الحساب: $e');
      if (e is DioException) { // تم تصحيح الاسم
        print('📊 تفاصيل الخطأ:');
        print('   Status: ${e.response?.statusCode}');
        print('   Response: ${e.response?.data}');
        print('   URL: ${e.requestOptions.uri}');
      }
      rethrow;
    }
  }

  // الحصول على الملف الشخصي
  Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.profile);
      return response.data;
    } catch (e) {
      print('خطأ في جلب الملف الشخصي: $e');
      rethrow;
    }
  }

  // تسجيل الخروج
  Future<void> logout() async {
    try {
      await _apiClient.post(ApiEndpoints.logout);
    } catch (e) {
      print('خطأ في تسجيل الخروج: $e');
      rethrow;
    }
  }
}