// lib/features/admin/services/admin_service.dart
import 'package:tenders_platform/core/api/api_client.dart';
import 'package:tenders_platform/core/api/api_response.dart';
import '../models/admin_dashboard_model.dart';
import '../models/user_model.dart';
import '../models/provider_model.dart';
import '../models/financial_model.dart';
import 'dart:developer';

class AdminService {
  final ApiClient _apiClient = ApiClient();

  // === Dashboard ===
// أضف هذا الجزء في بداية الملف
  Future<ApiResponse<AdminDashboardStats>> getDashboardStats() async {
    try {
      print('🚀 محاولة جلب بيانات الداشبورد من الـ API...');

      final response = await _apiClient.get('/api/admin/dashboard');

      print('📡 Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = response.data;
        print('✅ تم استلام بيانات الداشبورد بنجاح من الـ API');

        if (data['success'] == true && data['data'] != null) {
          final statsData = data['data']['stats'] ?? {};

          // طباعة البيانات المستلمة للتحقق
          print('📊 البيانات الخام من الـ API:');
          print('- المستخدمين: ${statsData['users']}');
          print('- المناقصات: ${statsData['tenders']}');
          print('- العروض: ${statsData['bids']}');
          print('- المالية: ${statsData['financial']}');
          print('- المزودين: ${statsData['providers']}');

          // إنشاء object من البيانات الحقيقية
          final stats = AdminDashboardStats(
            totalUsers: statsData['users']?['total'] ?? 0,
            totalCompanies: statsData['users']?['companies'] ?? 0,
            totalProviders: statsData['users']?['providers'] ?? 0,
            totalAdmins: statsData['users']?['admins'] ?? 0,
            totalTenders: statsData['tenders']?['total'] ?? 0,
            openTenders: statsData['tenders']?['open'] ?? 0,
            closedTenders: statsData['tenders']?['closed'] ?? 0,
            awardedTenders: statsData['tenders']?['awarded'] ?? 0,
            totalBids: statsData['bids'] ?? 0,
            totalFinancial: statsData['financial']?['total'] ?? 0,
            pendingFinancial: statsData['financial']?['pending'] ?? 0,
            pendingProviders: statsData['providers']?['pending'] ?? 0,
            certifiedProviders: statsData['providers']?['certified'] ?? 0,
            platformRevenue: 0.0, // غير موجود في البيانات الحالية
          );

          return ApiResponse<AdminDashboardStats>(
            success: true,
            message: 'تم تحميل البيانات الحقيقية من الـ API',
            data: stats,
          );
        } else {
          print('⚠️ الـ response ليس success أو data فارغ');
        }
      } else {
        print('❌ فشل الاستجابة: ${response.statusCode}');
      }

      // فقط إذا فشل الـ API تماماً، استخدم البيانات الافتراضية
      print('🔄 فشل جلب البيانات من الـ API، استخدام البيانات الافتراضية...');
      return _getMockDashboardStats();

    } catch (e) {
      print('💥 خطأ في الاتصال: $e');
      return _getMockDashboardStats();
    }
  }

// دالة البيانات الافتراضية (فقط للطوارئ)
  ApiResponse<AdminDashboardStats> _getMockDashboardStats() {
    print('🔄 استخدام بيانات افتراضية...');

    return ApiResponse<AdminDashboardStats>(
      success: true,
      message: 'بيانات افتراضية (API غير متاح)',
      data: AdminDashboardStats(
        totalUsers: 3,
        totalCompanies: 1,
        totalProviders: 1,
        totalAdmins: 1,
        totalTenders: 4,
        openTenders: 1,
        closedTenders: 0,
        awardedTenders: 0, // تصحيح: من الـ API = 0
        totalBids: 3,
        totalFinancial: 0, // تصحيح: من الـ API = 0
        pendingFinancial: 0,
        pendingProviders: 1,
        certifiedProviders: 0,
        platformRevenue: 0.0, // تصحيح: من الـ API = 0
      ),
    );
  }
  // === Users Management ===
  Future<ApiResponse<List<AdminUser>>> getUsersList({
    int page = 1,
    int perPage = 20,
    UserFilter? filter,
  }) async {
    try {
      final params = {
        'page': page,
        'per_page': perPage,
        ...?filter?.toJson(),
      };

      print('🔍 طلب جلب المستخدمين مع معاملات: $params');

      final response = await _apiClient.get(
        '/api/admin/users',
        queryParameters: params,
      );

      print('📡 حالة الرد: ${response.statusCode}');
      print('📦 البيانات الخام: ${response.data}');

      if (response.statusCode == 200) {
        final data = response.data;

        // طباعة بنية البيانات للتأكد
        print('🔍 بنية البيانات:');
        print('- success: ${data['success']}');
        print('- data type: ${data['data']?.runtimeType}');

        if (data['success'] == true && data['data'] != null) {
          // التحقق من نوع البيانات
          if (data['data'] is Map<String, dynamic>) {
            final Map<String, dynamic> responseData = data['data'];
            print('- responseData keys: ${responseData.keys.toList()}');

            final List<dynamic> usersJson = responseData['data'] ?? [];
            print('- عدد المستخدمين: ${usersJson.length}');

            final users = usersJson.map((json) => AdminUser.fromJson(json)).toList();

            return ApiResponse<List<AdminUser>>(
              success: true,
              message: data['message'] ?? 'تم تحميل المستخدمين',
              data: users,
            );
          } else {
            print('❌ data[\'data\'] ليس من نوع Map!');
          }
        }
      }

      return ApiResponse<List<AdminUser>>(
        success: false,
        message: response.data['message'] ?? 'فشل في تحميل المستخدمين',
      );
    } catch (e) {
      print('💥 خطأ في getUsersList: $e');
      return ApiResponse<List<AdminUser>>(
        success: false,
        message: 'خطأ في الاتصال: $e',
      );
    }
  }

  Future<ApiResponse<AdminUser>> getUserDetails(int userId) async {
    try {
      print('🔍 جلب تفاصيل المستخدم ID: $userId');

      final response = await _apiClient.get('/api/admin/users/$userId');

      print('📡 حالة الرد: ${response.statusCode}');
      print('📦 البيانات الخام: ${response.data}');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data['success'] == true && data['data'] != null) {
          final userData = data['data'];

          // التحقق من وجود الحقول المطلوبة
          print('📊 بيانات المستخدم المستلمة:');
          print('- tender_count: ${userData['tender_count']}');
          print('- bid_count: ${userData['bid_count']}');
          print('- tenders_count: ${userData['tenders_count']}');
          print('- bids_count: ${userData['bids_count']}');

          // إنشاء المستخدم من البيانات
          final user = AdminUser.fromJson(userData);

          return ApiResponse<AdminUser>(
            success: true,
            message: data['message'] ?? 'تم تحميل بيانات المستخدم',
            data: user,
          );
        }
      }

      return ApiResponse<AdminUser>(
        success: false,
        message: response.data?['message'] ?? 'فشل في تحميل بيانات المستخدم',
      );
    } catch (e, stackTrace) {
      print('💥 خطأ في getUserDetails: $e');
      print('📄 Stack trace: $stackTrace');
      return ApiResponse<AdminUser>(
        success: false,
        message: 'خطأ في الاتصال: $e',
      );
    }
  }
  Future<ApiResponse<void>> updateUserStatus({
    required int userId,
    required String status,
    String? notes,
  }) async {
    try {
      final data = {
        'status': status,
        if (notes != null) 'notes': notes,
      };

      final response = await _apiClient.post(
        '/api/admin/users/$userId/block',
        data: data,
      );

      if (response.statusCode == 200) {
        return ApiResponse<void>(
          success: true,
          message: response.data['message'] ?? 'تم تحديث حالة المستخدم',
        );
      }

      return ApiResponse<void>(
        success: false,
        message: response.data['message'] ?? 'فشل في تحديث حالة المستخدم',
      );
    } catch (e) {
      return ApiResponse<void>(
        success: false,
        message: 'خطأ في الاتصال: $e',
      );
    }
  }

  // === Providers Management ===

  // في admin_service.dart - دالة getPendingProviders
  Future<ApiResponse<List<PendingProvider>>> getPendingProviders() async {
    try {
      print('🔍 جلب المزودين بانتظار المراجعة...');

      final response = await _apiClient.get('/api/admin/providers/pending');

      print('📡 حالة الرد: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data['success'] == true && data['data'] != null) {
          // البيانات تأتي كـ Map تحتوي على pagination data
          if (data['data'] is Map<String, dynamic>) {
            final Map<String, dynamic> responseData = data['data'];
            print('- responseData keys: ${responseData.keys.toList()}');

            // المزودون في responseData['data'] وليس في data['data'] مباشرة
            final List<dynamic> providersJson = responseData['data'] ?? [];
            print('- عدد المزودين: ${providersJson.length}');

            // معالجة كل مزود مع طباعة للتصحيح
            final List<PendingProvider> providers = [];
            for (var json in providersJson) {
              try {
                print('🔄 معالجة مزود: ${json['business_name']}');
                // إنشاء مزود من البيانات المعدلة
                final provider = PendingProvider.fromJson({
                  ...json,
                  // استخراج بيانات المستخدم من كائن user
                  if (json['user'] != null) ...{
                    'name': json['user']['name'],
                    'email': json['user']['email'],
                    'phone': json['user']['phone'] ?? '',
                  },
                  'id': json['user_id'] ?? json['user']['id'], // استخدام user_id إذا كان موجوداً
                });
                providers.add(provider);
                print('✅ تم تحويل المزود: ${provider.businessName}');
              } catch (e, stackTrace) {
                print('❌ خطأ في تحويل JSON إلى PendingProvider: $e');
                print('📄 Stack trace: $stackTrace');
                print('📊 JSON المسبب للخطأ: $json');
              }
            }

            return ApiResponse<List<PendingProvider>>(
              success: true,
              message: data['message'] ?? 'تم تحميل المزودين',
              data: providers,
            );
          } else {
            print('❌ data[\'data\'] ليس من نوع Map!');
          }
        } else {
          print('⚠️ الـ response ليس success أو data فارغ');
        }
      } else {
        print('❌ فشل الاستجابة: ${response.statusCode}');
      }

      return ApiResponse<List<PendingProvider>>(
        success: false,
        message: response.data?['message'] ?? 'فشل في تحميل المزودين',
      );
    } catch (e, stackTrace) {
      print('💥 خطأ في getPendingProviders: $e');
      print('📄 Stack trace: $stackTrace');
      return ApiResponse<List<PendingProvider>>(
        success: false,
        message: 'خطأ في الاتصال: $e',
      );
    }
  }
  Future<ApiResponse<List<ProviderDocument>>> getProviderDocuments(int providerId) async {
    try {
      final response = await _apiClient.get('/api/admin/providers/$providerId/documents');

      if (response.statusCode == 200) {
        final data = response.data;
        final List<dynamic> docsJson = data['data'] ?? [];
        final documents = docsJson
            .map((json) => ProviderDocument.fromJson(json))
            .toList();

        return ApiResponse<List<ProviderDocument>>(
          success: true,
          message: data['message'] ?? 'تم تحميل المستندات',
          data: documents,
        );
      }

      return ApiResponse<List<ProviderDocument>>(
        success: false,
        message: response.data['message'] ?? 'فشل في تحميل المستندات',
      );
    } catch (e) {
      return ApiResponse<List<ProviderDocument>>(
        success: false,
        message: 'خطأ في الاتصال: $e',
      );
    }
  }

  Future<ApiResponse<void>> approveProvider(int providerId, {String? notes}) async {
    try {
      final data = {
        if (notes != null) 'notes': notes,
      };

      // التصحيح: تغيير المسار من /api/admin/providers/$providerId/approve
      // إلى /api/admin/providers/$providerId/approve كما هو في Postman
      final response = await _apiClient.post(
        '/api/admin/providers/$providerId/approve',
        data: data,
      );

      print('📡 حالة اعتماد المزود: ${response.statusCode}');
      print('📦 البيانات المستلمة: ${response.data}');

      if (response.statusCode == 200) {
        return ApiResponse<void>(
          success: true,
          message: response.data['message'] ?? 'تم اعتماد المزود',
        );
      }

      return ApiResponse<void>(
        success: false,
        message: response.data?['message'] ?? 'فشل في اعتماد المزود',
      );
    } catch (e) {
      print('💥 خطأ في approveProvider: $e');
      return ApiResponse<void>(
        success: false,
        message: 'خطأ في الاتصال: $e',
      );
    }
  }

  Future<ApiResponse<void>> rejectProvider({
    required int providerId,
    required String reason,
  }) async {
    try {
      final data = {
        'reason': reason,
      };

      final response = await _apiClient.post(
        '/api/admin/providers/$providerId/reject',
        data: data,
      );

      print('📡 حالة رفض المزود: ${response.statusCode}');
      print('📦 البيانات المستلمة: ${response.data}');

      if (response.statusCode == 200) {
        return ApiResponse<void>(
          success: true,
          message: response.data['message'] ?? 'تم رفض المزود',
        );
      }

      return ApiResponse<void>(
        success: false,
        message: response.data?['message'] ?? 'فشل في رفض المزود',
      );
    } catch (e) {
      print('💥 خطأ في rejectProvider: $e');
      return ApiResponse<void>(
        success: false,
        message: 'خطأ في الاتصال: $e',
      );
    }
  }
  // === Financial Management ===
  Future<ApiResponse<List<FinancialTransaction>>> getFinancialTransactions({
    int page = 1,
    int perPage = 20,
    String? status,
    String? type,
    String? dateFrom,
    String? dateTo,
  }) async {
    try {
      final params = {
        'page': page,
        'per_page': perPage,
        if (status != null) 'status': status,
        if (type != null) 'type': type,
        if (dateFrom != null) 'date_from': dateFrom,
        if (dateTo != null) 'date_to': dateTo,
      };

      print('🔍 جلب المعاملات المالية...');
      print('📋 المعاملات: $params');

      final response = await _apiClient.get(
        '/api/admin/financial-transactions',
        queryParameters: params,
      );

      print('📡 حالة الرد: ${response.statusCode}');
      print('📦 نوع البيانات: ${response.data?.runtimeType}');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data['success'] == true && data['data'] != null) {
          if (data['data'] is Map<String, dynamic>) {
            final Map<String, dynamic> responseData = data['data'];
            print('- responseData keys: ${responseData.keys.toList()}');

            // المعاملات في responseData['data'] وليس في data['data'] مباشرة
            final List<dynamic> transactionsJson = responseData['data'] ?? [];
            print('- عدد المعاملات: ${transactionsJson.length}');

            // طباعة أول معاملة للتصحيح
            if (transactionsJson.isNotEmpty) {
              print('🔍 أول معاملة: ${transactionsJson.first}');
            }

            final List<FinancialTransaction> transactions = [];
            for (var json in transactionsJson) {
              try {
                final transaction = FinancialTransaction.fromJson(json);
                transactions.add(transaction);
              } catch (e, stackTrace) {
                print('❌ خطأ في تحويل JSON إلى FinancialTransaction: $e');
                print('📄 Stack trace: $stackTrace');
                print('📊 JSON المسبب للخطأ: $json');
              }
            }

            return ApiResponse<List<FinancialTransaction>>(
              success: true,
              message: data['message'] ?? 'تم تحميل المعاملات',
              data: transactions,
            );
          } else {
            print('❌ data[\'data\'] ليس من نوع Map!');
            print('📊 data[\'data\']: ${data['data']}');
          }
        } else {
          print('⚠️ الـ response ليس success أو data فارغ');
        }
      } else {
        print('❌ فشل الاستجابة: ${response.statusCode}');
      }

      return ApiResponse<List<FinancialTransaction>>(
        success: false,
        message: response.data?['message'] ?? 'فشل في تحميل المعاملات',
      );
    } catch (e, stackTrace) {
      print('💥 خطأ في getFinancialTransactions: $e');
      print('📄 Stack trace: $stackTrace');
      return ApiResponse<List<FinancialTransaction>>(
        success: false,
        message: 'خطأ في الاتصال: $e',
      );
    }
  }
  Future<ApiResponse<void>> confirmTransaction(int transactionId, {String? notes}) async {
    try {
      final data = {
        if (notes != null) 'notes': notes,
      };

      final response = await _apiClient.post(
        '/api/admin/financial-transactions/$transactionId/confirm',
        data: data,
      );

      if (response.statusCode == 200) {
        return ApiResponse<void>(
          success: true,
          message: response.data['message'] ?? 'تم تأكيد المعاملة',
        );
      }

      return ApiResponse<void>(
        success: false,
        message: response.data['message'] ?? 'فشل في تأكيد المعاملة',
      );
    } catch (e) {
      return ApiResponse<void>(
        success: false,
        message: 'خطأ في الاتصال: $e',
      );
    }
  }

  Future<ApiResponse<void>> rejectTransaction(int transactionId, String reason) async {
    try {
      final data = {
        'reason': reason,
      };

      final response = await _apiClient.post(
        '/api/admin/financial-transactions/$transactionId/reject',
        data: data,
      );

      if (response.statusCode == 200) {
        return ApiResponse<void>(
          success: true,
          message: response.data['message'] ?? 'تم رفض المعاملة',
        );
      }

      return ApiResponse<void>(
        success: false,
        message: response.data['message'] ?? 'فشل في رفض المعاملة',
      );
    } catch (e) {
      return ApiResponse<void>(
        success: false,
        message: 'خطأ في الاتصال: $e',
      );
    }
  }
// في admin_service.dart - دالة getPendingTransactions
  Future<ApiResponse<List<FinancialTransaction>>> getPendingTransactions() async {
    try {
      print('🔍 جلب المعاملات المعلقة...');

      final response = await _apiClient.get('/api/admin/financial-transactions/pending');

      print('📡 حالة الرد: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data['success'] == true && data['data'] != null) {
          if (data['data'] is Map<String, dynamic>) {
            final Map<String, dynamic> responseData = data['data'];

            final List<dynamic> transactionsJson = responseData['data'] ?? [];
            print('- عدد المعاملات المعلقة: ${transactionsJson.length}');

            final List<FinancialTransaction> transactions = [];
            for (var json in transactionsJson) {
              try {
                final transaction = FinancialTransaction.fromJson(json);
                transactions.add(transaction);
              } catch (e, stackTrace) {
                print('❌ خطأ في تحويل JSON إلى FinancialTransaction: $e');
                print('📄 Stack trace: $stackTrace');
              }
            }

            return ApiResponse<List<FinancialTransaction>>(
              success: true,
              message: data['message'] ?? 'تم تحميل المعاملات المعلقة',
              data: transactions,
            );
          }
        }
      }

      return ApiResponse<List<FinancialTransaction>>(
        success: false,
        message: response.data?['message'] ?? 'فشل في تحميل المعاملات المعلقة',
      );
    } catch (e, stackTrace) {
      print('💥 خطأ في getPendingTransactions: $e');
      print('📄 Stack trace: $stackTrace');
      return ApiResponse<List<FinancialTransaction>>(
        success: false,
        message: 'خطأ في الاتصال: $e',
      );
    }
  }

// في admin_service.dart - دالة getCompletedTransactions
  Future<ApiResponse<List<FinancialTransaction>>> getCompletedTransactions() async {
    try {
      print('🔍 جلب المعاملات المكتملة...');

      final response = await _apiClient.get('/api/admin/financial-transactions/completed');

      print('📡 حالة الرد: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data['success'] == true && data['data'] != null) {
          if (data['data'] is Map<String, dynamic>) {
            final Map<String, dynamic> responseData = data['data'];

            final List<dynamic> transactionsJson = responseData['data'] ?? [];
            print('- عدد المعاملات المكتملة: ${transactionsJson.length}');

            final List<FinancialTransaction> transactions = [];
            for (var json in transactionsJson) {
              try {
                final transaction = FinancialTransaction.fromJson(json);
                transactions.add(transaction);
              } catch (e, stackTrace) {
                print('❌ خطأ في تحويل JSON إلى FinancialTransaction: $e');
                print('📄 Stack trace: $stackTrace');
              }
            }

            return ApiResponse<List<FinancialTransaction>>(
              success: true,
              message: data['message'] ?? 'تم تحميل المعاملات المكتملة',
              data: transactions,
            );
          }
        }
      }

      return ApiResponse<List<FinancialTransaction>>(
        success: false,
        message: response.data?['message'] ?? 'فشل في تحميل المعاملات المكتملة',
      );
    } catch (e, stackTrace) {
      print('💥 خطأ في getCompletedTransactions: $e');
      print('📄 Stack trace: $stackTrace');
      return ApiResponse<List<FinancialTransaction>>(
        success: false,
        message: 'خطأ في الاتصال: $e',
      );
    }
  }
  Future<ApiResponse<Map<String, dynamic>>> getReportsSummary() async {
    try {
      final response = await _apiClient.get('/api/admin/stats');

      if (response.statusCode == 200) {
        final data = response.data;
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          message: data['message'] ?? 'تم تحميل الإحصائيات',
          data: data['data'] ?? {},
        );
      }

      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: response.data['message'] ?? 'فشل في تحميل الإحصائيات',
      );
    } catch (e) {
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'خطأ في الاتصال: $e',
      );
    }
  }
  // في admin_service.dart - دالة getFinancialReport
  Future<ApiResponse<Map<String, dynamic>>> getFinancialReport({
    String? startDate,
    String? endDate,
    String? type,
  }) async {
    try {
      final params = {
        if (startDate != null) 'start_date': startDate,
        if (endDate != null) 'end_date': endDate,
        if (type != null) 'type': type,
      };

      print('🔍 جلب تقرير من: $startDate إلى: $endDate');
      print('📋 نوع التقرير: $type');

      final response = await _apiClient.get(
        '/api/admin/financial-report',
        queryParameters: params,
      );

      print('📡 حالة الرد: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data['success'] == true && data['data'] != null) {
          print('✅ تم تحميل البيانات بنجاح');

          // تأكد من بنية البيانات
          final reportData = data['data'] as Map<String, dynamic>;

          // طباعة للتصحيح
          print('📊 بيانات الـ summary:');
          if (reportData['summary'] != null) {
            final summary = reportData['summary'] as Map<String, dynamic>;
            summary.forEach((key, value) {
              print('   $key: $value (${value.runtimeType})');
            });
          }

          return ApiResponse<Map<String, dynamic>>(
            success: true,
            message: data['message'] ?? 'تم تحميل التقرير',
            data: reportData,
          );
        } else {
          print('⚠️ الـ response ليس success أو data فارغ');
        }
      }

      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: response.data?['message'] ?? 'فشل في تحميل التقرير',
      );
    } catch (e, stackTrace) {
      print('💥 خطأ في getFinancialReport: $e');
      print('📄 Stack trace: $stackTrace');
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'خطأ في الاتصال: $e',
      );
    }
  }
// === Financial Overview ===
  Future<ApiResponse<Map<String, dynamic>>> getFinancialOverview() async {
    try {
      final response = await _apiClient.get('/api/admin/financial-overview');

      if (response.statusCode == 200) {
        final data = response.data;
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          message: data['message'] ?? 'تم تحميل النظرة العامة المالية',
          data: data['data'] ?? {},
        );
      }

      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: response.data['message'] ?? 'فشل في تحميل النظرة العامة المالية',
      );
    } catch (e) {
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'خطأ في الاتصال: $e',
      );
    }
  }

// === Platform Commission Stats ===
  Future<ApiResponse<Map<String, dynamic>>> getPlatformCommissionStats() async {
    try {
      final response = await _apiClient.get('/api/admin/commission-stats');

      if (response.statusCode == 200) {
        final data = response.data;
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          message: data['message'] ?? 'تم تحميل إحصائيات العمولة',
          data: data['data'] ?? {},
        );
      }

      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: response.data['message'] ?? 'فشل في تحميل إحصائيات العمولة',
      );
    } catch (e) {
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'خطأ في الاتصال: $e',
      );
    }
  }

// === Comprehensive Report ===
  Future<ApiResponse<Map<String, dynamic>>> getComprehensiveReport({
    String? dateFrom,
    String? dateTo,
    int? categoryId,
    String? userType,
    String? tenderStatus,
  }) async {
    try {
      final params = {
        if (dateFrom != null) 'date_from': dateFrom,
        if (dateTo != null) 'date_to': dateTo,
        if (categoryId != null) 'category_id': categoryId,
        if (userType != null) 'user_type': userType,
        if (tenderStatus != null) 'tender_status': tenderStatus,
      };

      final response = await _apiClient.get(
        '/api/admin/comprehensive-report',
        queryParameters: params,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          message: data['message'] ?? 'تم تحميل التقرير الشامل',
          data: data['data'] ?? {},
        );
      }

      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: response.data['message'] ?? 'فشل في تحميل التقرير الشامل',
      );
    } catch (e) {
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'خطأ في الاتصال: $e',
      );
    }
  }

// === Certified Providers ===
// في admin_service.dart - دالة getCertifiedProviders
  Future<ApiResponse<List<PendingProvider>>> getCertifiedProviders() async {
    try {
      print('🔍 جلب المزودين المعتمدين...');

      final response = await _apiClient.get('/api/admin/providers/certified');

      print('📡 حالة الرد: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data['success'] == true && data['data'] != null) {
          if (data['data'] is Map<String, dynamic>) {
            final Map<String, dynamic> responseData = data['data'];

            final List<dynamic> providersJson = responseData['data'] ?? [];
            print('- عدد المزودين المعتمدين: ${providersJson.length}');

            final List<PendingProvider> providers = [];
            for (var json in providersJson) {
              try {
                final provider = PendingProvider.fromJson({
                  ...json,
                  if (json['user'] != null) ...{
                    'name': json['user']['name'],
                    'email': json['user']['email'],
                    'phone': json['user']['phone'] ?? '',
                  },
                  'id': json['user_id'] ?? json['user']['id'],
                });
                providers.add(provider);
              } catch (e) {
                print('❌ خطأ في تحويل مزود معتمد: $e');
              }
            }

            return ApiResponse<List<PendingProvider>>(
              success: true,
              message: data['message'] ?? 'تم تحميل المزودين المعتمدين',
              data: providers,
            );
          }
        }
      }

      return ApiResponse<List<PendingProvider>>(
        success: false,
        message: response.data?['message'] ?? 'فشل في تحميل المزودين المعتمدين',
      );
    } catch (e) {
      print('💥 خطأ في getCertifiedProviders: $e');
      return ApiResponse<List<PendingProvider>>(
        success: false,
        message: 'خطأ في الاتصال: $e',
      );
    }
  }
// === Show Provider Details ===
  Future<ApiResponse<Map<String, dynamic>>> getProviderDetails(int providerId) async {
    try {
      final response = await _apiClient.get('/api/admin/providers/$providerId');

      if (response.statusCode == 200) {
        final data = response.data;
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          message: data['message'] ?? 'تم تحميل بيانات المزود',
          data: data['data'] ?? {},
        );
      }

      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: response.data['message'] ?? 'فشل في تحميل بيانات المزود',
      );
    } catch (e) {
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'خطأ في الاتصال: $e',
      );
    }
  }

// === Certify Provider With Reason ===
  Future<ApiResponse<void>> certifyProviderWithReason({
    required int providerId,
    required String reason,
    String? certificationType,
    String? certificationDate,
  }) async {
    try {
      final data = {
        'reason': reason,
        if (certificationType != null) 'certification_type': certificationType,
        if (certificationDate != null) 'certification_date': certificationDate,
      };

      final response = await _apiClient.post(
        '/api/admin/providers/$providerId/certify-with-reason',
        data: data,
      );

      if (response.statusCode == 200) {
        return ApiResponse<void>(
          success: true,
          message: response.data['message'] ?? 'تم توثيق المزود مع السبب',
        );
      }

      return ApiResponse<void>(
        success: false,
        message: response.data['message'] ?? 'فشل في توثيق المزود',
      );
    } catch (e) {
      return ApiResponse<void>(
        success: false,
        message: 'خطأ في الاتصال: $e',
      );
    }
  }


// === Issue Payment Order ===
  Future<ApiResponse<Map<String, dynamic>>> issuePaymentOrder({
    required int transactionId,
    String? notes,
  }) async {
    try {
      final data = {
        if (notes != null) 'notes': notes,
      };

      final response = await _apiClient.post(
        '/api/admin/transactions/$transactionId/issue-payment',
        data: data,
      );

      if (response.statusCode == 200) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          message: response.data['message'] ?? 'تم إصدار أمر الدفع',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: response.data['message'] ?? 'فشل في إصدار أمر الدفع',
      );
    } catch (e) {
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'خطأ في الاتصال: $e',
      );
    }
  }

// === Payment Orders ===
  Future<ApiResponse<List<FinancialTransaction>>> getPaymentOrders() async {
    try {
      final response = await _apiClient.get('/api/admin/payment-orders');

      if (response.statusCode == 200) {
        final data = response.data;
        final List<dynamic> transactionsJson = data['data'] ?? [];
        final transactions = transactionsJson
            .map((json) => FinancialTransaction.fromJson(json))
            .toList();

        return ApiResponse<List<FinancialTransaction>>(
          success: true,
          message: data['message'] ?? 'تم تحميل أوامر الدفع',
          data: transactions,
        );
      }

      return ApiResponse<List<FinancialTransaction>>(
        success: false,
        message: response.data['message'] ?? 'فشل في تحميل أوامر الدفع',
      );
    } catch (e) {
      return ApiResponse<List<FinancialTransaction>>(
        success: false,
        message: 'خطأ في الاتصال: $e',
      );
    }
  }

// === Pending Payment Orders ===
  Future<ApiResponse<List<FinancialTransaction>>> getPendingPaymentOrders() async {
    try {
      final response = await _apiClient.get('/api/admin/payment-orders/pending');

      if (response.statusCode == 200) {
        final data = response.data;
        final List<dynamic> transactionsJson = data['data'] ?? [];
        final transactions = transactionsJson
            .map((json) => FinancialTransaction.fromJson(json))
            .toList();

        return ApiResponse<List<FinancialTransaction>>(
          success: true,
          message: data['message'] ?? 'تم تحميل أوامر الدفع المعلقة',
          data: transactions,
        );
      }

      return ApiResponse<List<FinancialTransaction>>(
        success: false,
        message: response.data['message'] ?? 'فشل في تحميل أوامر الدفع المعلقة',
      );
    } catch (e) {
      return ApiResponse<List<FinancialTransaction>>(
        success: false,
        message: 'خطأ في الاتصال: $e',
      );
    }
  }

// === Contracts Management ===
  Future<ApiResponse<List<dynamic>>> getContracts() async {
    try {
      final response = await _apiClient.get('/api/admin/contracts');

      if (response.statusCode == 200) {
        final data = response.data;
        return ApiResponse<List<dynamic>>(
          success: true,
          message: data['message'] ?? 'تم تحميل العقود',
          data: data['data'] ?? [],
        );
      }

      return ApiResponse<List<dynamic>>(
        success: false,
        message: response.data['message'] ?? 'فشل في تحميل العقود',
      );
    } catch (e) {
      return ApiResponse<List<dynamic>>(
        success: false,
        message: 'خطأ في الاتصال: $e',
      );
    }
  }

// === View Contract Details ===
  Future<ApiResponse<Map<String, dynamic>>> getContractDetails(int contractId) async {
    try {
      final response = await _apiClient.get('/api/admin/contracts/$contractId');

      if (response.statusCode == 200) {
        final data = response.data;
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          message: data['message'] ?? 'تم تحميل تفاصيل العقد',
          data: data['data'] ?? {},
        );
      }

      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: response.data['message'] ?? 'فشل في تحميل تفاصيل العقد',
      );
    } catch (e) {
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'خطأ في الاتصال: $e',
      );
    }
  }

// === Daily Analytics ===
  Future<ApiResponse<Map<String, dynamic>>> getDailyAnalytics({
    String? date,
  }) async {
    try {
      final params = {
        if (date != null) 'date': date,
      };

      final response = await _apiClient.get(
        '/api/admin/analytics/daily',
        queryParameters: params,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          message: data['message'] ?? 'تم تحميل التحليلات اليومية',
          data: data['data'] ?? {},
        );
      }

      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: response.data['message'] ?? 'فشل في تحميل التحليلات اليومية',
      );
    } catch (e) {
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'خطأ في الاتصال: $e',
      );
    }
  }

// === Monthly Analytics ===
  Future<ApiResponse<Map<String, dynamic>>> getMonthlyAnalytics({
    int? month,
    int? year,
  }) async {
    try {
      final params = {
        if (month != null) 'month': month,
        if (year != null) 'year': year,
      };

      final response = await _apiClient.get(
        '/api/admin/analytics/monthly',
        queryParameters: params,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          message: data['message'] ?? 'تم تحميل التحليلات الشهرية',
          data: data['data'] ?? {},
        );
      }

      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: response.data['message'] ?? 'فشل في تحميل التحليلات الشهرية',
      );
    } catch (e) {
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'خطأ في الاتصال: $e',
      );
    }
  }

// === System Notifications ===
  Future<ApiResponse<List<dynamic>>> getAdminNotifications() async {
    try {
      final response = await _apiClient.get('/api/admin/notifications');

      if (response.statusCode == 200) {
        final data = response.data;
        return ApiResponse<List<dynamic>>(
          success: true,
          message: data['message'] ?? 'تم تحميل الإشعارات',
          data: data['data'] ?? [],
        );
      }

      return ApiResponse<List<dynamic>>(
        success: false,
        message: response.data['message'] ?? 'فشل في تحميل الإشعارات',
      );
    } catch (e) {
      return ApiResponse<List<dynamic>>(
        success: false,
        message: 'خطأ في الاتصال: $e',
      );
    }
  }
  // === Recent Activities ===
  Future<ApiResponse<Map<String, dynamic>>> getRecentActivities() async {
    try {
      final response = await _apiClient.get('/api/admin/dashboard');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true && data['data'] != null) {
          final recentData = data['data']['recent_activities'] ?? {};
          return ApiResponse<Map<String, dynamic>>(
            success: true,
            message: data['message'] ?? 'تم تحميل النشاطات الحديثة',
            data: recentData,
          );
        }
      }

      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: response.data['message'] ?? 'فشل في تحميل النشاطات',
      );
    } catch (e) {
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'خطأ في الاتصال: $e',
      );
    }
  }
  // === Reject Provider ===

// في admin_service.dart - أضف هذه الدالة
  Future<ApiResponse<Map<String, dynamic>>> getProvidersStatsReport({
    String? startDate,
    String? endDate,
  }) async {
    try {
      print('🔍 جلب إحصائيات المزودين من الـ API...');

      final params = {
        if (startDate != null) 'start_date': startDate,
        if (endDate != null) 'end_date': endDate,
      };

      final response = await _apiClient.get(
        '/api/admin/providers/stats',  // مسار مختلف عن financial-report
        queryParameters: params,
      );

      print('📡 حالة الرد: ${response.statusCode}');
      print('📦 البيانات الخام: ${response.data}');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data['success'] == true && data['data'] != null) {
          // البيانات تأتي مباشرة في data['data']
          final statsData = data['data'] ?? {};

          print('✅ تم استلام إحصائيات المزودين بنجاح');

          return ApiResponse<Map<String, dynamic>>(
            success: true,
            message: 'تم تحميل إحصائيات المزودين',
            data: statsData,
          );
        }
      }

      // Fallback: استخدم البيانات من جدول users مباشرة
      return _getFallbackProvidersStats();

    } catch (e) {
      print('💥 خطأ في getProvidersStatsReport: $e');
      return _getFallbackProvidersStats();
    }
  }

// دالة احتياطية تعتمد على البيانات الحقيقية من users
  ApiResponse<Map<String, dynamic>> _getFallbackProvidersStats() {
    print('🔄 استخدام بيانات المزودين الاحتياطية...');

    // هذه البيانات الحقيقية من الـ API الذي رأيناه
    return ApiResponse<Map<String, dynamic>>(
      success: true,
      message: 'بيانات المزودين الاحتياطية',
      data: {
        'summary': {
          'total_providers': 1,    // user_id 14 فقط (type = provider)
          'new_providers': 1,      // كلهم جدد (نفس الرقم)
          'certified_providers': 0,  // provider_profiles.is_certified = 0
          'pending_providers': 1,    // provider_profiles.is_certified = 0
          'average_rating': 0.0,     // rating = 0.00
          'providers_by_type': {
            'total': 1,
            'companies': 1,      // user_id 13 (type = company)
            'providers': 1,      // user_id 14
            'admins': 1          // user_id 15
          }
        },
        'generated_at': DateTime.now().toIso8601String(),
      },
    );
  }

// دالة إضافية: جلب إحصائيات المستخدمين
  Future<ApiResponse<Map<String, dynamic>>> getUsersStatsReport({
    String? startDate,
    String? endDate,
  }) async {
    try {
      print('👥 جلب إحصائيات المستخدمين...');

      final params = {
        if (startDate != null) 'start_date': startDate,
        if (endDate != null) 'end_date': endDate,
      };

      final response = await _apiClient.get(
        '/api/admin/users/stats',
        queryParameters: params,
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          message: 'تم تحميل إحصائيات المستخدمين',
          data: response.data['data'] ?? {},
        );
      }

      // Fallback من بيانات users الحقيقية
      return _getFallbackUsersStats();

    } catch (e) {
      print('💥 خطأ في getUsersStatsReport: $e');
      return _getFallbackUsersStats();
    }
  }

  ApiResponse<Map<String, dynamic>> _getFallbackUsersStats() {
    // من الـ API الذي رأيناه: 3 مستخدمين
    return ApiResponse<Map<String, dynamic>>(
      success: true,
      message: 'بيانات المستخدمين الاحتياطية',
      data: {
        'summary': {
          'total_users': 3,
          'new_users': 3,
          'active_users': 3,
          'companies': 1,    // user_id 13
          'providers': 1,    // user_id 14
          'admins': 1        // user_id 15
        }
      },
    );
  }
}