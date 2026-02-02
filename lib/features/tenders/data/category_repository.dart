import 'package:dio/dio.dart';
import 'package:tenders_platform/core/api/api_client.dart';
import 'package:tenders_platform/core/api/api_endpoints.dart';
import 'package:tenders_platform/shared/models/category_model.dart';

class CategoryRepository {
  final ApiClient _apiClient = ApiClient();

  // جلب جميع التصنيفات
  Future<List<CategoryModel>> getAllCategories() async {
    try {
      print('📂 جلب جميع التصنيفات...');
      final response = await _apiClient.get(ApiEndpoints.categories);
      
      print('✅ استجابة التصنيفات: ${response.data}');
      
      // التحقق من هيكل الاستجابة
      if (response.data is Map<String, dynamic>) {
        final data = response.data as Map<String, dynamic>;
        
        // حالة 1: البيانات في مفتاح 'data'
        if (data['data'] is List) {
          final categoriesData = data['data'] as List;
          print('📊 عدد التصنيفات من data: ${categoriesData.length}');
          
          return categoriesData.map((json) {
            try {
              return CategoryModel.fromJson(json);
            } catch (e) {
              print('❌ خطأ في تحويل تصنيف: $e - JSON: $json');
              return CategoryModel(
                id: json['id'] ?? 0,
                name: json['name']?.toString() ?? 'تصنيف $e',
              );
            }
          }).toList();
        }
        
        // حالة 2: البيانات مباشرة في الـ response
        else if (data is Map && data.containsKey('id') || data.containsKey('name')) {
          print('📊 البيانات تأتي مباشرة بدون data');
          try {
            return [CategoryModel.fromJson(data)];
          } catch (e) {
            print('❌ خطأ في تحويل البيانات المباشرة: $e');
            return [];
          }
        }
      }
      
      // إذا لم تكن البيانات في الشكل المتوقع، نرجع قائمة فارغة
      print('⚠️ البيانات ليست في الشكل المتوقع');
      return [];
      
    } catch (e) {
      print('❌ خطأ في جلب التصنيفات: $e');
      
      // إذا فشل الـ API، نرجع تصنيفات افتراضية
      return _getDefaultCategories();
    }
  }

  // جلب تفاصيل تصنيف
  Future<CategoryModel> getCategoryDetails(int categoryId) async {
    try {
      print('📂 جلب تفاصيل التصنيف ID: $categoryId');
      final response = await _apiClient.get(ApiEndpoints.categoryDetails(categoryId));
      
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
      print('❌ خطأ في جلب تفاصيل التصنيف: $e');
      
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
      CategoryModel(
        id: 1,
        name: 'بناء ومقاولات',
        icon: 'construction',
      ),
      CategoryModel(
        id: 2,
        name: 'تكنولوجيا المعلومات',
        icon: 'it',
      ),
      CategoryModel(
        id: 3,
        name: 'توريدات',
        icon: 'supplies',
      ),
      CategoryModel(
        id: 4,
        name: 'خدمات',
        icon: 'services',
      ),
      CategoryModel(
        id: 5,
        name: 'استشارات هندسية',
        icon: 'consulting',
      ),
    ];
  }
}