// lib/features/profile/presentation/pages/company_profile_page.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/services/profile_service.dart';
import 'package:tenders_platform/core/utils/storage.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';

class CompanyProfilePage extends StatefulWidget {
  const CompanyProfilePage({super.key});

  @override
  State<CompanyProfilePage> createState() => _CompanyProfilePageState();
}

class _CompanyProfilePageState extends State<CompanyProfilePage> {
  final ProfileService _profileService = ProfileService();
  final Storage _storage = Storage();
  
  // بيانات المستخدم
  Map<String, dynamic>? _userData;
  Map<String, dynamic>? _profileData;
  
  // حالة التحميل
  bool _isLoading = true;
  bool _isUpdating = false;
  String? _errorMessage;
  
  // حقول النموذج
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _companyNameController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _bankAccountController = TextEditingController();
  final _authorizedPersonController = TextEditingController();
  final _authorizedTitleController = TextEditingController();
  final _addressController = TextEditingController();
  Map<String, dynamic>? _statsData;
  @override
  void initState() {
    super.initState();
    _checkToken();
    _loadProfileData();
  }
  
  Future<void> _checkToken() async {
    final token = await _storage.getToken();
    print('🔐 التوكن الحالي: ${token != null ? 'موجود (${token.length} حرف)' : 'غير موجود'}');
    
    if (token == null || token.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('⚠️ لا يوجد توكن. يرجى تسجيل الدخول أولاً'),
            backgroundColor: AppColors.warning,
          ),
        );
      }
    }
  }
  
  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _companyNameController.dispose();
    _bankNameController.dispose();
    _bankAccountController.dispose();
    _authorizedPersonController.dispose();
    _authorizedTitleController.dispose();
    _addressController.dispose();
    super.dispose();
  }
  Widget _buildStatsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'إحصائيات الشركة',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.3,
          children: [
            _buildStatCard(
              title: 'إجمالي المناقصات',
              value: (_statsData?['total_tenders'] ?? 0).toString(),
              icon: Icons.assignment,
              color: AppColors.primary,
            ),
            _buildStatCard(
              title: 'المناقصات النشطة',
              value: (_statsData?['active_tenders'] ?? 0).toString(),
              icon: Icons.trending_up,
              color: AppColors.warning,
            ),
            _buildStatCard(
              title: 'إجمالي الميزانية',
              value: '${(_statsData?['total_budget'] ?? 0.0).toStringAsFixed(0)} ₪',
              icon: Icons.attach_money,
              color: AppColors.success,
            ),
            _buildStatCard(
              title: 'متوسط العروض',
              value: (_statsData?['avg_bids_per_tender'] ?? 0.0).toStringAsFixed(1),
              icon: Icons.assessment,
              color: AppColors.info,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: color.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.gray,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
  Future<void> _loadProfileData() async {
    if (!mounted) return;
    
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    
    try {
      // جلب بيانات المستخدم من التخزين المحلي
      final userDataString = _storage.getUserData();
      if (userDataString != null) {
        _userData = jsonDecode(userDataString as String);
      }
      
      // جلب بيانات البروفايل من الخادم
      _profileData = await _profileService.getProviderProfile();
      
      // تعبئة الحقول
      if (_profileData != null) {
        _nameController.text = _profileData!['name'] ?? _userData?['name'] ?? '';
        _phoneController.text = _profileData!['phone'] ?? _userData?['phone'] ?? '';
        _companyNameController.text = _profileData!['company_name'] ?? _userData?['company_name'] ?? '';
        
        // بيانات الشركة الإضافية
        _bankNameController.text = _profileData!['bank_name'] ?? _userData?['bank_name'] ?? '';
        _bankAccountController.text = _profileData!['bank_account_number'] ?? _userData?['bank_account_number'] ?? '';
        _authorizedPersonController.text = _profileData!['authorized_person_name'] ?? _userData?['authorized_person_name'] ?? '';
        _authorizedTitleController.text = _profileData!['authorized_person_title'] ?? _userData?['authorized_person_title'] ?? '';
        _addressController.text = _profileData!['address'] ?? _userData?['address'] ?? '';
      }
      
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('❌ خطأ في تحميل بيانات الشركة: $e');
      
      // استخدام البيانات المخزنة محلياً كبديل
      if (_userData != null) {
        _nameController.text = _userData?['name'] ?? '';
        _phoneController.text = _userData?['phone'] ?? '';
        _companyNameController.text = _userData?['company_name'] ?? '';
        _bankNameController.text = _userData?['bank_name'] ?? '';
        _bankAccountController.text = _userData?['bank_account_number'] ?? '';
        _authorizedPersonController.text = _userData?['authorized_person_name'] ?? '';
        _authorizedTitleController.text = _userData?['authorized_person_title'] ?? '';
        _addressController.text = _userData?['address'] ?? '';
      }
      
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'تم استخدام البيانات المخزنة محلياً';
        });
      }
    }
  }
  
  Future<void> _updateProfile() async {
    if (!_validateForm()) return;
    
    setState(() {
      _isUpdating = true;
      _errorMessage = null;
    });
    
    try {
      // إعداد البيانات - أزل رقم الهاتف إذا لم يتغير
      final updateData = {
        'name': _nameController.text.trim(),
        'company_name': _companyNameController.text.trim(),
        'bank_name': _bankNameController.text.trim(),
        'bank_account_number': _bankAccountController.text.trim(),
        'authorized_person_name': _authorizedPersonController.text.trim(),
        'authorized_person_title': _authorizedTitleController.text.trim(),
        'address': _addressController.text.trim(),
      };
      
      // فقط أضف رقم الهاتف إذا تغير عن القيمة الأصلية
      final currentPhone = _userData?['phone'] ?? '';
      final newPhone = _phoneController.text.trim();
      if (newPhone != currentPhone && newPhone.isNotEmpty) {
        updateData['phone'] = newPhone;
      }
      
      print('🔄 بدء تحديث بيانات الشركة...');
      print('📤 البيانات المرسلة: $updateData');
      
      // إرسال البيانات إلى السيرفر
      await _profileService.updateProfile(updateData);
      
      // تحديث البيانات المحلية
      if (_userData != null) {
        final updatedUserData = {
          ..._userData!,
          ...updateData,
        };
        
        await _storage.saveUserData(jsonEncode(updatedUserData));
        
        setState(() {
          _userData = updatedUserData;
        });
      }
      
      // إظهار رسالة نجاح
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('✅ تم تحديث بيانات الشركة بنجاح'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );
      }
      
    } catch (e) {
      print('❌ خطأ في تحديث بيانات الشركة: $e');
      
      // عرض رسالة الخطأ مباشرة من السيرفر
      String errorMessage = e.toString();
      
      // تنظيف رسالة الخطأ
      if (errorMessage.contains('Exception:')) {
        errorMessage = errorMessage.replaceAll('Exception:', '').trim();
      }
      
      setState(() {
        _errorMessage = errorMessage;
      });
      
      if (mounted) {
        // عرض رسالة الخطأ كـ SnackBar
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'إغلاق',
              textColor: Colors.white,
              onPressed: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
              },
            ),
          ),
        );
        
        // إذا كان الخطأ يتعلق برقم الهاتف، أبرز الحقل
        if (errorMessage.contains('phone')) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('⚠️ رقم الهاتف هذا مستخدم بالفعل. استخدم رقم آخر'),
              backgroundColor: AppColors.warning,
            ),
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  bool _validateForm() {
    // التحقق الأساسي
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('اسم المسؤول مطلوب'),
          backgroundColor: AppColors.error,
        ),
      );
      return false;
    }
    
    if (_phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('رقم الهاتف مطلوب'),
          backgroundColor: AppColors.error,
        ),
      );
      return false;
    }
    
    // التحقق من صحة رقم الهاتف
    final phone = _phoneController.text.trim();
    if (!RegExp(r'^[0-9]{10,15}$').hasMatch(phone)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('رقم الهاتف غير صالح. يجب أن يكون بين 10 و 15 رقم'),
          backgroundColor: AppColors.error,
        ),
      );
      return false;
    }
    
    if (_companyNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('اسم الشركة مطلوب'),
          backgroundColor: AppColors.error,
        ),
      );
      return false;
    }
    
    if (_bankAccountController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('رقم الحساب البنكي مطلوب'),
          backgroundColor: AppColors.error,
        ),
      );
      return false;
    }
    
    return true;
  }
  
  Future<void> _logout() async {
    try {
      await _storage.clearUserData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم تسجيل الخروج بنجاح'),
            backgroundColor: AppColors.success,
          ),
        );
        context.go('/login');
      }
    } catch (e) {
      print('Logout error: $e');
    }
  }
  
  Future<void> _changePassword() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تغيير كلمة المرور'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'كلمة المرور الحالية',
                prefixIcon: Icon(Icons.lock),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'كلمة المرور الجديدة',
                prefixIcon: Icon(Icons.lock_outline),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'تأكيد كلمة المرور الجديدة',
                prefixIcon: Icon(Icons.lock_reset),
              ),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('تم طلب تغيير كلمة المرور'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            child: const Text('تغيير'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'ملف الشركة',
        showBackButton: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.error),
            onPressed: _logout,
            tooltip: 'تسجيل الخروج',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadProfileData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // معلومات الحساب
                    _buildAccountInfoSection(),
                    const SizedBox(height: 24),
                    // الإحصائيات
                    if (_statsData != null) _buildStatsSection(),
                    const SizedBox(height: 24),
                    // نموذج التعديل
                    _buildEditFormSection(),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
    );
  }
  
  Widget _buildAccountInfoSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _userData?['name'] ?? 'شركة محترمة',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _userData?['email'] ?? '',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.gray,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'شركة',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // أيقونة الشركة
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary.withOpacity(0.1),
                    border: Border.all(
                      color: AppColors.primary.withOpacity(0.3),
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.business,
                    size: 40,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // معلومات الشركة
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_companyNameController.text.isNotEmpty)
                  _buildInfoItem(
                    Icons.business,
                    _companyNameController.text,
                  ),
                if (_companyNameController.text.isNotEmpty) const SizedBox(height: 12),
                
                _buildInfoItem(
                  Icons.phone,
                  _phoneController.text.isNotEmpty ? _phoneController.text : 'غير متوفر',
                ),
                const SizedBox(height: 12),
                
                if (_bankNameController.text.isNotEmpty)
                  _buildInfoItem(
                    Icons.account_balance,
                    _bankNameController.text,
                  ),
                if (_bankNameController.text.isNotEmpty) const SizedBox(height: 12),
                
                if (_bankAccountController.text.isNotEmpty)
                  _buildInfoItem(
                    Icons.credit_card,
                    _bankAccountController.text,
                  ),
                if (_bankAccountController.text.isNotEmpty) const SizedBox(height: 12),
                
                if (_authorizedPersonController.text.isNotEmpty)
                  _buildInfoItem(
                    Icons.person_pin,
                    '${_authorizedPersonController.text} - ${_authorizedTitleController.text}',
                  ),
                if (_authorizedPersonController.text.isNotEmpty) const SizedBox(height: 12),
                
                if (_addressController.text.isNotEmpty)
                  _buildInfoItem(
                    Icons.location_on,
                    _addressController.text,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildInfoItem(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: AppColors.darkGray,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }
  
  Widget _buildEditFormSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'تعديل بيانات الشركة',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            
            // رسالة الخطأ
            if (_errorMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: _errorMessage!.contains('مخزنة') 
                    ? AppColors.info.withOpacity(0.1) 
                    : AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _errorMessage!.contains('مخزنة')
                      ? AppColors.info.withOpacity(0.3)
                      : AppColors.error.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _errorMessage!.contains('مخزنة') 
                        ? Icons.info_outline 
                        : Icons.error_outline,
                      color: _errorMessage!.contains('مخزنة') 
                        ? AppColors.info 
                        : AppColors.error,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(
                          color: _errorMessage!.contains('مخزنة')
                            ? AppColors.info
                            : AppColors.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            
            // حقل اسم المسؤول
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'اسم المسؤول',
                prefixIcon: const Icon(Icons.person),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            
            // حقل رقم الهاتف
            TextFormField(
              controller: _phoneController,
              decoration: InputDecoration(
                labelText: 'رقم الهاتف',
                prefixIcon: const Icon(Icons.phone),
                hintText: _userData?['phone'] ?? 'مثال: 0591234567',
                helperText: 'رقم الهاتف الحالي: ${_userData?['phone'] ?? 'غير محدد'}',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),
            
            // حقل اسم الشركة
            TextFormField(
              controller: _companyNameController,
              decoration: InputDecoration(
                labelText: 'اسم الشركة',
                prefixIcon: const Icon(Icons.business),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            
            // حقل اسم البنك
            TextFormField(
              controller: _bankNameController,
              decoration: InputDecoration(
                labelText: 'اسم البنك',
                prefixIcon: const Icon(Icons.account_balance),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            
            // حقل رقم الحساب البنكي
            TextFormField(
              controller: _bankAccountController,
              decoration: InputDecoration(
                labelText: 'رقم الحساب البنكي',
                prefixIcon: const Icon(Icons.credit_card),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            
            // حقل الشخص المفوض
            TextFormField(
              controller: _authorizedPersonController,
              decoration: InputDecoration(
                labelText: 'اسم الشخص المفوض',
                prefixIcon: const Icon(Icons.person_pin),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            
            // حقل المنصب
            TextFormField(
              controller: _authorizedTitleController,
              decoration: InputDecoration(
                labelText: 'المنصب',
                prefixIcon: const Icon(Icons.work),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            
            // حقل العنوان
            TextFormField(
              controller: _addressController,
              decoration: InputDecoration(
                labelText: 'العنوان',
                prefixIcon: const Icon(Icons.location_on),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 24),
            
            // أزرار الإجراءات
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isUpdating ? null : _changePassword,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      side: BorderSide(color: AppColors.primary),
                    ),
                    child: const Text('تغيير كلمة المرور'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isUpdating ? null : _updateProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: _isUpdating
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('حفظ التعديلات'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}