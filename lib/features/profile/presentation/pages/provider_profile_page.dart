import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:dio/dio.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/constants/strings.dart'; // ✅ إضافة
import 'package:tenders_platform/core/services/provider_service.dart';
import 'package:tenders_platform/core/services/profile_service.dart';
import 'package:tenders_platform/core/utils/storage.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';
import 'package:tenders_platform/shared/widgets/layout/dashboard_page_background.dart';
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

  // === البيانات ===
  Map<String, dynamic>? _userData;
  Map<String, dynamic>? _profileData;
  Map<String, dynamic>? _statsData;
  List<Map<String, dynamic>> _documents = [];

  // === الحقول ===
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _companyController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  final TextEditingController _websiteController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _documentNotesController =
      TextEditingController();

  // === الحالات ===
  bool _isLoading = true;
  bool _isUpdating = false;
  bool _isLoadingStats = false;
  bool _isUploadingDocument = false;
  bool _isSwitching = false;
  bool _isCertificationRequested = false;
  String? _errorMessage;
  String? _selectedDocumentType;
  Timer? _statsRefreshTimer;

  // === أنواع المستندات ===
  // في أعلى الملف، بعد الـ State وقبل initState، عدل تعريف _documentTypes
  final List<Map<String, String>> _documentTypes = [
    {'value': 'id_card', 'label': 'بطاقة هوية'}, // استخدام نصوص عربية مؤقتاً
    {'value': 'trade_license', 'label': 'رخصة تجارية'},
    {'value': 'tax_card', 'label': 'بطاقة ضريبية'},
    {'value': 'commercial_register', 'label': 'سجل تجاري'},
    {'value': 'other', 'label': 'وثيقة أخرى'},
  ];

  @override
  void initState() {
    super.initState();
    _loadProfileData();
    _checkSwitchStatus();
    _startStatsAutoRefresh();
  }

  @override
  void dispose() {
    _statsRefreshTimer?.cancel();
    _nameController.dispose();
    _phoneController.dispose();
    _companyController.dispose();
    _bioController.dispose();
    _websiteController.dispose();
    _addressController.dispose();
    _documentNotesController.dispose();
    super.dispose();
  }

  // === دالة رفع المستندات الموحدة ===
  Future<void> _uploadDocument() async {
    if (_selectedDocumentType == null) {
      _showError(AppStrings.selectDocumentType(context)); // ✅
      return;
    }

    setState(() {
      _isUploadingDocument = true;
    });

    try {
      // === طريقة موحدة تعمل على جميع المنصات ===
      final filePickerResult = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
        allowMultiple: false,
        withData: true, // ⭐ هذا الأهم - يجلب الـ bytes مباشرة
      );

      if (filePickerResult == null || filePickerResult.files.isEmpty) {
        setState(() {
          _isUploadingDocument = false;
        });
        return;
      }

      final pickedFile = filePickerResult.files.single;

      // ⭐ التحقق من وجود الـ bytes (المهم للـ Web)
      if (pickedFile.bytes == null) {
        if (!mounted) return;
        throw Exception(AppStrings.cannotReadFile(context)); // ✅
      }

      // ⭐ التحقق من حجم الملف (5MB كحد أقصى)
      if (pickedFile.bytes!.length > 5 * 1024 * 1024) {
        if (!mounted) return;
        _showError(AppStrings.fileTooLarge(context)); // ✅
        setState(() {
          _isUploadingDocument = false;
        });
        return;
      }

      // ⭐ طريقة واحدة تعمل على جميع المنصات - استخدام الـ bytes فقط
      final formData = FormData.fromMap({
        'document_type': _selectedDocumentType,
        'notes': _documentNotesController.text.trim(),
      });

      // ⭐ إضافة الملف باستخدام الـ bytes فقط
      formData.files.add(MapEntry(
        'file',
        MultipartFile.fromBytes(
          pickedFile.bytes!, // ⭐ هذا يعمل على جميع المنصات
          filename: pickedFile.name,
        ),
      ));

      if (!mounted) return;
      // إظهار رسالة التحميل
      _showLoadingMessage(AppStrings.uploadingFile(context)); // ✅

      // رفع الملف
      final uploadResult = await _providerService.uploadDocument(formData);

      if (!mounted) return;
      // إخفاء رسالة التحميل
      ScaffoldMessenger.of(context).hideCurrentSnackBar();

      if (uploadResult['success'] == true) {
        await _loadDocuments();
        _documentNotesController.clear();
        _selectedDocumentType = null;

        if (!mounted) return;
        _showSuccess(uploadResult['message'] ??
            AppStrings.documentUploaded(context)); // ✅
      } else {
        if (!mounted) return;
        throw Exception(uploadResult['message'] ??
            AppStrings.documentUploadFailed(context)); // ✅
      }
    } catch (e) {
      String errorMessage = _getErrorMessage(e);
      _showError(errorMessage);
    } finally {
      if (mounted) {
        setState(() {
          _isUploadingDocument = false;
        });
      }
    }
  }

  // === دوال مساعدة للرسائل ===
  void _showError(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSuccess(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showLoadingMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const CircularProgressIndicator(
                color: Colors.white, strokeWidth: 2),
            const SizedBox(width: 12),
            Text(message),
          ],
        ),
        backgroundColor: const Color(0xFF0F5392),
        duration: const Duration(seconds: 30),
      ),
    );
  }

  String _getErrorMessage(dynamic e) {
    final error = e.toString();

    if (error.contains('path') || error.contains('bytes')) {
      return AppStrings.fileReadError(context); // ✅
    } else if (error.contains('size') || error.contains('5')) {
      return AppStrings.fileTooLarge(context); // ✅
    } else if (error.contains('type') || error.contains('extension')) {
      return AppStrings.fileTypeNotAllowed(context); // ✅
    } else if (error.contains('timeout') || error.contains('Timeout')) {
      return AppStrings.timeoutError(context); // ✅
    } else if (error.contains('connection') || error.contains('Connection')) {
      return AppStrings.connectionError(context); // ✅
    } else if (error.contains('SocketException')) {
      return AppStrings.serverError(context); // ✅
    }

    return '${AppStrings.uploadFailed(context)}: ${error.split(':').first}'; // ✅
  }

  // === باقي الدوال كما هي بدون تغيير ===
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

      // جلب الإحصائيات
      await _loadStatsData();

      // جلب المستندات
      await _loadDocuments();

      // تعبئة الحقول
      if (_profileData != null) {
        _nameController.text =
            _profileData!['name'] ?? _userData?['name'] ?? '';
        _phoneController.text =
            _profileData!['phone'] ?? _userData?['phone'] ?? '';
        _companyController.text = _profileData!['company_name'] ??
            _profileData!['business_name'] ??
            '';
        _bioController.text = _profileData!['bio'] ?? '';
        _websiteController.text = _profileData!['website'] ?? '';
        _addressController.text = _profileData!['address'] ?? '';
      }

      // التحقق من حالة طلب التوثيق
      _isCertificationRequested =
          _profileData?['certification_status'] == 'pending' ||
              _profileData?['certification_status'] == 'under_review';

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = AppStrings.profileLoadFailed(context); // ✅
        });
      }
    }
  }

  Future<void> _loadDocuments() async {
    try {
      _documents = await _providerService.getMyDocuments();
    } catch (e) {
      // Best-effort: failure is intentionally ignored here.
    }
  }

  Future<void> _loadStatsData() async {
    if (!mounted) return;

    setState(() {
      _isLoadingStats = true;
    });

    try {
      _statsData = await _providerService.getProfileStats();

      if (mounted) {
        setState(() {
          _isLoadingStats = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingStats = false;
        });
      }
    }
  }

  void _startStatsAutoRefresh() {
    _statsRefreshTimer?.cancel();
    _statsRefreshTimer = Timer.periodic(const Duration(seconds: 45), (_) {
      if (!mounted || _isLoadingStats || _isLoading) return;
      _loadStatsData();
    });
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
        _showSuccess(AppStrings.profileUpdated(context)); // ✅
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = AppStrings.profileUpdateFailed(context); // ✅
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
      _showError(AppStrings.nameRequired(context)); // ✅
      return false;
    }

    if (_phoneController.text.trim().isEmpty) {
      _showError(AppStrings.phoneRequired(context)); // ✅
      return false;
    }

    return true;
  }

  Future<void> _requestCertification() async {
    if (_documents.length < 2) {
      _showError(AppStrings.documentsRequired(context)); // ✅
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.requestCertification(context)), // ✅
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppStrings.confirmCertificationRequest(context)), // ✅
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF0F5392).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Text(
                    AppStrings.uploadedDocuments(context), // ✅
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${_documents.length} ${AppStrings.documents(context)}', // ✅
                    style: TextStyle(
                      color:
                          _documents.length >= 2 ? Colors.green : Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppStrings.cancel(context)), // ✅
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppStrings.sendRequest(context)), // ✅
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _providerService.requestCertification();

      setState(() {
        _isCertificationRequested = true;
      });

      if (!mounted) return;
      _showSuccess(AppStrings.certificationRequestSent(context)); // ✅
    } catch (e) {
      if (!mounted) return;
      _showError('${AppStrings.requestFailed(context)}: $e'); // ✅
    }
  }

  Future<void> _deleteDocument(int documentId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.deleteDocument(context)), // ✅
        content: Text(AppStrings.confirmDeleteDocument(context)), // ✅
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppStrings.cancel(context)), // ✅
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppStrings.delete(context)), // ✅
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _providerService.deleteDocument(documentId);
      await _loadDocuments();

      if (!mounted) return;
      _showSuccess(AppStrings.documentDeleted(context)); // ✅
    } catch (e) {
      if (!mounted) return;
      _showError('${AppStrings.deleteFailed(context)}: $e'); // ✅
    }
  }

  // === دوال تحويل نوع المستخدم ===
  Future<void> _checkSwitchStatus() async {
    try {
      final status = await _userSwitchService.checkSwitchRequestStatus();
      if (status['success'] == true && status['has_request'] == true) {
        setState(() {});
      }
    } catch (e) {
      // Best-effort: failure is intentionally ignored here.
    }
  }

  Future<void> _switchUserType() async {
    if (_isSwitching) return;

    setState(() {
      _isSwitching = true;
    });

    try {
      final result = await _userSwitchService.switchUserTypeDirectly('company');

      if (result['success'] == true) {
        if (mounted) {
          _showSuccess(result['message']);
          setState(() {});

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
      if (!mounted) return;
      _showError('${AppStrings.switchFailed(context)}: $e'); // ✅
    } finally {
      if (mounted) {
        setState(() {
          _isSwitching = false;
        });
      }
    }
  }

  // === تسجيل الخروج ===
  Future<void> _logout() async {
    try {
      await _storage.clearUserData();
      if (mounted) {
        _showSuccess(AppStrings.logoutSuccess(context)); // ✅
        context.go('/login');
      }
    } catch (e) {
      // Best-effort: failure is intentionally ignored here.
    }
  }

  // === بناء الواجهة ===
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FC),
      appBar: CustomAppBar(
        title: AppStrings.providerProfile(context), // ✅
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
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1080),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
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
                              _buildStatsSection(),
                              const SizedBox(height: 24),
                              _buildDocumentsSection(),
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

  // === باقي دوال بناء الواجهة كما هي ===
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
                            AppStrings.respectedProvider(context), // ✅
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
                      Row(
                        children: [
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
                              AppStrings.provider(context), // ✅
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // ✅ أيقونة التوثيق
                          if (_userData?['is_verified'] == true ||
                              _userData?['is_verified'] == 1 ||
                              _profileData?['is_verified'] == true)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.success.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.verified,
                                    size: 14,
                                    color: AppColors.success,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    AppStrings.certified(context),
                                    style: const TextStyle(
                                      color: AppColors.success,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          // إذا كان هناك طلب توثيق قيد المراجعة
                          if ((_userData?['is_verified'] == false ||
                                  _userData?['is_verified'] == 0) &&
                              _isCertificationRequested)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.orange.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.access_time,
                                    size: 14,
                                    color: Colors.orange,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    AppStrings.pendingReviewProvider(context),
                                    style: const TextStyle(
                                      color: Colors.orange,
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
                    color: AppColors.primary.withValues(alpha: 0.1),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.3),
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
                  _userData?['phone'] ?? AppStrings.notAvailable(context), // ✅
                ),
                const SizedBox(height: 12),
                if (_profileData?['company_name'] != null &&
                    _profileData!['company_name'].isNotEmpty)
                  _buildInfoItem(
                    Icons.business,
                    _profileData!['company_name'],
                  ),
                const SizedBox(height: 12),
                if (_profileData?['address'] != null &&
                    _profileData!['address'].isNotEmpty)
                  _buildInfoItem(
                    Icons.location_on,
                    _profileData!['address'],
                  ),
                const SizedBox(height: 12),
                if (_profileData?['website'] != null &&
                    _profileData!['website'].isNotEmpty)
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
                  Text(
                    AppStrings.aboutMe(context), // ✅
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _profileData!['bio'],
                    style: const TextStyle(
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
            style: const TextStyle(
              color: AppColors.darkGray,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsSection() {
    final statsCards = <Widget>[
      _buildStatCard(
        title: AppStrings.activeBids(context), // ✅
        value: (_statsData?['activeBids'] ?? 0).toString(),
        icon: Icons.assignment_turned_in_outlined,
        color: AppColors.primary,
      ),
      _buildStatCard(
        title: AppStrings.wonBids(context), // ✅
        value: (_statsData?['wonBids'] ?? 0).toString(),
        icon: Icons.emoji_events_outlined,
        color: AppColors.success,
      ),
      _buildStatCard(
        title: AppStrings.availableTenders(context), // ✅
        value: (_statsData?['availableTenders'] ?? 0).toString(),
        icon: Icons.list_alt_outlined,
        color: AppColors.secondary,
      ),
      _buildStatCard(
        title: AppStrings.totalEarnings(context), // ✅
        value:
            '${(_statsData?['totalEarnings'] ?? 0.0).toStringAsFixed(0)} شيكل',
        icon: Icons.attach_money_outlined,
        color: AppColors.info,
      ),
      if (_statsData?['bidsCount'] != null)
        _buildStatCard(
          title: AppStrings.totalBids(context), // ✅
          value: (_statsData?['bidsCount'] ?? 0).toString(),
          icon: Icons.request_quote_outlined,
          color: AppColors.warning,
        ),
      _buildStatCard(
        title: AppStrings.documents(context), // ✅
        value: '${_documents.length}',
        icon: Icons.description_outlined,
        color: AppColors.primaryLight,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppStrings.accountStats(context), // ✅
              style: const TextStyle(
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
              tooltip: AppStrings.refreshStats(context), // ✅
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_isLoadingStats)
          DashboardSurfaceCard(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: Column(
                children: [
                  const SizedBox(
                    width: 30,
                    height: 30,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(height: 12),
                  Text(AppStrings.loadingStats(context)), // ✅
                ],
              ),
            ),
          )
        else if (_statsData != null)
          DashboardSurfaceCard(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final crossAxisCount = width >= 980
                    ? 3
                    : width >= 640
                        ? 2
                        : 1;
                final ratio = width >= 980
                    ? 2.0
                    : width >= 640
                        ? 1.8
                        : 2.4;

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: statsCards.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: ratio,
                  ),
                  itemBuilder: (context, index) => statsCards[index],
                );
              },
            ),
          )
        else
          DashboardSurfaceCard(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: Text(
                AppStrings.noStatsAvailable(context), // ✅
                style: const TextStyle(color: AppColors.gray),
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
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.18)),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.gray,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentsSection() {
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
                Text(
                  AppStrings.documentsAndCertificates(context), // ✅
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (_documents.isNotEmpty)
                  Text(
                    '${_documents.length} ${AppStrings.documents(context)}', // ✅
                    style: TextStyle(
                      color:
                          _documents.length >= 2 ? Colors.green : Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            Text(
              AppStrings.uploadRequiredDocuments(context), // ✅
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 16),

            // اختيار نوع الوثيقة
            // في _buildDocumentsSection، عند بناء الـ Dropdown
            DropdownButtonFormField<String>(
              value: _selectedDocumentType,
              decoration: InputDecoration(
                labelText: AppStrings.documentType(context), // ✅
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              items: [
                DropdownMenuItem(
                  value: 'id_card',
                  child: Text(AppStrings.idCard(context)),
                ),
                DropdownMenuItem(
                  value: 'trade_license',
                  child: Text(AppStrings.tradeLicense(context)),
                ),
                DropdownMenuItem(
                  value: 'tax_card',
                  child: Text(AppStrings.taxCard(context)),
                ),
                DropdownMenuItem(
                  value: 'commercial_register',
                  child: Text(AppStrings.commercialRegister(context)),
                ),
                DropdownMenuItem(
                  value: 'other',
                  child: Text(AppStrings.otherDocument(context)),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedDocumentType = value;
                });
              },
            ),
            const SizedBox(height: 12),

            // ملاحظات الوثيقة
            TextFormField(
              controller: _documentNotesController,
              decoration: InputDecoration(
                labelText: AppStrings.documentNotes(context), // ✅
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),

            // زر رفع المستند
            ElevatedButton.icon(
              icon: _isUploadingDocument
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.upload_file),
              label: Text(_isUploadingDocument
                  ? AppStrings.uploading(context)
                  : AppStrings.uploadDocument(context)), // ✅
              onPressed: _isUploadingDocument ? null : _uploadDocument,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: const Color(0xFF0F5392),
              ),
            ),
            const SizedBox(height: 20),

            // قائمة المستندات المرفوعة
            if (_documents.isNotEmpty) ...[
              Text(
                AppStrings.uploadedDocuments(context), // ✅
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 12),
              ..._documents
                  .map((document) => _buildDocumentItem(document))
                  .toList(),
              const SizedBox(height: 20),
            ],

            // زر طلب التوثيق
            if (_documents.isNotEmpty && !_isCertificationRequested)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border:
                      Border.all(color: Colors.green.withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.verified, color: Colors.green),
                        const SizedBox(width: 8),
                        Text(
                          AppStrings.certificationRequest(context), // ✅
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${AppStrings.uploadedDocumentsCount(context)}: ${_documents.length}/2', // ✅
                      style: TextStyle(
                        color: _documents.length >= 2
                            ? Colors.green
                            : Colors.orange,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.send),
                      label: Text(
                          AppStrings.sendCertificationRequest(context)), // ✅
                      onPressed:
                          _documents.length >= 2 ? _requestCertification : null,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                        backgroundColor: Colors.green,
                      ),
                    ),
                  ],
                ),
              ),

            // حالة طلب التوثيق
            if (_isCertificationRequested)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border:
                      Border.all(color: Colors.orange.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.access_time, color: Colors.orange),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.certificationPending(context), // ✅
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.orange,
                            ),
                          ),
                          Text(
                            AppStrings.certificationPendingMessage(
                                context), // ✅
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontSize: 12,
                            ),
                          ),
                        ],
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

  Widget _buildDocumentItem(Map<String, dynamic> document) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          _getDocumentIcon(document['document_type']),
          color: const Color(0xFF0F5392),
        ),
        title: Text(
          _getDocumentTypeLabel(document['document_type']),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              document['file_name'] ?? AppStrings.document(context), // ✅
              style: const TextStyle(fontSize: 12),
            ),
            if (document['notes'] != null && document['notes'].isNotEmpty)
              Text(
                '${AppStrings.notes(context)}: ${document['notes']}', // ✅
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            Text(
              '${AppStrings.status(context)}: ${_getDocumentStatus(document['status'])}', // ✅
              style: TextStyle(
                fontSize: 11,
                color: _getStatusColor(document['status']),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () => _deleteDocument(document['id']),
          tooltip: AppStrings.deleteDocument(context), // ✅
        ),
      ),
    );
  }

  IconData _getDocumentIcon(String type) {
    switch (type) {
      case 'id_card':
        return Icons.badge;
      case 'trade_license':
        return Icons.business;
      case 'tax_card':
        return Icons.receipt;
      case 'commercial_register':
        return Icons.description;
      default:
        return Icons.insert_drive_file;
    }
  }

  String _getDocumentTypeLabel(String type) {
    for (var docType in _documentTypes) {
      if (docType['value'] == type) {
        return docType['label']!;
      }
    }
    return AppStrings.document(context); // ✅
  }

  String _getDocumentStatus(String status) {
    switch (status) {
      case 'pending':
        return AppStrings.pending(context); // ✅
      case 'approved':
        return AppStrings.approved(context); // ✅
      case 'rejected':
        return AppStrings.rejected(context); // ✅
      default:
        return AppStrings.unknown(context); // ✅
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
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
              AppStrings.editProfile(context), // ✅
              style: const TextStyle(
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
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border:
                      Border.all(color: AppColors.error.withValues(alpha: 0.3)),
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
                labelText: AppStrings.fullName(context), // ✅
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
                labelText: AppStrings.phoneNumber(context), // ✅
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
                labelText: AppStrings.companyNameOptional(context), // ✅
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
                labelText: AppStrings.addressOptional(context), // ✅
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
                labelText: AppStrings.websiteOptional(context), // ✅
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
                labelText: AppStrings.aboutMeOptional(context), // ✅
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
                    onPressed: _isUpdating ? null : () => _changePassword(),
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

  Widget _buildUserSwitchSection() {
    return FutureBuilder<Map<String, dynamic>>(
      future: _getUserSwitchInfo(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
            ),
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final bool isSwitched = snapshot.data?['isSwitched'] ?? false;
        final Map<String, dynamic>? switchRequest =
            snapshot.data?['switchRequest'];

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.orange.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.switch_account, color: Colors.orange),
                  const SizedBox(width: 10),
                  Text(
                    AppStrings.switchAccountType(context), // ✅
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.orange,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                AppStrings.switchAccountDescription(context), // ✅
                style: const TextStyle(
                  color: Colors.orange,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 15),
              if (switchRequest != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F5392).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: const Color(0xFF0F5392).withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.pending_actions,
                          color: Color(0xFF0F5392)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.switchRequestPending(context), // ✅
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F5392),
                              ),
                            ),
                            Text(
                              '${AppStrings.status(context)}: ${switchRequest['status'] ?? AppStrings.pending(context)}', // ✅
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF0F5392),
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          await _storage.clearSwitchRequest();
                          setState(() {});
                        },
                        child: Text(
                          AppStrings.cancel(context), // ✅
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ),
              ElevatedButton.icon(
                onPressed: _isSwitching ? null : () => _switchUserType(),
                icon: Icon(
                  _isSwitching ? Icons.hourglass_empty : Icons.switch_account,
                ),
                label: _isSwitching
                    ? Text(AppStrings.switching(context)) // ✅
                    : Text(AppStrings.switchToCompany(context)), // ✅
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
              if (isSwitched)
                OutlinedButton.icon(
                  onPressed: () async {
                    final result =
                        await _userSwitchService.revertToOriginalType();
                    if (result['success'] == true && mounted) {
                      _showSuccess(result['message']);
                      setState(() {});
                    }
                  },
                  icon: const Icon(Icons.reply),
                  label: Text(AppStrings.revertToOriginal(context)), // ✅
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

  Future<Map<String, dynamic>> _getUserSwitchInfo() async {
    final isSwitched = await _storage.isSwitchedUser();
    final switchRequest = await _storage.getSwitchRequest();

    return {
      'isSwitched': isSwitched,
      'switchRequest': switchRequest,
    };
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
              _showSuccess(AppStrings.passwordChangeRequested(context)); // ✅
            },
            child: Text(AppStrings.change(context)), // ✅
          ),
        ],
      ),
    );
  }
}
