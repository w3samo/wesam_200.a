import 'package:tenders_platform/core/api/api_client.dart';
import 'package:tenders_platform/core/api/api_endpoints.dart';
import 'package:tenders_platform/shared/models/category_model.dart';

class CategoryRepository {
  final ApiClient _apiClient = ApiClient();

  // جلب جميع التصنيفات
  Future<List<CategoryModel>> getAllCategories() async {
    try {
      final response = await _apiClient.get(
        ApiEndpoints.categories,
        queryParameters: {'per_page': 1000},
      );

      // التحقق من هيكل الاستجابة
      if (response.data is Map<String, dynamic>) {
        final data = response.data as Map<String, dynamic>;

        // حالة 1: البيانات في مفتاح 'data'
        if (data['data'] is List) {
          final categoriesData = data['data'] as List;

          return categoriesData.map((json) {
            try {
              return CategoryModel.fromJson(json);
            } catch (e) {
              return CategoryModel(
                id: json['id'] ?? 0,
                name: json['name']?.toString() ?? 'تصنيف $e',
              );
            }
          }).toList();
        }

        // حالة 2: البيانات مباشرة في الـ response
        else if (data.containsKey('id') || data.containsKey('name')) {
          try {
            return [CategoryModel.fromJson(data)];
          } catch (e) {
            return [];
          }
        }
      }

      // إذا لم تكن البيانات في الشكل المتوقع، نرجع قائمة فارغة
      return [];
    } catch (e) {
      // إذا فشل الـ API، نرجع تصنيفات افتراضية
      return _getDefaultCategories();
    }
  }

  // جلب تفاصيل تصنيف
  Future<CategoryModel> getCategoryDetails(int categoryId) async {
    try {
      final response =
          await _apiClient.get(ApiEndpoints.categoryDetails(categoryId));

      if (response.data is Map<String, dynamic>) {
        final data = response.data as Map<String, dynamic>;

        if (data['data'] != null) {
          return CategoryModel.fromJson(data['data']);
        } else if (data['id'] != null) {
          return CategoryModel.fromJson(data);
        }
      }

      throw Exception('لا توجد بيانات للتصنيف');
    } catch (e) {
      // إرجاع تصنيف افتراضي في حالة الخطأ
      return CategoryModel(
        id: categoryId,
        name: 'تصنيف $categoryId',
      );
    }
  }

  // تصنيفات افتراضية في حالة فشل الـ API
  List<CategoryModel> _getDefaultCategories() {
    return [
      const CategoryModel(
          id: 1, name: 'المقاولات - إعمار', icon: 'construction'),
      const CategoryModel(
          id: 2, name: 'المقاولات - صيانة', icon: 'construction'),
      const CategoryModel(
          id: 3, name: 'المقاولات - آبار مياه', icon: 'construction'),
      const CategoryModel(id: 4, name: 'المقاولات - طرق', icon: 'construction'),
      const CategoryModel(
          id: 5, name: 'الإغاثة الغذائية - سلال تموينية', icon: 'supplies'),
      const CategoryModel(
          id: 6, name: 'الإغاثة الغذائية - طرود خضار', icon: 'supplies'),
      const CategoryModel(
          id: 7, name: 'الإغاثة الغذائية - وجبات', icon: 'supplies'),
      const CategoryModel(id: 8, name: 'الصحة - أدوية', icon: 'services'),
      const CategoryModel(
          id: 9, name: 'الصحة - مستهلكات طبية', icon: 'services'),
      const CategoryModel(id: 10, name: 'الصحة - أجهزة', icon: 'services'),
      const CategoryModel(
          id: 11,
          name: 'المياه والصحة العامة (WASH) - صيانة شبكات',
          icon: 'services'),
      const CategoryModel(
          id: 12,
          name: 'المياه والصحة العامة (WASH) - تنظيف',
          icon: 'services'),
      const CategoryModel(
          id: 13,
          name: 'المياه والصحة العامة (WASH) - توريد صهاريج',
          icon: 'services'),
      const CategoryModel(
          id: 14, name: 'الخدمات اللوجستية - شحن', icon: 'services'),
      const CategoryModel(
          id: 15, name: 'الخدمات اللوجستية - نقل', icon: 'services'),
      const CategoryModel(
          id: 16, name: 'الخدمات اللوجستية - تخزين', icon: 'services'),
      const CategoryModel(
          id: 17, name: 'الخدمات اللوجستية - تأجير معدات', icon: 'services'),
      const CategoryModel(
          id: 18,
          name: 'الطاقة - توريد وتركيب أنظمة الطاقة الشمسية',
          icon: 'construction'),
      const CategoryModel(
          id: 19, name: 'الاستشارات - خدمات قانونية', icon: 'consulting'),
      const CategoryModel(
          id: 20, name: 'الاستشارات - تدقيق مالي', icon: 'consulting'),
      const CategoryModel(
          id: 21, name: 'الاستشارات - دراسات جدوى', icon: 'consulting'),
      const CategoryModel(
          id: 22, name: 'التكنولوجيا والقرطاسية - أجهزة مكتبية', icon: 'it'),
      const CategoryModel(
          id: 23, name: 'التكنولوجيا والقرطاسية - برمجيات', icon: 'it'),
      const CategoryModel(
          id: 24,
          name: 'التكنولوجيا والقرطاسية - أثاث مكتبي',
          icon: 'supplies'),
    ];
  }
}
