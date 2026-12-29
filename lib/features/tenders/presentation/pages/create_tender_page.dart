import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/constants/strings.dart';
import 'package:tenders_platform/core/utils/validators.dart';
import 'package:tenders_platform/features/tenders/data/category_repository.dart';
import 'package:tenders_platform/features/tenders/data/tender_repository.dart';
import 'package:tenders_platform/shared/models/category_model.dart';
import 'package:tenders_platform/shared/widgets/buttons/primary_button.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/services/notification_service.dart';
import '../../../../core/services/tender_service.dart';
import '../../../../core/utils/storage.dart';

class CreateTenderPage extends StatefulWidget {
  const CreateTenderPage({super.key});

  @override
  State<CreateTenderPage> createState() => _CreateTenderPageState();
}

class _CreateTenderPageState extends State<CreateTenderPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _budgetController = TextEditingController();
  final _locationController = TextEditingController();

  final TenderRepository _tenderRepository = TenderRepository();
  final CategoryRepository _categoryRepository = CategoryRepository();
  final TenderService _tenderService = TenderService();

  List<CategoryModel> _categories = [];
  CategoryModel? _selectedCategory;
  DateTime? _selectedClosingDate;
  String _currency = 'ILS';

  // متغير المدة المفتوحة
  bool _isOpenEnded = false;

  // ملفات المرفقات
  final List<Map<String, dynamic>> _selectedFiles = [];
  final List<TextEditingController> _descriptionControllers = [];
  bool _isUploadingFiles = false;

  bool _isLoading = false;
  bool _isLoadingCategories = true;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _budgetController.dispose();
    _locationController.dispose();
    for (var controller in _descriptionControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await _categoryRepository.getAllCategories();

      setState(() {
        _categories = categories;
        _isLoadingCategories = false;
      });

      if (_categories.isEmpty) {
        setState(() {
          _categories = [
            const CategoryModel(id: 1, name: 'المقاولات - إعمار'),
            const CategoryModel(id: 2, name: 'المقاولات - صيانة'),
            const CategoryModel(id: 3, name: 'المقاولات - آبار مياه'),
            const CategoryModel(id: 4, name: 'المقاولات - طرق'),
            const CategoryModel(id: 5, name: 'الإغاثة الغذائية - سلال تموينية'),
            const CategoryModel(id: 6, name: 'الإغاثة الغذائية - طرود خضار'),
            const CategoryModel(id: 7, name: 'الإغاثة الغذائية - وجبات'),
            const CategoryModel(id: 8, name: 'الصحة - أدوية'),
            const CategoryModel(id: 9, name: 'الصحة - مستهلكات طبية'),
            const CategoryModel(id: 10, name: 'الصحة - أجهزة'),
            const CategoryModel(
                id: 11, name: 'المياه والصحة العامة (WASH) - صيانة شبكات'),
            const CategoryModel(
                id: 12, name: 'المياه والصحة العامة (WASH) - تنظيف'),
            const CategoryModel(
                id: 13, name: 'المياه والصحة العامة (WASH) - توريد صهاريج'),
            const CategoryModel(id: 14, name: 'الخدمات اللوجستية - شحن'),
            const CategoryModel(id: 15, name: 'الخدمات اللوجستية - نقل'),
            const CategoryModel(id: 16, name: 'الخدمات اللوجستية - تخزين'),
            const CategoryModel(
                id: 17, name: 'الخدمات اللوجستية - تأجير معدات'),
            const CategoryModel(
                id: 18, name: 'الطاقة - توريد وتركيب أنظمة الطاقة الشمسية'),
            const CategoryModel(id: 19, name: 'الاستشارات - خدمات قانونية'),
            const CategoryModel(id: 20, name: 'الاستشارات - تدقيق مالي'),
            const CategoryModel(id: 21, name: 'الاستشارات - دراسات جدوى'),
            const CategoryModel(
                id: 22, name: 'التكنولوجيا والقرطاسية - أجهزة مكتبية'),
            const CategoryModel(
                id: 23, name: 'التكنولوجيا والقرطاسية - برمجيات'),
            const CategoryModel(
                id: 24, name: 'التكنولوجيا والقرطاسية - أثاث مكتبي'),
          ];
          _isLoadingCategories = false;
        });
      }
    } catch (e) {
      setState(() {
        _categories = [
          const CategoryModel(id: 1, name: 'المقاولات - إعمار'),
          const CategoryModel(id: 2, name: 'المقاولات - صيانة'),
          const CategoryModel(id: 3, name: 'المقاولات - آبار مياه'),
          const CategoryModel(id: 4, name: 'المقاولات - طرق'),
          const CategoryModel(id: 5, name: 'الإغاثة الغذائية - سلال تموينية'),
          const CategoryModel(id: 6, name: 'الإغاثة الغذائية - طرود خضار'),
          const CategoryModel(id: 7, name: 'الإغاثة الغذائية - وجبات'),
          const CategoryModel(id: 8, name: 'الصحة - أدوية'),
          const CategoryModel(id: 9, name: 'الصحة - مستهلكات طبية'),
          const CategoryModel(id: 10, name: 'الصحة - أجهزة'),
          const CategoryModel(
              id: 11, name: 'المياه والصحة العامة (WASH) - صيانة شبكات'),
          const CategoryModel(
              id: 12, name: 'المياه والصحة العامة (WASH) - تنظيف'),
          const CategoryModel(
              id: 13, name: 'المياه والصحة العامة (WASH) - توريد صهاريج'),
          const CategoryModel(id: 14, name: 'الخدمات اللوجستية - شحن'),
          const CategoryModel(id: 15, name: 'الخدمات اللوجستية - نقل'),
          const CategoryModel(id: 16, name: 'الخدمات اللوجستية - تخزين'),
          const CategoryModel(id: 17, name: 'الخدمات اللوجستية - تأجير معدات'),
          const CategoryModel(
              id: 18, name: 'الطاقة - توريد وتركيب أنظمة الطاقة الشمسية'),
          const CategoryModel(id: 19, name: 'الاستشارات - خدمات قانونية'),
          const CategoryModel(id: 20, name: 'الاستشارات - تدقيق مالي'),
          const CategoryModel(id: 21, name: 'الاستشارات - دراسات جدوى'),
          const CategoryModel(
              id: 22, name: 'التكنولوجيا والقرطاسية - أجهزة مكتبية'),
          const CategoryModel(id: 23, name: 'التكنولوجيا والقرطاسية - برمجيات'),
          const CategoryModel(
              id: 24, name: 'التكنولوجيا والقرطاسية - أثاث مكتبي'),
        ];
        _isLoadingCategories = false;
      });
    }
  }

  // دالة اختيار التاريخ - معطلة إذا كانت المدة مفتوحة
  Future<void> _selectClosingDate() async {
    if (_isOpenEnded) return;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        _selectedClosingDate = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  // دالة Checkbox المدة المفتوحة
  Widget _buildOpenEndedCheckbox() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Checkbox(
            value: _isOpenEnded,
            onChanged: (value) {
              setState(() {
                _isOpenEnded = value ?? false;
                if (_isOpenEnded) {
                  _selectedClosingDate = null; // إلغاء التاريخ
                }
              });
            },
            activeColor: AppColors.primary,
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'مدة مفتوحة (بدون تاريخ إغلاق)',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickFiles() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: [
          'pdf',
          'doc',
          'docx',
          'jpg',
          'jpeg',
          'png',
          'xls',
          'xlsx',
          'zip',
          'rar'
        ],
      );

      if (result != null) {
        setState(() {
          for (var file in result.files) {
            if (kIsWeb) {
              _selectedFiles.add({
                'name': file.name,
                'size': file.size,
                'bytes': file.bytes,
                'isWeb': true,
              });
            } else {
              final filePath = file.path;
              if (filePath != null) {
                _selectedFiles.add({
                  'name': file.name,
                  'size': file.size,
                  'path': filePath,
                  'isWeb': false,
                });
              }
            }
            _descriptionControllers.add(TextEditingController());
          }
        });
      }
    } catch (e) {
      if (!mounted) return;
      _showError(AppStrings.unknownError(context));
    }
  }

  void _removeFile(int index) {
    setState(() {
      _selectedFiles.removeAt(index);
      _descriptionControllers.removeAt(index).dispose();
    });
  }

  Widget _buildFileItem(int index) {
    final file = _selectedFiles[index];
    final fileName = file['name'] as String;
    final fileSize = file['size'] as int;
    final isWeb = file['isWeb'] as bool;

    String formattedSize;
    if (fileSize < 1024) {
      formattedSize = '$fileSize ب';
    } else if (fileSize < 1024 * 1024) {
      formattedSize = '${(fileSize / 1024).toStringAsFixed(1)} ك.ب';
    } else {
      formattedSize = '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} م.ب';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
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
                        fileName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$formattedSize • ${isWeb ? 'Web' : 'Mobile'}',
                        style: const TextStyle(
                          color: AppColors.darkGray,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.delete,
                    color: AppColors.error,
                    size: 20,
                  ),
                  onPressed: () => _removeFile(index),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _descriptionControllers[index],
              decoration: const InputDecoration(
                hintText: 'وصف الملف (اختياري)',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
              ),
              maxLines: 2,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _uploadAttachments(int tenderId) async {
    if (_selectedFiles.isEmpty) return;

    setState(() {
      _isUploadingFiles = true;
    });

    int successfulUploads = 0;

    for (int i = 0; i < _selectedFiles.length; i++) {
      final file = _selectedFiles[i];
      final description = _descriptionControllers[i].text;
      final fileName = file['name'] as String;
      final isWeb = file['isWeb'] as bool;

      try {
        Map<String, dynamic> result;

        if (isWeb) {
          final bytes = file['bytes'] as List<int>?;
          if (bytes == null) {
            continue;
          }

          result = await _tenderService.uploadTenderAttachment(
            tenderId,
            fileName,
            bytes,
            null,
            description,
          );
        } else {
          final filePath = file['path'] as String?;
          if (filePath == null) {
            continue;
          }

          result = await _tenderService.uploadTenderAttachment(
            tenderId,
            fileName,
            null,
            filePath,
            description,
          );
        }

        if (result['success'] == true) {
          successfulUploads++;
        } else {}
      } catch (e) {
        // Best-effort: failure is intentionally ignored here.
      }
    }

    setState(() {
      _isUploadingFiles = false;
    });

    if (successfulUploads > 0) {}
  }

  Future<void> _createTender() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedCategory == null) {
        _showError(AppStrings.requiredField(context));
        return;
      }

      // التحقق: إذا لم تكن مفتوحة يجب اختيار تاريخ
      if (!_isOpenEnded && _selectedClosingDate == null) {
        _showError('يرجى اختيار تاريخ الإغلاق أو تفعيل خيار المدة المفتوحة');
        return;
      }

      setState(() {
        _isLoading = true;
      });

      try {
        int durationDays = 0;
        DateTime closingDate;
        DateTime deadline;

        if (_isOpenEnded) {
          // مدة مفتوحة: نستخدم تاريخًا بعيدًا (مثلًا بعد سنة)
          closingDate = DateTime.now().add(const Duration(days: 365));
          deadline = DateTime.now().add(const Duration(days: 365));
          durationDays = 365; // سنة كاملة
        } else {
          // مدة محددة: استخدام التاريخ المختار
          closingDate = _selectedClosingDate!;
          deadline = _selectedClosingDate!;
          final now = DateTime.now();
          durationDays = closingDate.difference(now).inDays;
        }

        final tender = await _tenderRepository.createTender(
          title: _titleController.text,
          description: _descriptionController.text,
          categoryId: _selectedCategory!.id,
          budget: double.parse(_budgetController.text),
          currency: _currency,
          location: _locationController.text,
          closingDate: closingDate, // الآن ليس null
          deadline: deadline, // الآن ليس null
          durationDays: durationDays,
        );

        if (_selectedFiles.isNotEmpty) {
          await _uploadAttachments(tender.id);
        }

        try {
          final notificationService = NotificationService();
          final storage = Storage();
          final userId = await storage.getUserId();

          await notificationService.createNotification(
            userId: int.parse(userId ?? '0'),
            title: 'مناقصة جديدة منشورة',
            message: 'تم نشر مناقصة "${_titleController.text}" بنجاح',
            type: 'tender',
            tenderId: tender.id,
          );
        } catch (e) {
          // Best-effort: failure is intentionally ignored here.
        }

        if (!mounted) return;
        // رسالة نجاح مع توضيح المدة
        String successMessage = _isOpenEnded
            ? 'تم إنشاء المناقصة بنجاح (مدة مفتوحة)'
            : AppStrings.tenderClosed(context);

        _showSuccess(successMessage);

        if (context.mounted) {
          Future.delayed(const Duration(seconds: 2), () {
            if (!mounted) return;
            context.pop(tender);
          });
        }
      } catch (e) {
        _showError('فشل إنشاء المناقصة: ${e.toString()}');
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.success,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FC),
      body: SafeArea(
        child: Stack(
          children: [
            // الدوائر الزخرفية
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
                  constraints: const BoxConstraints(maxWidth: 800),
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
                        // رأس الصفحة
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppStrings.createTender(context),
                                    style: const TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.black,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'أنشئ مناقصة جديدة وابدأ بالاستقبال من المقاولين المتخصصين',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppColors.gray,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => context.pop(),
                              icon: const Icon(Icons.close, size: 24),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // نموذج الإنشاء
                        Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              _buildFormField(
                                label: AppStrings.tenderTitle(context),
                                hint: 'مثال: توريد أجهزة حاسوب محمول',
                                controller: _titleController,
                                validator: (value) =>
                                    Validators.requiredField(value, context),
                                prefixIcon: Icons.title,
                              ),
                              _buildTextArea(
                                label: AppStrings.tenderDescription(context),
                                hint: 'وصف تفصيلي للمناقصة والمتطلبات...',
                                controller: _descriptionController,
                                validator: (value) =>
                                    Validators.requiredField(value, context),
                                maxLines: 4,
                              ),
                              _buildCategoryDropdown(),
                              _buildFormField(
                                label: AppStrings.budget(context),
                                hint: 'مثال: 50000',
                                controller: _budgetController,
                                validator: (value) =>
                                    Validators.positiveNumber(value, context),
                                keyboardType: TextInputType.number,
                                prefixIcon: Icons.attach_money_outlined,
                              ),
                              _buildCurrencySelector(),
                              _buildFormField(
                                label: 'المكان',
                                hint: 'مثال: غزة - مدينة غزة',
                                controller: _locationController,
                                validator: (value) =>
                                    Validators.requiredField(value, context),
                                prefixIcon: Icons.location_on_outlined,
                              ),
                              _buildOpenEndedCheckbox(),
                              _buildDateField(),
                              _buildAttachmentsSection(),
                              const SizedBox(height: 32),
                              PrimaryButton(
                                text: _isLoading
                                    ? (_isUploadingFiles
                                        ? 'جاري رفع الملفات...'
                                        : AppStrings.loading(context))
                                    : AppStrings.createTender(context),
                                isLoading: _isLoading,
                                onPressed: _createTender,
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

  Widget _buildFormField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required String? Function(String?)? validator,
    TextInputType? keyboardType,
    IconData? prefixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.gray,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.lightGray),
            ),
            filled: true,
            fillColor: AppColors.white,
            prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildTextArea({
    required String label,
    required String hint,
    required TextEditingController controller,
    required String? Function(String?)? validator,
    int maxLines = 4,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.gray,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.lightGray),
            ),
            filled: true,
            fillColor: AppColors.white,
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildCategoryDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.category(context),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.gray,
          ),
        ),
        const SizedBox(height: 8),
        _isLoadingCategories
            ? const Center(child: CircularProgressIndicator())
            : _categories.isEmpty
                ? Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.lightGray),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(AppStrings.noData(context)),
                  )
                : InputDecorator(
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                            const BorderSide(color: AppColors.lightGray),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                            const BorderSide(color: AppColors.lightGray),
                      ),
                      filled: true,
                      fillColor: AppColors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<CategoryModel>(
                        value: _selectedCategory,
                        isExpanded: true,
                        hint: Text(AppStrings.selectUserType(context)),
                        items: _categories.map((CategoryModel category) {
                          return DropdownMenuItem<CategoryModel>(
                            value: category,
                            child: Text(category.name),
                          );
                        }).toList(),
                        onChanged: (CategoryModel? newValue) {
                          setState(() {
                            _selectedCategory = newValue;
                          });
                        },
                      ),
                    ),
                  ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildCurrencySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'العملة',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.gray,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: ChoiceChip(
                label: const Text('ILS (شيكل)'),
                selected: _currency == 'ILS',
                onSelected: (_) => setState(() => _currency = 'ILS'),
                selectedColor: AppColors.primary,
                labelStyle: TextStyle(
                  color: _currency == 'ILS' ? AppColors.white : AppColors.gray,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ChoiceChip(
                label: const Text('USD (\$)'),
                selected: _currency == 'USD',
                onSelected: (_) => setState(() => _currency = 'USD'),
                selectedColor: AppColors.primary,
                labelStyle: TextStyle(
                  color: _currency == 'USD' ? AppColors.white : AppColors.gray,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildDateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.deadline(context),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.gray,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: _selectClosingDate,
          child: InputDecorator(
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.lightGray),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.lightGray),
              ),
              filled: true,
              fillColor: _isOpenEnded
                  ? AppColors.lightGray.withValues(alpha: 0.3)
                  : AppColors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
              prefixIcon: const Icon(Icons.calendar_today_outlined),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _isOpenEnded
                      ? 'مدة مفتوحة'
                      : _selectedClosingDate != null
                          ? DateFormat('yyyy-MM-dd')
                              .format(_selectedClosingDate!)
                          : AppStrings.deadline(context),
                  style: TextStyle(
                    color: _isOpenEnded
                        ? AppColors.gray
                        : _selectedClosingDate != null
                            ? AppColors.black
                            : AppColors.lightGray,
                  ),
                ),
                if (!_isOpenEnded) const Icon(Icons.arrow_drop_down),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildAttachmentsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppStrings.attachments(context),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.gray,
              ),
            ),
            TextButton.icon(
              onPressed: _pickFiles,
              icon: const Icon(Icons.attach_file, size: 16),
              label: Text(AppStrings.addAttachment(context)),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_selectedFiles.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.lightGray, width: 2),
              borderRadius: BorderRadius.circular(12),
              color: AppColors.background,
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.attach_file,
                  size: 48,
                  color: AppColors.lightGray,
                ),
                const SizedBox(height: 12),
                Text(
                  AppStrings.noAttachments(context),
                  style: const TextStyle(
                    color: AppColors.gray,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'يمكنك إضافة ملفات PDF، Word، Excel، صور، إلخ',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.lightGray,
                  ),
                ),
              ],
            ),
          )
        else
          Column(
            children: [
              ...List.generate(
                  _selectedFiles.length, (index) => _buildFileItem(index)),
              const SizedBox(height: 12),
              const Text(
                'إجمالي الملفات:  ملف',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.gray,
                ),
              ),
            ],
          ),
        const SizedBox(height: 20),
      ],
    );
  }
}
