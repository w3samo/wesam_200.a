import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/constants/strings.dart'; // ✅ إضافة
import 'package:tenders_platform/core/services/profile_service.dart';
import 'package:tenders_platform/core/utils/storage.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';
import '../../../../core/services/user_switch_service.dart';

class CompanyProfilePage extends StatefulWidget {
  const CompanyProfilePage({super.key});

  @override
  State<CompanyProfilePage> createState() => _CompanyProfilePageState();
}

class _CompanyProfilePageState extends State<CompanyProfilePage> {
  final ProfileService _profileService = ProfileService();
  final Storage _storage = Storage();
  final UserSwitchService _userSwitchService = UserSwitchService();

  // بيانات المستخدم
  Map<String, dynamic>? _userData;
  Map<String, dynamic>? _profileData;

  // حالة التحميل
  bool _isLoading = true;
  bool _isUpdating = false;
  bool _isSwitching = false;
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

    if (token == null || token.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.noTokenWarning(context)), // ✅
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
        Text(
          AppStrings.companyStats(context), // ✅
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final crossAxisCount = width >= 1100
                ? 3
                : width >= 700
                    ? 2
                    : 1;

            return GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: crossAxisCount == 1 ? 2.8 : 1.3,
              children: [
                _buildStatCard(
                  title: AppStrings.totalTenders(context), // ✅
                  value: (_statsData?['total_tenders'] ?? 0).toString(),
                  icon: Icons.assignment,
                  color: AppColors.primary,
                ),
                _buildStatCard(
                  title: AppStrings.activeTenders(context), // ✅
                  value: (_statsData?['active_tenders'] ?? 0).toString(),
                  icon: Icons.trending_up,
                  color: AppColors.warning,
                ),
                _buildStatCard(
                  title: AppStrings.averageBids(context), // ✅
                  value: (_statsData?['avg_bids_per_tender'] ?? 0.0)
                      .toStringAsFixed(1),
                  icon: Icons.assessment,
                  color: AppColors.info,
                ),
              ],
            );
          },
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
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: color.withValues(alpha: 0.1),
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
              style: const TextStyle(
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
      final userDataString = await _storage.getUserData();
      if (userDataString != null) {
        _userData = jsonDecode(userDataString);
      }

      // جلب بيانات البروفايل من الخادم
      _profileData = await _profileService.getProviderProfile();

      // تعبئة الحقول
      if (_profileData != null) {
        _nameController.text =
            _profileData!['name'] ?? _userData?['name'] ?? '';
        _phoneController.text =
            _profileData!['phone'] ?? _userData?['phone'] ?? '';
        _companyNameController.text =
            _profileData!['company_name'] ?? _userData?['company_name'] ?? '';

        // بيانات طالب الخدمة الإضافية
        _bankNameController.text =
            _profileData!['bank_name'] ?? _userData?['bank_name'] ?? '';
        _bankAccountController.text = _profileData!['bank_account_number'] ??
            _userData?['bank_account_number'] ??
            '';
        _authorizedPersonController.text =
            _profileData!['authorized_person_name'] ??
                _userData?['authorized_person_name'] ??
                '';
        _authorizedTitleController.text =
            _profileData!['authorized_person_title'] ??
                _userData?['authorized_person_title'] ??
                '';
        _addressController.text =
            _profileData!['address'] ?? _userData?['address'] ?? '';
      }

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      // استخدام البيانات المخزنة محلياً كبديل
      if (_userData != null) {
        _nameController.text = _userData?['name'] ?? '';
        _phoneController.text = _userData?['phone'] ?? '';
        _companyNameController.text = _userData?['company_name'] ?? '';
        _bankNameController.text = _userData?['bank_name'] ?? '';
        _bankAccountController.text = _userData?['bank_account_number'] ?? '';
        _authorizedPersonController.text =
            _userData?['authorized_person_name'] ?? '';
        _authorizedTitleController.text =
            _userData?['authorized_person_title'] ?? '';
        _addressController.text = _userData?['address'] ?? '';
      }

      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = AppStrings.usingLocalData(context); // ✅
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
            content: Text(AppStrings.profileUpdated(context)), // ✅
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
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
              label: AppStrings.close(context), // ✅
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
              content: Text(AppStrings.phoneAlreadyUsed(context)), // ✅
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
        SnackBar(
          content: Text(AppStrings.nameRequired(context)), // ✅
          backgroundColor: AppColors.error,
        ),
      );
      return false;
    }

    if (_phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.phoneRequired(context)), // ✅
          backgroundColor: AppColors.error,
        ),
      );
      return false;
    }

    // التحقق من صحة رقم الهاتف
    final phone = _phoneController.text.trim();
    if (!RegExp(r'^[0-9]{10,15}$').hasMatch(phone)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.invalidPhone(context)), // ✅
          backgroundColor: AppColors.error,
        ),
      );
      return false;
    }

    if (_companyNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.companyNameRequired(context)), // ✅
          backgroundColor: AppColors.error,
        ),
      );
      return false;
    }

    if (_bankAccountController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.bankAccountRequired(context)), // ✅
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
          SnackBar(
            content: Text(AppStrings.logoutSuccess(context)), // ✅
            backgroundColor: AppColors.success,
          ),
        );
        context.go('/login');
      }
    } catch (e) {
      // Best-effort: failure is intentionally ignored here.
    }
  }

  Future<void> _switchToProvider() async {
    if (_isSwitching) return;

    setState(() {
      _isSwitching = true;
    });

    try {
      final result =
          await _userSwitchService.switchUserTypeDirectly('provider');
      if (!mounted) return;

      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم التحويل إلى حساب مزود الخدمة بنجاح'),
            backgroundColor: AppColors.success,
          ),
        );
        context.go('/provider/dashboard');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'فشل التحويل'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تعذر التحويل: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSwitching = false;
        });
      }
    }
  }

  Future<void> _changePassword() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.changePassword(context)), // ✅
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              decoration: InputDecoration(
                labelText: AppStrings.currentPassword(context), // ✅
                prefixIcon: const Icon(Icons.lock),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: InputDecoration(
                labelText: AppStrings.newPassword(context), // ✅
                prefixIcon: const Icon(Icons.lock_outline),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: InputDecoration(
                labelText: AppStrings.confirmNewPassword(context), // ✅
                prefixIcon: const Icon(Icons.lock_reset),
              ),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppStrings.cancel(context)), // ✅
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content:
                      Text(AppStrings.passwordChangeRequested(context)), // ✅
                  backgroundColor: AppColors.success,
                ),
              );
            },
            child: Text(AppStrings.change(context)), // ✅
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
        title: AppStrings.companyProfile(context), // ✅
        showBackButton: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.error),
            onPressed: _logout,
            tooltip: AppStrings.logout(context), // ✅
          ),
        ],
      ),
      body: Stack(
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
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _loadProfileData,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1080),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.95),
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.06),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildAccountInfoSection(),
                              const SizedBox(height: 24),
                              _buildSwitchAccountSection(),
                              const SizedBox(height: 24),
                              if (_statsData != null) _buildStatsSection(),
                              const SizedBox(height: 24),
                              _buildEditFormSection(),
                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
        ],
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
                        _userData?['name'] ??
                            AppStrings.companyName(context), // ✅
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _userData?['email'] ?? '',
                        style: const TextStyle(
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
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          AppStrings.company(context), // ✅
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // أيقونة طالب الخدمة
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary.withValues(alpha: 0.1),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.3),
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

            // معلومات طالب الخدمة
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_companyNameController.text.isNotEmpty)
                  _buildInfoItem(
                    Icons.business,
                    _companyNameController.text,
                  ),
                if (_companyNameController.text.isNotEmpty)
                  const SizedBox(height: 12),
                _buildInfoItem(
                  Icons.phone,
                  _phoneController.text.isNotEmpty
                      ? _phoneController.text
                      : AppStrings.notAvailable(context), // ✅
                ),
                const SizedBox(height: 12),
                if (_bankNameController.text.isNotEmpty)
                  _buildInfoItem(
                    Icons.account_balance,
                    _bankNameController.text,
                  ),
                if (_bankNameController.text.isNotEmpty)
                  const SizedBox(height: 12),
                if (_bankAccountController.text.isNotEmpty)
                  _buildInfoItem(
                    Icons.credit_card,
                    _bankAccountController.text,
                  ),
                if (_bankAccountController.text.isNotEmpty)
                  const SizedBox(height: 12),
                if (_authorizedPersonController.text.isNotEmpty)
                  _buildInfoItem(
                    Icons.person_pin,
                    '${_authorizedPersonController.text} - ${_authorizedTitleController.text}',
                  ),
                if (_authorizedPersonController.text.isNotEmpty)
                  const SizedBox(height: 12),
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
            style: const TextStyle(
              color: AppColors.darkGray,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSwitchAccountSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.switch_account, color: AppColors.info),
                SizedBox(width: 8),
                Text(
                  'تحويل نوع الحساب',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              'يمكنك التحويل إلى حساب مزود الخدمة مع الاحتفاظ ببيانات حساب طالب الخدمة.',
              style: TextStyle(color: AppColors.gray),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isSwitching ? null : _switchToProvider,
                icon: Icon(
                  _isSwitching ? Icons.hourglass_empty : Icons.engineering,
                ),
                label: Text(
                  _isSwitching ? 'جاري التحويل...' : 'التحويل إلى مزود خدمة',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.info,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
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
            Text(
              AppStrings.editCompanyProfile(context), // ✅
              style: const TextStyle(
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
                  color: _errorMessage!
                          .contains(AppStrings.localData(context)) // ✅
                      ? AppColors.info.withValues(alpha: 0.1)
                      : AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color:
                        _errorMessage!.contains(AppStrings.localData(context))
                            ? AppColors.info.withValues(alpha: 0.3)
                            : AppColors.error.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _errorMessage!.contains(AppStrings.localData(context))
                          ? Icons.info_outline
                          : Icons.error_outline,
                      color:
                          _errorMessage!.contains(AppStrings.localData(context))
                              ? AppColors.info
                              : AppColors.error,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(
                          color: _errorMessage!
                                  .contains(AppStrings.localData(context))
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
                labelText: AppStrings.managerName(context), // ✅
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
                labelText: AppStrings.phoneNumber(context), // ✅
                prefixIcon: const Icon(Icons.phone),
                hintText: _userData?['phone'] ??
                    AppStrings.phoneExample(context), // ✅
                helperText:
                    '${AppStrings.currentPhone(context)}: ${_userData?['phone'] ?? AppStrings.notSpecified(context)}', // ✅
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),

            // حقل اسم طالب الخدمة
            TextFormField(
              controller: _companyNameController,
              decoration: InputDecoration(
                labelText: AppStrings.companyName(context), // ✅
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
                labelText: AppStrings.bankName(context), // ✅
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
                labelText: AppStrings.bankAccountNumber(context), // ✅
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
                labelText: AppStrings.authorizedPersonName(context), // ✅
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
                labelText: AppStrings.authorizedPersonTitle(context), // ✅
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
                labelText: AppStrings.address(context), // ✅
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
                      side: const BorderSide(color: AppColors.primary),
                    ),
                    child: Text(AppStrings.changePassword(context)), // ✅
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
                        : Text(AppStrings.saveChanges(context)), // ✅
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
