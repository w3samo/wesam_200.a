import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/constants/strings.dart';
import 'package:tenders_platform/core/utils/validators.dart';
import 'package:tenders_platform/features/auth/data/auth_repository.dart';
import 'package:tenders_platform/shared/widgets/buttons/primary_button.dart';
import 'package:tenders_platform/shared/widgets/logo_header.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  bool _isLoading = false;
  String? _resetToken;
  String? _userEmail;

  final AuthRepository _authRepository = AuthRepository();

  void _sendResetCode() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final response = await _authRepository.forgotPassword(
          email: _emailController.text,
        );

        if (response['success'] == true) {
          final data = response['data'];
          _resetToken = data is Map ? data['token']?.toString() : null;
          _userEmail = _emailController.text.trim();

          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم إرسال رمز التحقق إلى بريدك الإلكتروني'),
              backgroundColor: AppColors.success,
            ),
          );

          _navigateToVerifyCode();
        } else {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                response['message'] ?? AppStrings.unknownError(context),
              ),
              backgroundColor: AppColors.error,
            ),
          );
        }
      } catch (e) {
        String errorMessage = AppStrings.unknownError(context);

        if (e.toString().contains('SocketException')) {
          errorMessage = AppStrings.networkError(context);
        } else if (e.toString().contains('422')) {
          errorMessage = 'البريد الإلكتروني غير مسجل';
        }

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 5),
          ),
        );
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  void _navigateToVerifyCode() {
    if (_userEmail == null || _userEmail!.isEmpty) return;

    context.go('/verify-reset-code', extra: {
      'email': _userEmail!,
      'token': _resetToken ?? '',
    });
  }

  void _navigateToLogin() {
    context.go('/login');
  }

  @override
  void dispose() {
    _emailController.dispose();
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
                        LogoHeader(
                          title: AppStrings.forgotPassword(context),
                          subtitle: 'أدخل بريدك الإلكتروني لإرسال رمز التحقق',
                        ),
                        const SizedBox(height: 30),
                        Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              TextFormField(
                                controller: _emailController,
                                decoration: InputDecoration(
                                  labelText: AppStrings.email(context),
                                  labelStyle:
                                      const TextStyle(color: AppColors.gray),
                                  hintText: 'example@email.com',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                        color: AppColors.lightGray),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                        color: AppColors.lightGray),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                        color: AppColors.primary),
                                  ),
                                  filled: true,
                                  fillColor: AppColors.white,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 16,
                                  ),
                                  prefixIcon: const Icon(Icons.email_outlined),
                                ),
                                keyboardType: TextInputType.emailAddress,
                                validator: (value) =>
                                    Validators.email(value, context),
                              ),
                              const SizedBox(height: 30),
                              PrimaryButton(
                                text: _isLoading
                                    ? AppStrings.loading(context)
                                    : 'إرسال رمز التحقق',
                                isLoading: _isLoading,
                                onPressed: _sendResetCode,
                              ),
                              const SizedBox(height: 20),
                              TextButton(
                                onPressed: _navigateToLogin,
                                child: Text(
                                  AppStrings.login(context),
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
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
