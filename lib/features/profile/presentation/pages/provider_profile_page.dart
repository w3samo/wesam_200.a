// lib/features/profile/presentation/pages/provider_profile_page.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/services/provider_service.dart';
import 'package:tenders_platform/core/services/profile_service.dart';
import 'package:tenders_platform/core/utils/storage.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';

import '../../../../core/services/user_switch_service.dart';

class ProviderProfilePage extends StatefulWidget {
  const ProviderProfilePage({super.key});

  @override
  State<ProviderProfilePage> createState() => _ProviderProfilePageState();
}

class _ProviderProfilePageState extends State<ProviderProfilePage> {
  final ProfileService _profileService = ProfileService();
  final ProviderService _providerService = ProviderService();
  final Storage _storage = Storage();
  final UserSwitchService _userSwitchService = UserSwitchService();
  bool _isSwitching = false;
  Map<String, dynamic>? _switchRequest;
  // بيانات المستخدم
  Map<String, dynamic>? _userData;
  Map<String, dynamic>? _profileData;
  Map<String, dynamic>? _statsData;

  // حالة التحميل
  bool _isLoading = true;
  bool _isUpdating = false;
  bool _isLoadingStats = false;
  String? _errorMessage;

  // تأكد من وجود Storage
  // حقول النموذج
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _companyController = TextEditingController();
  final _bioController = TextEditingController();
  final _websiteController = TextEditingController();
  final _addressController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProfileData();
    _checkSwitchStatus();
  }
// دالة للتحقق من حالة التحويل
  Future<void> _checkSwitchStatus() async {
    try {
      final status = await _userSwitchService.checkSwitchRequestStatus();
      if (status['success'] == true && status['has_request'] == true) {
        setState(() {
          _switchRequest = status['request_data'];
        });
      }
    } catch (e) {
      print('❌ خطأ في التحقق من حالة التحويل: $e');
    }
  }

  // دالة لتحويل نوع المستخدم

  // أضف هذا الويدجت في buildEditFormSection أو في مكان مناسب:
  Future<Widget> _buildSwitchUserTypeSection() async {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.withOpacity(0.3)),
      ),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
      Row(
      children: [
      Icon(Icons.switch_account, color: Colors.orange),
      const SizedBox(width: 10),
      const Text(
        'تحويل نوع الحساب',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
          color: Colors.orange,
        ),
      ),
      ],
    ),
    const SizedBox(height: 10),
    const Text(
    'يمكنك تحويل حسابك من مزود خدمة إلى طالب خدمة والعكس',
    style: TextStyle(
    color: Colors.orange,
    fontSize: 14,
    ),
    ),
    const SizedBox(height: 15),

    if (_switchRequest != null)
    Container(
    padding: const EdgeInsets.all(12),
    margin: const EdgeInsets.only(bottom: 10),
    decoration: BoxDecoration(
    color: Colors.blue.withOpacity(0.1),
    borderRadius: BorderRadius.circular(8),
    border: Border.all(color: Colors.blue.withOpacity(0.3)),
    ),
    child: Row(
    children: [
    Icon(Icons.pending_actions, color: Colors.blue),
    const SizedBox(width: 10),
    Expanded(
    child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
    Text(
    'طلب تحويل قيد المراجعة',
    style: TextStyle(
    fontWeight: FontWeight.bold,
    color: Colors.blue,
    ),
    ),
    Text(
    'الحالة: ${_switchRequest?['status'] ?? 'قيد الانتظار'}',
    style: TextStyle(
    fontSize: 12,
    color: Colors.blue,
    ),
    ),
    ],
    ),
    ),
    TextButton(
    onPressed: () {
    // إلغاء الطلب
    _cancelSwitchRequest();
    },
    child: const Text(
    'إلغاء',
    style: TextStyle(color: Colors.red),
    ),
    ),
    ],
    ),
    ),

    ElevatedButton.icon(
    onPressed: _isSwitching ? null : _switchUserType,
    icon: Icon(
    _isSwitching ? Icons.hourglass_empty : Icons.switch_account,
    ),
    label: _isSwitching
    ? const Text('جاري التحويل...')
        : const Text('التحول إلى طالب خدمة'),
    style: ElevatedButton.styleFrom(
    backgroundColor: Colors.orange,
    foregroundColor: Colors.white,
    minimumSize: const Size(double.infinity, 50),
    shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(10),
    ),
    ),
    ),

    const SizedBox(height: 10),

    if (await _storage.isSwitchedUser())
    OutlinedButton.icon(
    onPressed: () async {
    final result = await _userSwitchService.revertToOriginalType();
    if (result['success'] == true && mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
    content: Text(result['message']),
    backgroundColor: AppColors.success,
    ),
    );
    context.go('/provider/dashboard');
    }
    },
    icon: const Icon(Icons.reply),
    label: const Text('العودة إلى النوع الأصلي'),
    style: OutlinedButton.styleFrom(
    minimumSize: const Size(double.infinity, 50),
    side: const BorderSide(color: Colors.orange),
    shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(10),
    ),
    ),
    ),
    ],
    ),
    );
  }

  // دالة لإلغاء طلب التحويل
  Future<void> _cancelSwitchRequest() async {
    try {
      await _storage.clearSwitchRequest();
      setState(() {
        _switchRequest = null;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إلغاء طلب التحويل'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      print('❌ خطأ في إلغاء طلب التحويل: $e');
    }
  }
  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _companyController.dispose();
    _bioController.dispose();
    _websiteController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _loadProfileData() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      print('🔍 بدء تحميل بيانات البروفايل...');

      // جلب بيانات المستخدم من التخزين المحلي
      final userDataString = await _storage.getUserData();
      if (userDataString != null) {
        _userData = jsonDecode(userDataString);
        print('📱 بيانات المستخدم المحلية: ${_userData?['name']}');
      }

      // جلب بيانات البروفايل من الخادم
      print('🌐 جلب بيانات البروفايل من السيرفر...');
      _profileData = await _profileService.getProviderProfile();
      print('✅ تم جلب بيانات البروفايل');

      // جلب الإحصائيات
      await _loadStatsData();

      // تعبئة الحقول
      if (_profileData != null) {
        _nameController.text = _profileData!['name'] ?? _userData?['name'] ?? '';
        _phoneController.text = _profileData!['phone'] ?? _userData?['phone'] ?? '';
        _companyController.text = _profileData!['company_name'] ?? _profileData!['business_name'] ?? '';
        _bioController.text = _profileData!['bio'] ?? '';
        _websiteController.text = _profileData!['website'] ?? '';
        _addressController.text = _profileData!['address'] ?? '';
      }

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }

      print('✅ تم تحميل جميع البيانات بنجاح');
    } catch (e) {
      print('❌ خطأ في تحميل بيانات البروفايل: $e');

      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'فشل في تحميل بيانات البروفايل: $e';
        });
      }
    }
  }

  Future<void> _loadStatsData() async {
    if (!mounted) return;

    setState(() {
      _isLoadingStats = true;
    });

    try {
      print('📊 جلب الإحصائيات...');

      // استخدام ProviderService بدلاً من ProfileService
      _statsData = await _providerService.getProfileStats();

      print('✅ تم جلب الإحصائيات');
      print('📈 بيانات الإحصائيات:');
      print('  - العروض النشطة: ${_statsData?['activeBids']}');
      print('  - العروض الرابحة: ${_statsData?['wonBids']}');
      print('  - المناقصات المتاحة: ${_statsData?['availableTenders']}');
      print('  - إجمالي الأرباح: ${_statsData?['totalEarnings']}');
      print('  - عدد الوثائق: ${_statsData?['documentsCount']}');
      print('  - موثق: ${_statsData?['certified']}');

      if (mounted) {
        setState(() {
          _isLoadingStats = false;
        });
      }
    } catch (e) {
      print('❌ خطأ في جلب الإحصائيات: $e');

      if (mounted) {
        setState(() {
          _isLoadingStats = false;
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
      final updateData = {
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'company_name': _companyController.text.trim(),
        'bio': _bioController.text.trim(),
        'website': _websiteController.text.trim(),
        'address': _addressController.text.trim(),
      };

      await _profileService.updateProviderProfile(updateData);

      // تحديث بيانات المستخدم في التخزين المحلي
      final updatedUserData = {
        ...?_userData,
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
      };
      await _storage.saveUserData(jsonEncode(updatedUserData));

      // إعادة تحميل البيانات
      await _loadProfileData();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم تحديث الملف الشخصي بنجاح'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      print('❌ خطأ في تحديث البروفايل: $e');

      if (mounted) {
        setState(() {
          _errorMessage = 'فشل في تحديث الملف الشخصي';
        });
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
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الاسم مطلوب'),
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

  Future<void> _uploadDocument() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('ميزة رفع المستندات قيد التطوير'),
        backgroundColor: AppColors.info,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'الملف الشخصي',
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
              _buildStatsSection(),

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
                        _userData?['name'] ?? 'مورد محترم',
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
                      Row(
                        children: [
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
                              'مزود خدمة',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (_statsData?['certified'] == true)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.success.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.verified, size: 12, color: AppColors.success),
                                  const SizedBox(width: 4),
                                  Text(
                                    'موثق',
                                    style: TextStyle(
                                      color: AppColors.success,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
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
                    Icons.person,
                    size: 40,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoItem(
                  Icons.phone,
                  _userData?['phone'] ?? 'غير متوفر',
                ),
                const SizedBox(height: 12),
                if (_profileData?['company_name'] != null && _profileData!['company_name'].isNotEmpty)
                  _buildInfoItem(
                    Icons.business,
                    _profileData!['company_name'],
                  ),
                const SizedBox(height: 12),
                if (_profileData?['address'] != null && _profileData!['address'].isNotEmpty)
                  _buildInfoItem(
                    Icons.location_on,
                    _profileData!['address'],
                  ),
                const SizedBox(height: 12),
                if (_profileData?['website'] != null && _profileData!['website'].isNotEmpty)
                  _buildInfoItem(
                    Icons.language,
                    _profileData!['website'],
                  ),
              ],
            ),

            const SizedBox(height: 20),

            if (_profileData?['bio'] != null && _profileData!['bio'].isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'نبذة عني:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _profileData!['bio'],
                    style: TextStyle(
                      color: AppColors.darkGray,
                      fontSize: 14,
                      height: 1.5,
                    ),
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

  Widget _buildStatsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'إحصائيات الحساب',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            IconButton(
              onPressed: _isLoadingStats ? null : _loadStatsData,
              icon: Icon(
                Icons.refresh,
                color: _isLoadingStats ? AppColors.gray : AppColors.primary,
              ),
              tooltip: 'تحديث الإحصائيات',
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (_isLoadingStats)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.lightGray),
            ),
            child: const Center(
              child: Column(
                children: [
                  SizedBox(
                    width: 30,
                    height: 30,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(height: 12),
                  Text('جاري تحميل الإحصائيات...'),
                ],
              ),
            ),
          )
        else if (_statsData != null)
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.3,
            children: [
              _buildStatCard(
                title: 'عروض نشطة',
                value: (_statsData?['activeBids'] ?? 0).toString(),
                icon: Icons.assignment_turned_in_outlined,
                color: AppColors.primary,
              ),
              _buildStatCard(
                title: 'عروض ربحتها',
                value: (_statsData?['wonBids'] ?? 0).toString(),
                icon: Icons.emoji_events_outlined,
                color: AppColors.success,
              ),
              _buildStatCard(
                title: 'مناقصات متاحة',
                value: (_statsData?['availableTenders'] ?? 0).toString(),
                icon: Icons.list_alt_outlined,
                color: AppColors.secondary,
              ),
              _buildStatCard(
                title: 'إجمالي الأرباح',
                value: '${(_statsData?['totalEarnings'] ?? 0.0).toStringAsFixed(0)} ₪',
                icon: Icons.attach_money_outlined,
                color: AppColors.info,
              ),
              if (_statsData?['bidsCount'] != null)
                _buildStatCard(
                  title: 'إجمالي العروض',
                  value: (_statsData?['bidsCount'] ?? 0).toString(),
                  icon: Icons.request_quote_outlined,
                  color: AppColors.warning,
                ),
              if (_statsData?['documentsCount'] != null)
                _buildStatCard(
                  title: 'الوثائق',
                  value: (_statsData?['documentsCount'] ?? 0).toString(),
                  icon: Icons.description_outlined,
                  color: AppColors.primaryLight,
                ),
            ],
          )
        else
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.lightGray),
            ),
            child: const Center(
              child: Text(
                'لا توجد بيانات إحصائية متاحة',
                style: TextStyle(color: AppColors.gray),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: color.withOpacity(0.2),
                    width: 1.5,
                  ),
                ),
                child: Icon(icon, size: 20, color: color),
              ),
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
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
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
              'تعديل الملف الشخصي',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),

            if (_errorMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.error.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: AppColors.error),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: AppColors.error),
                      ),
                    ),
                  ],
                ),
              ),

            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'الاسم الكامل',
                prefixIcon: const Icon(Icons.person),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _phoneController,
              decoration: InputDecoration(
                labelText: 'رقم الهاتف',
                prefixIcon: const Icon(Icons.phone),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _companyController,
              decoration: InputDecoration(
                labelText: 'اسم الشركة (اختياري)',
                prefixIcon: const Icon(Icons.business),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _addressController,
              decoration: InputDecoration(
                labelText: 'العنوان (اختياري)',
                prefixIcon: const Icon(Icons.location_on),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _websiteController,
              decoration: InputDecoration(
                labelText: 'الموقع الإلكتروني (اختياري)',
                prefixIcon: const Icon(Icons.language),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _bioController,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: 'نبذة عنك (اختياري)',
                alignLabelWithHint: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 24),

            // قسم تحويل نوع الحساب
            _buildUserSwitchSection(),
            const SizedBox(height: 16),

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

            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.lightGray.withOpacity(0.3),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.lightGray),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'المستندات والشهادات',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'يمكنك رفع المستندات والشهادات لإثبات خبرتك',
                    style: TextStyle(
                      color: AppColors.gray,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _uploadDocument,
                    icon: const Icon(Icons.upload_file),
                    label: const Text('رفع مستند'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(color: AppColors.primary),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

// دالة لبناء قسم تحويل نوع الحساب
  Widget _buildUserSwitchSection() {
    return FutureBuilder<Map<String, dynamic>>(
      future: _getUserSwitchInfo(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange.withOpacity(0.3)),
            ),
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final bool isSwitched = snapshot.data?['isSwitched'] ?? false;
        final Map<String, dynamic>? switchRequest = snapshot.data?['switchRequest'];

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.orange.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.orange.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.switch_account, color: Colors.orange),
                  const SizedBox(width: 10),
                  const Text(
                    'تحويل نوع الحساب',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.orange,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                'يمكنك تحويل حسابك من مزود خدمة إلى طالب خدمة والعكس',
                style: TextStyle(
                  color: Colors.orange,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 15),

              // عرض حالة طلب التحويل المعلق
              if (switchRequest != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.pending_actions, color: Colors.blue),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'طلب تحويل قيد المراجعة',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                            Text(
                              'الحالة: ${switchRequest['status'] ?? 'قيد الانتظار'}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.blue,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          await _storage.clearSwitchRequest();
                          // تحديث الواجهة
                          setState(() {});
                        },
                        child: const Text(
                          'إلغاء',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ),

              // زر التحويل
              ElevatedButton.icon(
                onPressed: _isSwitching ? null : () => _switchUserType(),
                icon: Icon(
                  _isSwitching ? Icons.hourglass_empty : Icons.switch_account,
                ),
                label: _isSwitching
                    ? const Text('جاري التحويل...')
                    : const Text('التحول إلى طالب خدمة'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // زر العودة للنوع الأصلي (يظهر فقط إذا كان المستخدم متحول)
              if (isSwitched)
                OutlinedButton.icon(
                  onPressed: () async {
                    final result = await _userSwitchService.revertToOriginalType();
                    if (result['success'] == true && mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(result['message']),
                          backgroundColor: AppColors.success,
                        ),
                      );
                      // تحديث الواجهة
                      setState(() {});
                    }
                  },
                  icon: const Icon(Icons.reply),
                  label: const Text('العودة إلى النوع الأصلي'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    side: const BorderSide(color: Colors.orange),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

// دالة مساعدة لجلب معلومات التحويل
  Future<Map<String, dynamic>> _getUserSwitchInfo() async {
    final isSwitched = await _storage.isSwitchedUser();
    final switchRequest = await _storage.getSwitchRequest();

    return {
      'isSwitched': isSwitched,
      'switchRequest': switchRequest,
    };
  }

// دالة التحويل (تأكد من وجودها في الكلاس)
  Future<void> _switchUserType() async {
    if (_isSwitching) return;

    setState(() {
      _isSwitching = true;
    });

    try {
      // التحويل إلى "company" (طالب خدمة)
      final result = await _userSwitchService.switchUserTypeDirectly('company');

      if (result['success'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message']),
              backgroundColor: AppColors.success,
            ),
          );

          // تحديث الواجهة
          setState(() {});

          // إعادة التوجيه بعد تأخير قصير
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) {
              context.go('/company/dashboard');
            }
          });
        }
      } else {
        throw Exception(result['message']);
      }
    } catch (e) {
      print('❌ خطأ في تحويل نوع المستخدم: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('فشل في التحويل: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSwitching = false;
        });
      }
    }
  }
}