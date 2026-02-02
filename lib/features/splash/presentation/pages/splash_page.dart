import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/constants/strings.dart';
import 'package:tenders_platform/core/utils/storage.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    _controller.forward();

    // تأخير تحميل البيانات حتى يكتمل initState
    Future.delayed(Duration.zero, () {
      _checkAuthStatus();
    });
  }

  Future<void> _checkAuthStatus() async {
    // تأكد أن initState اكتمل
    await Future.delayed(const Duration(milliseconds: 100));

    if (!mounted) return;

    try {
      final storage = Storage();
      final token = await storage.getToken();
      final userType = storage.getString('user_type');

      print('🔍 حالة المصادقة:');
      print('   Token: ${token != null ? "موجود" : "غير موجود"}');
      print('   User Type: $userType');

      // تأخير التنقل قليلاً لضمان اكتمال initState
      await Future.delayed(const Duration(seconds: 1));

      if (!mounted) return;

      if (token != null && userType != null) {
        print('🚀 توجيه المستخدم حسب النوع: $userType');
        // User is logged in
        if (userType == 'company') {
          context.go('/company/dashboard');
        } else if (userType == 'provider') {
          context.go('/provider/dashboard');
        } else if (userType == 'admin') {
          context.go('/company/dashboard'); // مؤقتاً
        } else {
          context.go('/login');
        }
      } else {
        // User is not logged in
        print('🔓 توجيه لتسجيل الدخول');
        context.go('/login');
      }
    } catch (e) {
      print('❌ خطأ في تحقق حالة المصادقة: $e');
      if (mounted) {
        context.go('/login');
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Center(
        child: FadeTransition(
          opacity: _animation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo with animation
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.gavel_rounded,
                  color: AppColors.white,
                  size: 60,
                ),
              ),

              const SizedBox(height: 30),

              // App Name with animation
              ScaleTransition(
                scale: _animation,
                child: Text(
                  AppStrings.appName,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // Subtitle
              FadeTransition(
                opacity: _animation,
                child: Text(
                  'منصة المناقصات والعطاءات الرقمية',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.gray.withOpacity(0.8),
                  ),
                ),
              ),

              const SizedBox(height: 50),

              // Loading indicator
              CircularProgressIndicator(
                color: AppColors.primary,
                strokeWidth: 2,
              ),

              const SizedBox(height: 20),

              // Loading text
              Text(
                'جاري التحميل...',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.gray,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}