import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/utils/validators.dart';
import 'package:tenders_platform/features/tenders/data/category_repository.dart';
import 'package:tenders_platform/shared/models/category_model.dart';
import 'package:tenders_platform/shared/models/tender_model.dart';
import 'package:tenders_platform/shared/widgets/buttons/primary_button.dart';
import 'package:intl/intl.dart';

import '../../../../core/services/tender_service.dart';

class EditTenderPage extends StatefulWidget {
  final int tenderId;
  final TenderModel? tender;

  const EditTenderPage({
    super.key,
    required this.tenderId,
    this.tender,
  });

  @override
  State<EditTenderPage> createState() => _EditTenderPageState();
}

class _EditTenderPageState extends State<EditTenderPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _budgetController = TextEditingController();
  final _locationController = TextEditingController();

  final CategoryRepository _categoryRepository = CategoryRepository();
  final TenderService _tenderService = TenderService();

  List<CategoryModel> _categories = [];
  CategoryModel? _selectedCategory;
  DateTime? _selectedClosingDate;
  String _currency = 'ILS';

  bool _isOpenEnded = false;
  final List<TextEditingController> _descriptionControllers = [];

  bool _isLoading = false;
  bool _isInitializing = true;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    await _loadCategories();
    _fillFormWithTenderData();
    setState(() {
      _isInitializing = false;
    });
  }

  void _fillFormWithTenderData() {
    if (widget.tender != null) {
      _titleController.text = widget.tender!.title;
      _descriptionController.text = widget.tender!.description;
      _budgetController.text = widget.tender!.budget.toString();
      _locationController.text = widget.tender!.location;
      _selectedClosingDate = widget.tender!.closingDate;
      _currency =
          widget.tender!.currency.toUpperCase() == 'USD' ? 'USD' : 'ILS';
      _selectedCategory = _categories.firstWhere(
        (c) => c.id == widget.tender!.categoryId,
        orElse: () => _categories.isNotEmpty
            ? _categories.first
            : const CategoryModel(id: 0, name: ''),
      );
    }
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
      });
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
      });
    }
  }

  Future<void> _selectClosingDate() async {
    if (_isOpenEnded) return;

    final pickedDate = await showDatePicker(
      context: context,
      initialDate:
          _selectedClosingDate ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (pickedDate != null) {
      setState(() {
        _selectedClosingDate = pickedDate;
      });
    }
  }

  Future<void> _updateTender() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) {
      _showError('اختر التصنيف');
      return;
    }
    if (!_isOpenEnded && _selectedClosingDate == null) {
      _showError('حدّد تاريخ الإغلاق');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final tenderData = {
        'title': _titleController.text,
        'description': _descriptionController.text,
        'category_id': _selectedCategory!.id,
        'budget': double.parse(_budgetController.text),
        'currency': _currency,
        'location': _locationController.text,
        'closing_date':
            _isOpenEnded ? null : _selectedClosingDate?.toIso8601String(),
        'is_open_ended': _isOpenEnded,
      };

      await _tenderService.updateTender(widget.tenderId, tenderData);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم تحديث المناقصة بنجاح'),
          backgroundColor: AppColors.success,
        ),
      );

      context.pop();
    } catch (e) {
      _showError('خطأ في تحديث المناقصة: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isInitializing) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'تعديل المناقصة',
                                    style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.black,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'قم بتحديث بيانات المناقصة',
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
                        Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              _buildFormField(
                                label: 'عنوان المناقصة',
                                hint: 'أدخل عنوان المناقصة',
                                controller: _titleController,
                                validator: (value) =>
                                    Validators.requiredField(value, context),
                                prefixIcon: Icons.title,
                              ),
                              _buildTextArea(
                                label: 'الوصف',
                                hint: 'وصف تفصيلي للمناقصة...',
                                controller: _descriptionController,
                                validator: (value) =>
                                    Validators.requiredField(value, context),
                              ),
                              _buildCategoryDropdown(),
                              _buildFormField(
                                label: 'الميزانية',
                                hint: '50000',
                                controller: _budgetController,
                                validator: (value) =>
                                    Validators.positiveNumber(value, context),
                                keyboardType: TextInputType.number,
                                prefixIcon: Icons.attach_money_outlined,
                              ),
                              _buildCurrencySelector(),
                              _buildFormField(
                                label: 'المكان',
                                hint: 'غزة - مدينة غزة',
                                controller: _locationController,
                                validator: (value) =>
                                    Validators.requiredField(value, context),
                                prefixIcon: Icons.location_on_outlined,
                              ),
                              _buildOpenEndedCheckbox(),
                              _buildDateField(),
                              const SizedBox(height: 32),
                              PrimaryButton(
                                text: _isLoading
                                    ? 'جاري التحديث...'
                                    : 'تحديث المناقصة',
                                isLoading: _isLoading,
                                onPressed: _updateTender,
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
        const Text(
          'التصنيف',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.gray,
          ),
        ),
        const SizedBox(height: 8),
        InputDecorator(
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
            fillColor: AppColors.white,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<CategoryModel>(
              value: _selectedCategory,
              isExpanded: true,
              hint: const Text('اختر التصنيف'),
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
        const Text(
          'تاريخ الإغلاق',
          style: TextStyle(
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
              filled: true,
              fillColor: _isOpenEnded
                  ? AppColors.lightGray.withValues(alpha: 0.3)
                  : AppColors.white,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              prefixIcon: const Icon(Icons.calendar_today_outlined),
            ),
            child: Text(
              _isOpenEnded
                  ? 'مدة مفتوحة'
                  : _selectedClosingDate != null
                      ? DateFormat('yyyy-MM-dd').format(_selectedClosingDate!)
                      : 'اختر التاريخ',
              style: TextStyle(
                color: _isOpenEnded ? AppColors.gray : AppColors.black,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildOpenEndedCheckbox() {
    return Row(
      children: [
        Checkbox(
          value: _isOpenEnded,
          onChanged: (value) {
            setState(() {
              _isOpenEnded = value ?? false;
            });
          },
        ),
        const Text('مدة مفتوحة (بدون تاريخ إغلاق محدد)'),
      ],
    );
  }
}
