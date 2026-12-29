import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/constants/strings.dart';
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

  final AuthRepository _authRepository = AuthRepository();
  final Storage _storage = Storage();

  void _showErrorSnack(String? message) {
    final safeMessage = (message ?? '').trim().isEmpty
        ? AppStrings.unknownError(context)
        : message!.trim();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          safeMessage,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: AppColors.error,
        duration: const Duration(seconds: 5),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _login() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final response = await _authRepository.login(
          email: _emailController.text,
          password: _passwordController.text,
        );

        if (response['success'] == true) {
          final token = response['data']['token'];
          final user = response['data']['user'];

          await _storage.saveToken(token);
          await _storage.saveUserId(user['id'].toString());
          await _storage.saveUserData(jsonEncode(user));

          await _handleUserTypeAfterLogin(user);

          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppStrings.loginSuccess(context)),
              backgroundColor: AppColors.success,
            ),
          );
        } else {
          if (!mounted) return;
          _showErrorSnack(response['message']?.toString());
        }
      } catch (e) {
        String errorMessage = AppStrings.unknownError(context);

        if (e.toString().contains('SocketException') ||
            e.toString().contains('Connection refused')) {
          errorMessage = AppStrings.networkError(context);
        } else if (e.toString().contains('401')) {
          errorMessage = 'البريد الإلكتروني أو كلمة المرور غير صحيحة';
        }

        if (!mounted) return;
        _showErrorSnack(errorMessage);
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  Future<void> _handleUserTypeAfterLogin(Map<String, dynamic> user) async {
    String userType = user['type'] ?? 'provider';

    if (await _storage.getOriginalUserType() == null) {
      await _storage.setOriginalUserType(userType);
    }

    final isSwitched = await _storage.isSwitchedUser();
    final hasSwitchRequest = await _storage.getSwitchRequest() != null;

    if (hasSwitchRequest) {
      await _handlePendingSwitchRequest(user);
    }

    if (isSwitched) {
      final switchedType = await _storage.getUserType();
      if (switchedType != null && switchedType != userType) {
        userType = switchedType;
      }
    }

    await _storage.setUserType(userType);
    _navigateToDashboard(userType);
  }

  Future<void> _handlePendingSwitchRequest(Map<String, dynamic> user) async {
    try {
      final request = await _storage.getSwitchRequest();
      if (request == null) return;

      if (request['status'] == 'approved') {
        final targetType = request['target_user_type'];

        await _storage.setUserType(targetType);

        final updatedUser = {
          ...user,
          'user_type': targetType,
          'is_switched': true,
          'original_user_type': await _storage.getOriginalUserType(),
        };

        await _storage.saveUserData(jsonEncode(updatedUser));
        await _storage.clearSwitchRequest();

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تم تحويل حسابك إلى $targetType بنجاح'),
            backgroundColor: AppColors.success,
          ),
        );
      } else if (request['status'] == 'rejected') {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم رفض طلب تحويل نوع الحساب'),
            backgroundColor: AppColors.error,
            duration: Duration(seconds: 5),
          ),
        );

        await _storage.clearSwitchRequest();
      }
    } catch (e) {
      // Best-effort: failure is intentionally ignored here.
    }
  }

  void _navigateToDashboard(String userType) {
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;

      switch (userType.toLowerCase()) {
        case 'admin':
          context.go('/admin');
          break;
        case 'company':
          context.go('/company/dashboard');
          break;
        case 'provider':
          context.go('/provider/dashboard');
          break;
        default:
          context.go('/provider/dashboard');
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
    final isWide = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FC),
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              top: -120,
              right: -70,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withValues(alpha: 0.10),
                ),
              ),
            ),
            Positioned(
              bottom: -140,
              left: -80,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.secondary.withValues(alpha: 0.10),
                ),
              ),
            ),
            SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 32 : 16,
                vertical: 20,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.96),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFFD8E4F2)),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.10),
                          blurRadius: 30,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const LogoHeader(
                          title: 'مرحباً بعودتك',
                          subtitle: 'سجل الدخول للوصول إلى حسابك',
                        ),
                        const SizedBox(height: 30),
                        Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              AuthFormField(
                                controller: _emailController,
                                label: AppStrings.email(context),
                                hintText: 'company@test.com',
                                prefixIcon: Icons.email_outlined,
                                keyboardType: TextInputType.emailAddress,
                                validator: (value) =>
                                    Validators.email(value, context),
                              ),
                              const SizedBox(height: 20),
                              AuthFormField(
                                controller: _passwordController,
                                label: AppStrings.password(context),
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
                                validator: (value) =>
                                    Validators.requiredField(value, context),
                              ),
                              const SizedBox(height: 30),
                              PrimaryButton(
                                text: _isLoading
                                    ? AppStrings.loading(context)
                                    : AppStrings.login(context),
                                isLoading: _isLoading,
                                onPressed: _login,
                              ),
                              const SizedBox(height: 20),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    AppStrings.dontHaveAccount(context),
                                    style:
                                        const TextStyle(color: AppColors.gray),
                                  ),
                                  TextButton(
                                    onPressed: _navigateToRegister,
                                    child: Text(
                                      AppStrings.register(context),
                                      style: const TextStyle(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              TextButton(
                                onPressed: () => context.go('/forgot-password'),
                                child: Text(
                                  AppStrings.forgotPassword(context),
                                  style: const TextStyle(
                                    color: AppColors.black,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
