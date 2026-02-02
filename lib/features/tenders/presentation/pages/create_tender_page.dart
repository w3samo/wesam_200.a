import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/utils/validators.dart';
import 'package:tenders_platform/features/tenders/data/category_repository.dart';
import 'package:tenders_platform/features/tenders/data/tender_repository.dart';
import 'package:tenders_platform/shared/models/category_model.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';
import 'package:tenders_platform/shared/widgets/buttons/primary_button.dart';
import 'package:intl/intl.dart';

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

  List<CategoryModel> _categories = [];
  CategoryModel? _selectedCategory;
  DateTime? _selectedClosingDate;

  bool _isLoading = false;
  bool _isLoadingCategories = true;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await _categoryRepository.getAllCategories();
      print('✅ عدد التصنيفات المحملة: ${categories.length}');

      setState(() {
        _categories = categories;
        _isLoadingCategories = false;
      });

      // إذا لم يكن هناك تصنيفات، نضيف تصنيف افتراضي
      if (_categories.isEmpty) {
        print('⚠️ لا توجد تصنيفات، إضافة تصنيف افتراضي');
        setState(() {
          _categories = [
            CategoryModel(id: 1, name: 'عام'),
            CategoryModel(id: 2, name: 'بناء'),
            CategoryModel(id: 3, name: 'تكنولوجيا'),
          ];
          _isLoadingCategories = false;
        });
      }
    } catch (e) {
      print('❌ خطأ في تحميل التصنيفات: $e');

      // في حالة الخطأ، نستخدم تصنيفات افتراضية
      setState(() {
        _categories = [
          CategoryModel(id: 1, name: 'عام'),
          CategoryModel(id: 2, name: 'بناء ومقاولات'),
          CategoryModel(id: 3, name: 'تكنولوجيا المعلومات'),
          CategoryModel(id: 4, name: 'توريدات'),
          CategoryModel(id: 5, name: 'خدمات'),
        ];
        _isLoadingCategories = false;
      });
    }
  }

  Future<void> _selectClosingDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      final TimeOfDay? time = await showTimePicker(
        context: context,
        initialTime: const TimeOfDay(hour: 23, minute: 59),
      );

      if (time != null) {
        setState(() {
          _selectedClosingDate = DateTime(
            picked.year,
            picked.month,
            picked.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  Future<void> _createTender() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedCategory == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('الرجاء اختيار تصنيف للمناقصة'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      if (_selectedClosingDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('الرجاء اختيار تاريخ إغلاق المناقصة'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      setState(() {
        _isLoading = true;
      });

      try {
        final tender = await _tenderRepository.createTender(
          title: _titleController.text,
          description: _descriptionController.text,
          categoryId: _selectedCategory!.id,
          budget: double.parse(_budgetController.text),
          location: _locationController.text,
          closingDate: _selectedClosingDate!,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إنشاء المناقصة بنجاح'),
            backgroundColor: AppColors.success,
          ),
        );

        // العودة للصفحة السابقة
        if (context.mounted) {
          context.pop(tender);
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('فشل إنشاء المناقصة: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _budgetController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'إنشاء مناقصة جديدة',
        showBackButton: true,
        onBackPressed: () => context.pop(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title Field
              Text(
                'عنوان المناقصة',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.gray,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                validator: Validators.requiredField,
                decoration: InputDecoration(
                  hintText: 'مثال: توريد أجهزة حاسوب محمول',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.lightGray),
                  ),
                  filled: true,
                  fillColor: AppColors.white,
                ),
              ),

              const SizedBox(height: 20),

              // Description Field
              Text(
                'وصف المناقصة',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.gray,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descriptionController,
                validator: Validators.requiredField,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'وصف تفصيلي للمناقصة والمتطلبات...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.lightGray),
                  ),
                  filled: true,
                  fillColor: AppColors.white,
                ),
              ),

              const SizedBox(height: 20),

              // Category Dropdown
              Text(
                'التصنيف',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.gray,
                ),
              ),
              const SizedBox(height: 8),
              _buildCategoryDropdown(),

              const SizedBox(height: 20),

              // Budget Field
              Text(
                'الميزانية (₪)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.gray,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _budgetController,
                validator: Validators.positiveNumber,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'مثال: 50000',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.lightGray),
                  ),
                  filled: true,
                  fillColor: AppColors.white,
                  prefixIcon: const Icon(Icons.attach_money_outlined),
                ),
              ),

              const SizedBox(height: 20),

              // Location Field
              Text(
                'المكان',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.gray,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _locationController,
                validator: Validators.requiredField,
                decoration: InputDecoration(
                  hintText: 'مثال: غزة - مدينة غزة',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.lightGray),
                  ),
                  filled: true,
                  fillColor: AppColors.white,
                  prefixIcon: const Icon(Icons.location_on_outlined),
                ),
              ),

              const SizedBox(height: 20),

              // Closing Date Field
              Text(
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
                      borderSide: BorderSide(color: AppColors.lightGray),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.lightGray),
                    ),
                    filled: true,
                    fillColor: AppColors.white,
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
                        _selectedClosingDate != null
                            ? DateFormat('yyyy-MM-dd HH:mm').format(_selectedClosingDate!)
                            : 'اختر تاريخ إغلاق المناقصة',
                        style: TextStyle(
                          color: _selectedClosingDate != null
                              ? AppColors.black
                              : AppColors.lightGray,
                        ),
                      ),
                      const Icon(Icons.arrow_drop_down),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Create Button
              PrimaryButton(
                text: _isLoading ? 'جاري الإنشاء...' : 'إنشاء المناقصة',
                isLoading: _isLoading,
                onPressed: _createTender,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    if (_isLoadingCategories) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_categories.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.lightGray),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Text('لا توجد تصنيفات متاحة'),
      );
    }

    return InputDecorator(
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.lightGray),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.lightGray),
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
          hint: const Text('اختر تصنيف المناقصة'),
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
    );
  }
}