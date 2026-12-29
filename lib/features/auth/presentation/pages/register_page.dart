import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/constants/strings.dart';
import 'package:tenders_platform/core/utils/storage.dart';
import 'package:tenders_platform/core/utils/validators.dart';
import 'package:tenders_platform/features/auth/data/auth_repository.dart';
import 'package:tenders_platform/features/auth/presentation/widgets/auth_form_field.dart';
import 'package:tenders_platform/features/auth/presentation/widgets/user_type_selector.dart';
import 'package:tenders_platform/shared/widgets/buttons/primary_button.dart';
import 'package:tenders_platform/shared/widgets/logo_header.dart';

class RegisterPage extends StatefulWidget {
  final String? initialUserType;

  const RegisterPage({super.key, this.initialUserType});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _bankController = TextEditingController();
  final _bankAccountController = TextEditingController();
  final _authorizedNameController = TextEditingController();
  final _authorizedTitleController = TextEditingController();

  String _selectedUserType = 'company';
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  final List<String> _specializations = [
    'construction_building',
    'construction_maintenance',
    'construction_wells',
    'construction_roads',
    'food_relief_baskets',
    'food_relief_vegetables',
    'food_relief_meals',
    'health_medicines',
    'health_medical_supplies',
    'health_devices',
    'wash_network_maintenance',
    'wash_cleaning',
    'wash_water_tanks',
    'logistics_shipping',
    'logistics_transport',
    'logistics_storage',
    'logistics_equipment_rental',
    'energy_solar_systems',
    'consulting_legal',
    'consulting_financial_audit',
    'consulting_feasibility',
    'technology_office_devices',
    'technology_software',
    'technology_office_furniture',
    'other'
  ];
  String? _selectedSpecialization;

  final AuthRepository _authRepository = AuthRepository();
  final Storage _storage = Storage();
  final Map<String, String> _serverFieldErrors = {};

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

  String? _mergeFieldError(String key, String? localError) {
    if (localError != null) return localError;
    return _serverFieldErrors[key];
  }

  void _setServerValidationErrors(dynamic responseData) {
    _serverFieldErrors.clear();

    if (responseData is! Map) return;
    final errors = responseData['errors'];
    if (errors is! Map) return;

    for (final entry in errors.entries) {
      final key = entry.key.toString();
      final value = entry.value;

      if (value is List && value.isNotEmpty) {
        _serverFieldErrors[key] = value.first.toString();
      } else if (value != null) {
        _serverFieldErrors[key] = value.toString();
      }
    }
  }

  @override
  void initState() {
    super.initState();
    final type = widget.initialUserType;
    if (type == 'company' || type == 'provider') {
      _selectedUserType = type!;
    }
  }

  void _register() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
        _serverFieldErrors.clear();
      });

      try {
        final response = await _authRepository.register(
          name: _nameController.text,
          email: _emailController.text,
          phone: _phoneController.text,
          password: _passwordController.text,
          passwordConfirmation: _confirmPasswordController.text,
          type: _selectedUserType,
          bankName:
              _bankController.text.isNotEmpty ? _bankController.text : null,
          bankAccountNumber: _bankAccountController.text.isNotEmpty
              ? _bankAccountController.text
              : null,
          authorizedPersonName: _authorizedNameController.text.isNotEmpty
              ? _authorizedNameController.text
              : null,
          authorizedPersonTitle: _authorizedTitleController.text.isNotEmpty
              ? _authorizedTitleController.text
              : null,
          specialization: _selectedSpecialization,
        );

        if (response['success'] == true) {
          final token = response['data']['token'];
          final user = response['data']['user'];

          await _storage.saveToken(token);
          await _storage.saveUserType(user['type']);
          await _storage.saveUserId(user['id'].toString());
          await _storage.saveUserData(jsonEncode(user));

          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppStrings.registerSuccess(context)),
              backgroundColor: AppColors.success,
            ),
          );

          _navigateToDashboard(user['type']);
        } else {
          if (!mounted) return;
          _showErrorSnack(response['message']?.toString());
        }
      } catch (e) {
        String errorMessage = AppStrings.unknownError(context);

        if (e is DioException) {
          if (e.type == DioExceptionType.connectionError ||
              e.type == DioExceptionType.connectionTimeout ||
              e.type == DioExceptionType.unknown) {
            errorMessage =
                'تعذر الاتصال بالخادم. تحقق من الإنترنت أو إعدادات CORS في الخادم.';
          } else if (e.response?.statusCode == 422) {
            _setServerValidationErrors(e.response?.data);
            setState(() {});
            _formKey.currentState?.validate();
            errorMessage = 'يرجى تصحيح الحقول المعلّمة ثم المحاولة مرة أخرى.';
          } else if (e.response?.data is Map &&
              (e.response?.data['message']?.toString().trim().isNotEmpty ??
                  false)) {
            errorMessage = e.response!.data['message'].toString();
          }
        } else if (e.toString().contains('email has already been taken')) {
          errorMessage = 'البريد الإلكتروني مسجل مسبقاً';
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

  void _navigateToDashboard(String userType) {
    switch (userType) {
      case 'company':
        context.go('/company/dashboard');
        break;
      case 'provider':
        context.go('/provider/dashboard');
        break;
      default:
        context.go('/login');
    }
  }

  void _navigateToLogin() {
    context.go('/login');
  }

  String? _validatePasswordMatch(String? value) {
    if (value != _passwordController.text) {
      return AppStrings.passwordsNotMatch(context);
    }
    return null;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _bankController.dispose();
    _bankAccountController.dispose();
    _authorizedNameController.dispose();
    _authorizedTitleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isWide = screenSize.width >= 1000;
    final isTablet = screenSize.width >= 600 && screenSize.width < 1000;
    final isAndroid = Theme.of(context).platform == TargetPlatform.android;

    // Responsive spacing values
    final horizontalPadding = isWide ? 40.0 : (isTablet ? 28.0 : 16.0);
    final verticalPadding = isWide ? 32.0 : (isTablet ? 24.0 : 16.0);
    final containerPadding = isWide ? 40.0 : (isTablet ? 32.0 : 24.0);
    final fieldSpacing = isWide ? 28.0 : (isAndroid ? 18.0 : 24.0);
    final sectionSpacing = isWide ? 32.0 : (isAndroid ? 20.0 : 28.0);
    final maxContainerWidth = isAndroid ? 600.0 : 760.0;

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
                horizontal: horizontalPadding,
                vertical: verticalPadding,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxContainerWidth),
                  child: Container(
                    padding: EdgeInsets.all(containerPadding),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.96),
                      borderRadius: BorderRadius.circular(isWide ? 24 : 16),
                      border: Border.all(color: const Color(0xFFD8E4F2)),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.10),
                          blurRadius: isWide ? 30 : 20,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LogoHeader(
                          title: AppStrings.register(context),
                          subtitle: 'انضم إلى المنصة وابدأ إدارة خدماتك بسهولة',
                        ),
                        SizedBox(height: sectionSpacing),
                        UserTypeSelector(
                          selectedType: _selectedUserType,
                          onChanged: (type) {
                            setState(() {
                              _selectedUserType = type;
                            });
                          },
                        ),
                        SizedBox(height: sectionSpacing),
                        Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              AuthFormField(
                                controller: _nameController,
                                label: _selectedUserType == 'company'
                                    ? 'اسم طالب الخدمة'
                                    : 'الاسم',
                                hintText: _selectedUserType == 'company'
                                    ? 'طالب خدمة النهضة'
                                    : 'أحمد محمد',
                                prefixIcon: Icons.person_outline,
                                validator: (value) => _mergeFieldError(
                                  'name',
                                  Validators.requiredField(value, context),
                                ),
                              ),
                              SizedBox(height: fieldSpacing),
                              AuthFormField(
                                controller: _emailController,
                                label: AppStrings.email(context),
                                hintText: _selectedUserType == 'company'
                                    ? 'company@test.com'
                                    : 'provider@test.com',
                                prefixIcon: Icons.email_outlined,
                                keyboardType: TextInputType.emailAddress,
                                validator: (value) => _mergeFieldError(
                                  'email',
                                  Validators.email(value, context),
                                ),
                              ),
                              SizedBox(height: fieldSpacing),
                              AuthFormField(
                                controller: _phoneController,
                                label: AppStrings.phoneNumber(context),
                                hintText: '0591234567',
                                prefixIcon: Icons.phone_outlined,
                                keyboardType: TextInputType.phone,
                                validator: (value) => _mergeFieldError(
                                  'phone',
                                  Validators.phone(value, context),
                                ),
                              ),
                              SizedBox(height: fieldSpacing),
                              AuthFormField(
                                controller: _passwordController,
                                label: AppStrings.password(context),
                                hintText: '********',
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
                                validator: (value) => _mergeFieldError(
                                  'password',
                                  Validators.password(value, context),
                                ),
                              ),
                              SizedBox(height: fieldSpacing),
                              AuthFormField(
                                controller: _confirmPasswordController,
                                label: AppStrings.confirmPassword(context),
                                hintText: '********',
                                prefixIcon: Icons.lock_outline,
                                obscureText: _obscureConfirmPassword,
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscureConfirmPassword
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscureConfirmPassword =
                                          !_obscureConfirmPassword;
                                    });
                                  },
                                ),
                                validator: (value) => _mergeFieldError(
                                  'password_confirmation',
                                  _validatePasswordMatch(value),
                                ),
                              ),
                              if (_selectedUserType == 'company') ...[
                                SizedBox(height: fieldSpacing),
                                AuthFormField(
                                  controller: _bankController,
                                  label: 'اسم البنك',
                                  hintText: 'بنك فلسطين',
                                  prefixIcon: Icons.account_balance_outlined,
                                  validator: (value) => _mergeFieldError(
                                    'bank_name',
                                    null,
                                  ),
                                ),
                                SizedBox(height: fieldSpacing),
                                AuthFormField(
                                  controller: _bankAccountController,
                                  label: 'رقم الحساب البنكي',
                                  hintText: 'PS123456789',
                                  prefixIcon: Icons.credit_card_outlined,
                                  validator: (value) => _mergeFieldError(
                                    'bank_account_number',
                                    null,
                                  ),
                                ),
                                SizedBox(height: fieldSpacing),
                                AuthFormField(
                                  controller: _authorizedNameController,
                                  label: 'اسم الشخص المصرح',
                                  hintText: 'أحمد محمد',
                                  prefixIcon: Icons.person_outline,
                                  validator: (value) => _mergeFieldError(
                                    'authorized_person_name',
                                    Validators.requiredField(value, context),
                                  ),
                                ),
                                SizedBox(height: fieldSpacing),
                                AuthFormField(
                                  controller: _authorizedTitleController,
                                  label: 'منصب الشخص المصرح',
                                  hintText: 'مدير المشتريات',
                                  prefixIcon: Icons.badge_outlined,
                                  validator: (value) => _mergeFieldError(
                                    'authorized_person_title',
                                    Validators.requiredField(value, context),
                                  ),
                                ),
                              ],
                              if (_selectedUserType == 'provider') ...[
                                SizedBox(height: fieldSpacing),
                                InputDecorator(
                                  decoration: InputDecoration(
                                    labelText: AppStrings.category(context),
                                    errorText:
                                        _serverFieldErrors['specialization'],
                                    labelStyle: TextStyle(
                                      color: AppColors.gray,
                                      fontSize: isWide ? 16 : 14,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                          isWide ? 12 : 10),
                                      borderSide: const BorderSide(
                                          color: AppColors.lightGray),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                          isWide ? 12 : 10),
                                      borderSide: const BorderSide(
                                          color: AppColors.lightGray),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                          isWide ? 12 : 10),
                                      borderSide: const BorderSide(
                                          color: AppColors.primary),
                                    ),
                                    filled: true,
                                    fillColor: AppColors.white,
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: isAndroid ? 12 : 16,
                                    ),
                                    prefixIcon:
                                        const Icon(Icons.category_outlined),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: _selectedSpecialization,
                                      isExpanded: true,
                                      hint: const Text(
                                        'اختر تخصصك',
                                        style: TextStyle(color: AppColors.gray),
                                      ),
                                      items:
                                          _specializations.map((String value) {
                                        return DropdownMenuItem<String>(
                                          value: value,
                                          child: Text(
                                              _getSpecializationName(value)),
                                        );
                                      }).toList(),
                                      onChanged: (String? newValue) {
                                        setState(() {
                                          _selectedSpecialization = newValue;
                                        });
                                      },
                                    ),
                                  ),
                                ),
                              ],
                              SizedBox(
                                  height: isWide ? 36 : (isAndroid ? 24 : 30)),
                              PrimaryButton(
                                text: _isLoading
                                    ? AppStrings.loading(context)
                                    : AppStrings.register(context),
                                isLoading: _isLoading,
                                onPressed: _register,
                              ),
                              SizedBox(height: isAndroid ? 16 : 20),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    AppStrings.alreadyHaveAccount(context),
                                    style:
                                        const TextStyle(color: AppColors.gray),
                                  ),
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

  String _getSpecializationName(String value) {
    switch (value) {
      case 'construction_building':
        return 'المقاولات - إعمار';
      case 'construction_maintenance':
        return 'المقاولات - صيانة';
      case 'construction_wells':
        return 'المقاولات - آبار مياه';
      case 'construction_roads':
        return 'المقاولات - طرق';
      case 'food_relief_baskets':
        return 'الإغاثة الغذائية - سلال تموينية';
      case 'food_relief_vegetables':
        return 'الإغاثة الغذائية - طرود خضار';
      case 'food_relief_meals':
        return 'الإغاثة الغذائية - وجبات';
      case 'health_medicines':
        return 'الصحة - أدوية';
      case 'health_medical_supplies':
        return 'الصحة - مستهلكات طبية';
      case 'health_devices':
        return 'الصحة - أجهزة';
      case 'wash_network_maintenance':
        return 'WASH - صيانة شبكات';
      case 'wash_cleaning':
        return 'WASH - تنظيف';
      case 'wash_water_tanks':
        return 'WASH - توريد صهاريج';
      case 'logistics_shipping':
        return 'الخدمات اللوجستية - شحن';
      case 'logistics_transport':
        return 'الخدمات اللوجستية - نقل';
      case 'logistics_storage':
        return 'الخدمات اللوجستية - تخزين';
      case 'logistics_equipment_rental':
        return 'الخدمات اللوجستية - تأجير معدات';
      case 'energy_solar_systems':
        return 'الطاقة - أنظمة طاقة شمسية';
      case 'consulting_legal':
        return 'الاستشارات - قانونية';
      case 'consulting_financial_audit':
        return 'الاستشارات - تدقيق مالي';
      case 'consulting_feasibility':
        return 'الاستشارات - دراسات جدوى';
      case 'technology_office_devices':
        return 'التكنولوجيا - أجهزة مكتبية';
      case 'technology_software':
        return 'التكنولوجيا - برمجيات';
      case 'technology_office_furniture':
        return 'التكنولوجيا - أثاث مكتبي';
      case 'other':
        return 'أخرى';
      default:
        return value;
    }
  }
}
