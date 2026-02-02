// lib/features/auth/presentation/pages/login_page.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/constants/strings.dart';
import 'package:tenders_platform/core/services/user_switch_service.dart'; // أضف هذا
import 'package:tenders_platform/core/utils/storage.dart';
import 'package:tenders_platform/core/utils/validators.dart';
import 'package:tenders_platform/features/auth/data/auth_repository.dart';
import 'package:tenders_platform/features/auth/presentation/widgets/auth_form_field.dart';
import 'package:tenders_platform/shared/widgets/buttons/primary_button.dart';
import 'package:tenders_platform/shared/widgets/logo_header.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;

  // استخدم الـ Repository الحقيقي
  final AuthRepository _authRepository = AuthRepository();
  final Storage _storage = Storage();
  final UserSwitchService _switchService = UserSwitchService(); // أضف هذا

  void _login() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        print('🔐 بدء عملية تسجيل الدخول...');

        // استدعاء الـ API الحقيقي
        final response = await _authRepository.login(
          email: _emailController.text,
          password: _passwordController.text,
        );

        if (response['success'] == true) {
          // حفظ التوكن والبيانات
          final token = response['data']['token'];
          final user = response['data']['user'];

          await _storage.saveToken(token);
          await _storage.saveUserId(user['id'].toString());
          await _storage.saveUserData(jsonEncode(user));

          print('✅ تم حفظ التوكن: ${token.substring(0, 20)}...');
          print('✅ بيانات المستخدم:');
          print('   - نوع المستخدم: ${user['type']}');
          print('   - ID المستخدم: ${user['id']}');
          print('   - الاسم: ${user['name']}');
          print('   - البريد: ${user['email']}');

          // التعامل مع نوع المستخدم (مع دعم التحويل)
          await _handleUserTypeAfterLogin(user);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('تم تسجيل الدخول بنجاح'),
              backgroundColor: AppColors.success,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response['message'] ?? 'فشل تسجيل الدخول'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      } catch (e) {
        print('❌ خطأ كامل في تسجيل الدخول: $e');

        String errorMessage = 'فشل تسجيل الدخول';

        if (e.toString().contains('SocketException') ||
            e.toString().contains('Connection refused')) {
          errorMessage = 'لا يمكن الاتصال بالخادم. تأكد من تشغيل Laravel على port 8000';
        } else if (e.toString().contains('401')) {
          errorMessage = 'البريد الإلكتروني أو كلمة المرور غير صحيحة';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 5),
          ),
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // دالة جديدة للتعامل مع نوع المستخدم بعد الدخول
  Future<void> _handleUserTypeAfterLogin(Map<String, dynamic> user) async {
    String userType = user['type'] ?? 'provider';

    // 1. حفظ النوع الأصلي (إذا لم يكن محفوظاً من قبل)
    if (await _storage.getOriginalUserType() == null) {
      await _storage.setOriginalUserType(userType);
      print('📝 تم حفظ النوع الأصلي: $userType');
    }

    // 2. التحقق من وجود تحويل سابق
    final isSwitched = await _storage.isSwitchedUser();
    final hasSwitchRequest = await _storage.getSwitchRequest() != null;

    print('🔄 حالة التحويل:');
    print('   - متحول: $isSwitched');
    print('   - لديه طلب تحويل: $hasSwitchRequest');

    // 3. إذا كان هناك طلب تحويل معلق، التحقق من حالته
    if (hasSwitchRequest) {
      await _handlePendingSwitchRequest(user);
    }

    // 4. استخدام النوع المناسب للتوجيه
    if (isSwitched) {
      final switchedType = await _storage.getUserType();
      if (switchedType != null && switchedType != userType) {
        userType = switchedType;
        print('🔄 استخدام النوع المتحول إليه: $userType');
      }
    }

    // 5. حفظ النوع الحالي
    await _storage.setUserType(userType);

    // 6. الانتقال للداشبورد المناسب
    _navigateToDashboard(userType);
  }

  // دالة للتعامل مع طلب التحويل المعلق
  Future<void> _handlePendingSwitchRequest(Map<String, dynamic> user) async {
    try {
      final request = await _storage.getSwitchRequest();
      if (request != null) {
        print('📋 يوجد طلب تحويل معلق:');
        print('   - النوع المطلوب: ${request['target_user_type']}');
        print('   - الحالة: ${request['status']}');

        // إذا كان الطلب مقبولاً، قم بالتحويل تلقائياً
        if (request['status'] == 'approved') {
          final targetType = request['target_user_type'];
          print('✅ طلب التحويل مقبول، التحويل إلى: $targetType');

          await _storage.setUserType(targetType);

          // تحديث بيانات المستخدم
          final updatedUser = {
            ...user,
            'user_type': targetType,
            'is_switched': true,
            'original_user_type': await _storage.getOriginalUserType(),
          };

          await _storage.saveUserData(jsonEncode(updatedUser));

          // مسح الطلب
          await _storage.clearSwitchRequest();

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('تم تحويل حسابك إلى $targetType بنجاح'),
              backgroundColor: AppColors.success,
            ),
          );
        }
        // إذا كان الطلب مرفوضاً، عرض إشعار
        else if (request['status'] == 'rejected') {
          print('❌ طلب التحويل مرفوض');

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('تم رفض طلب تحويل نوع الحساب'),
              backgroundColor: AppColors.error,
              duration: const Duration(seconds: 5),
            ),
          );

          // مسح الطلب المرفوض
          await _storage.clearSwitchRequest();
        }
      }
    } catch (e) {
      print('❌ خطأ في معالجة طلب التحويل: $e');
    }
  }

  // دالة التوجيه إلى الداشبورد المناسب
  void _navigateToDashboard(String userType) {
    print('🚀 توجيه المستخدم حسب النوع: $userType');

    // إضافة تأخير قصير للسماح بعرض السناك بار
    Future.delayed(const Duration(milliseconds: 500), () {
      switch (userType.toLowerCase()) {
        case 'admin':
          print('🎯 الانتقال إلى لوحة الأدمن');
          context.go('/admin');
          break;
        case 'company':
          print('🏢 الانتقال إلى لوحة الشركة');
          context.go('/company/dashboard');
          break;
        case 'provider':
          print('👷 الانتقال إلى لوحة المزود');
          context.go('/provider/dashboard');
          break;
        default:
          print('⚠️ نوع غير معروف: $userType');
          context.go('/provider/dashboard'); // افتراضي
      }
    });
  }

  void _navigateToRegister() {
    context.go('/register');
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const LogoHeader(
                title: 'مرحباً بعودتك',
                subtitle: 'سجل الدخول للوصول إلى حسابك',
              ),

              const SizedBox(height: 40),

              Form(
                key: _formKey,
                child: Column(
                  children: [
                    AuthFormField(
                      controller: _emailController,
                      label: AppStrings.email,
                      hintText: 'company@test.com',
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: Validators.email,
                    ),

                    const SizedBox(height: 20),

                    AuthFormField(
                      controller: _passwordController,
                      label: AppStrings.password,
                      hintText: 'password123',
                      prefixIcon: Icons.lock_outline,
                      obscureText: _obscurePassword,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                      validator: Validators.requiredField,
                    ),

                    const SizedBox(height: 30),

                    PrimaryButton(
                      text: _isLoading ? 'جاري تسجيل الدخول...' : AppStrings.login,
                      isLoading: _isLoading,
                      onPressed: _login,
                    ),

                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'ليس لديك حساب؟',
                          style: TextStyle(
                            color: AppColors.gray,
                          ),
                        ),
                        TextButton(
                          onPressed: _navigateToRegister,
                          child: const Text(
                            'إنشاء حساب',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}