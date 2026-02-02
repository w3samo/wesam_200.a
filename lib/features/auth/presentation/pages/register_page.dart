import 'dart:convert';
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
  const RegisterPage({super.key});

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

  List<String> _specializations = [
    'construction',
    'it',
    'consulting',
    'supplies',
    'services',
    'other'
  ];
  String? _selectedSpecialization;

  // استخدم الـ Repository الحقيقي
  final AuthRepository _authRepository = AuthRepository();
  final Storage _storage = Storage();

  void _register() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        print('🔄 بدء عملية إنشاء حساب...');
        
        // استدعاء الـ API الحقيقي
        final response = await _authRepository.register(
          name: _nameController.text,
          email: _emailController.text,
          phone: _phoneController.text,
          password: _passwordController.text,
          passwordConfirmation: _confirmPasswordController.text,
          type: _selectedUserType,
          bankName: _bankController.text.isNotEmpty ? _bankController.text : null,
          bankAccountNumber: _bankAccountController.text.isNotEmpty ? _bankAccountController.text : null,
          authorizedPersonName: _authorizedNameController.text.isNotEmpty ? _authorizedNameController.text : null,
          authorizedPersonTitle: _authorizedTitleController.text.isNotEmpty ? _authorizedTitleController.text : null,
          specialization: _selectedSpecialization,
        );
        
        if (response['success'] == true) {
          // حفظ التوكن والبيانات
          final token = response['data']['token'];
          final user = response['data']['user'];
          
          await _storage.saveToken(token);
          await _storage.saveUserType(user['type']);
          await _storage.saveUserId(user['id'].toString());
          await _storage.saveUserData(jsonEncode(user));
          
          print('✅ تم إنشاء الحساب بنجاح!');
          print('✅ ID المستخدم الجديد: ${user['id']}');
          print('✅ نوع المستخدم: ${user['type']}');
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('تم إنشاء الحساب بنجاح'),
              backgroundColor: AppColors.success,
            ),
          );
          
          // الانتقال للداشبورد المناسب
          _navigateToDashboard(user['type']);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response['message'] ?? 'فشل إنشاء الحساب'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      } catch (e) {
        print('❌ خطأ كامل في إنشاء الحساب: $e');
        
        String errorMessage = 'فشل إنشاء الحساب';
        
        if (e.toString().contains('SocketException')) {
          errorMessage = 'لا يمكن الاتصال بالخادم. تأكد من تشغيل Laravel';
        } else if (e.toString().contains('422')) {
          errorMessage = 'البيانات المدخلة غير صحيحة';
        } else if (e.toString().contains('email has already been taken')) {
          errorMessage = 'البريد الإلكتروني مسجل مسبقاً';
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
      return AppStrings.passwordsNotMatch;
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
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const LogoHeader(
                title: 'إنشاء حساب جديد',
                subtitle: 'انضم إلى منصة المناقصات الرقمية',
              ),
              
              const SizedBox(height: 30),
              
              UserTypeSelector(
                selectedType: _selectedUserType,
                onChanged: (type) {
                  setState(() {
                    _selectedUserType = type;
                  });
                },
              ),
              
              const SizedBox(height: 30),
              
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    AuthFormField(
                      controller: _nameController,
                      label: 'الاسم',
                      hintText: _selectedUserType == 'company' ? 'شركة النهضة' : 'مقاول البناء',
                      prefixIcon: Icons.person_outline,
                      validator: Validators.requiredField,
                    ),
                    
                    const SizedBox(height: 20),
                    
                    AuthFormField(
                      controller: _emailController,
                      label: AppStrings.email,
                      hintText: _selectedUserType == 'company' ? 'company@test.com' : 'provider@test.com',
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: Validators.email,
                    ),
                    
                    const SizedBox(height: 20),
                    
                    AuthFormField(
                      controller: _phoneController,
                      label: 'رقم الهاتف',
                      hintText: '0591234567',
                      prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      validator: Validators.requiredField,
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
                      validator: Validators.password,
                    ),
                    
                    const SizedBox(height: 20),
                    
                    AuthFormField(
                      controller: _confirmPasswordController,
                      label: 'تأكيد كلمة المرور',
                      hintText: 'أعد إدخال كلمة المرور',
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
                            _obscureConfirmPassword = !_obscureConfirmPassword;
                          });
                        },
                      ),
                      validator: _validatePasswordMatch,
                    ),
                    
                    if (_selectedUserType == 'company') ...[
                      const SizedBox(height: 20),
                      
                      AuthFormField(
                        controller: _bankController,
                        label: 'اسم البنك',
                        hintText: 'بنك فلسطين',
                        prefixIcon: Icons.account_balance_outlined,
                        validator: Validators.requiredField,
                      ),
                      
                      const SizedBox(height: 20),
                      
                      AuthFormField(
                        controller: _bankAccountController,
                        label: 'رقم الحساب البنكي',
                        hintText: 'PS123456789',
                        prefixIcon: Icons.credit_card_outlined,
                        validator: Validators.requiredField,
                      ),
                      
                      const SizedBox(height: 20),
                      
                      AuthFormField(
                        controller: _authorizedNameController,
                        label: 'اسم الشخص المصرح',
                        hintText: 'أحمد محمد',
                        prefixIcon: Icons.person_outline,
                        validator: Validators.requiredField,
                      ),
                      
                      const SizedBox(height: 20),
                      
                      AuthFormField(
                        controller: _authorizedTitleController,
                        label: 'منصب الشخص المصرح',
                        hintText: 'مدير المشتريات',
                        prefixIcon: Icons.badge_outlined,
                        validator: Validators.requiredField,
                      ),
                    ],
                    
                    if (_selectedUserType == 'provider') ...[
                      const SizedBox(height: 20),
                      
                      // Specialization Dropdown
                      InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'التخصص',
                          labelStyle: TextStyle(
                            color: AppColors.gray,
                            fontSize: 16,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: AppColors.lightGray),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: AppColors.lightGray),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: AppColors.primary),
                          ),
                          filled: true,
                          fillColor: AppColors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                          prefixIcon: const Icon(Icons.category_outlined),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedSpecialization,
                            isExpanded: true,
                            hint: Text(
                              'اختر تخصصك',
                              style: TextStyle(color: AppColors.gray),
                            ),
                            items: _specializations.map((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(_getSpecializationName(value)),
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
                    
                    const SizedBox(height: 30),
                    
                    PrimaryButton(
                      text: _isLoading ? 'جاري إنشاء الحساب...' : 'إنشاء حساب',
                      isLoading: _isLoading,
                      onPressed: _register,
                    ),
                    
                    const SizedBox(height: 20),
                    
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'لديك حساب بالفعل؟',
                          style: TextStyle(
                            color: AppColors.gray,
                          ),
                        ),
                        TextButton(
                          onPressed: _navigateToLogin,
                          child: const Text(
                            'تسجيل الدخول',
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

  String _getSpecializationName(String value) {
    switch (value) {
      case 'construction':
        return 'بناء ومقاولات';
      case 'it':
        return 'تكنولوجيا المعلومات';
      case 'consulting':
        return 'استشارات هندسية';
      case 'supplies':
        return 'توريدات';
      case 'services':
        return 'خدمات';
      case 'other':
        return 'أخرى';
      default:
        return value;
    }
  }
}