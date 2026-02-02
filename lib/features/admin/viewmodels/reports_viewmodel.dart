// lib/features/admin/viewmodels/reports_viewmodel.dart
import 'package:flutter/material.dart';
import '../../../core/api/api_response.dart';
import '../services/admin_service.dart';

class ReportsViewModel extends ChangeNotifier {
  final AdminService _adminService = AdminService();

  Map<String, dynamic>? _reportData;
  bool _isLoading = false;
  String? _errorMessage;

  Map<String, dynamic>? get reportData => _reportData;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // في reports_viewmodel.dart
  // في reports_viewmodel.dart - تحديث دالة generateReport
  Future<void> generateReport({
    required String startDate,
    required String endDate,
    required String type,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _reportData = null;
    notifyListeners();

    try {
      print('📊 جلب تقرير نوع: $type');
      print('📅 من: $startDate إلى: $endDate');

      ApiResponse<Map<String, dynamic>> response;

      // استخدام الدوال المنفصلة الجديدة التي أضفتها في admin_service.dart
      switch (type) {
        case 'users':
          response = await _adminService.getUsersStatsReport(
            startDate: startDate,
            endDate: endDate,
          );
          break;

        case 'providers':
          response = await _adminService.getProvidersStatsReport(
            startDate: startDate,
            endDate: endDate,
          );
          break;

        case 'tenders':
        // خيار 1: استخدام التقرير المالي الحالي (لديه بيانات مناقصات)
          response = await _adminService.getFinancialReport(
            startDate: startDate,
            endDate: endDate,
            type: 'tenders', // هذه المعلمة قد تتجاهل
          );
          break;

        case 'financial':
        default:
          response = await _adminService.getFinancialReport(
            startDate: startDate,
            endDate: endDate,
            type: 'financial',
          );
      }

      if (response.success) {
        _reportData = _processReportData(response.data, type);
        print('✅ تم تحميل تقرير $type بنجاح');

        // طباعة للتصحيح
        print('📊 نوع التقرير: $type');
        print('🗝️ المفاتيح المتاحة: ${_reportData?.keys.toList()}');

        if (_reportData?['summary'] != null) {
          final summary = _reportData!['summary'] as Map<String, dynamic>;
          print('📈 بيانات الـ summary:');
          summary.forEach((key, value) {
            print('   $key: $value (${value.runtimeType})');
          });
        }
      } else {
        _errorMessage = response.message;
        print('❌ فشل في تحميل تقرير $type: $_errorMessage');

        // إذا فشل جلب التقرير المحدد، نستخدم التقرير المالي كـ fallback
        if (type != 'financial') {
          print('🔄 تجربة التقرير المالي كـ fallback...');
          response = await _adminService.getFinancialReport(
            startDate: startDate,
            endDate: endDate,
            type: 'financial',
          );

          if (response.success) {
            _reportData = _processReportData(response.data, type);
            _errorMessage = null;
            print('✅ تم استخدام التقرير المالي كـ fallback');
          }
        }
      }
    } catch (e, stackTrace) {
      _errorMessage = 'خطأ في الاتصال: $e';
      print('💥 خطأ في generateReport: $e');
      print('📄 Stack trace: $stackTrace');
    }

    _isLoading = false;
    notifyListeners();
  }


// دالة لمعالجة البيانات
// في reports_viewmodel.dart - تحديث دالة _processReportData
  Map<String, dynamic> _processReportData(Map<String, dynamic>? rawData, String type) {
    if (rawData == null) return {};

    try {
      // إنشاء نسخة من البيانات
      final processedData = Map<String, dynamic>.from(rawData);

      // إذا كان summary موجوداً، قم بمعالجته
      if (processedData['summary'] != null) {
        final summary = Map<String, dynamic>.from(processedData['summary'] ?? {});

        // تخصيص المعالجة بناءً على نوع التقرير
        final processedSummary = summary.map((key, value) {
          dynamic processedValue = value;

          // معالجة حسب نوع التقرير
          switch (type) {
            case 'users':
              if (value == null) {
                // قيم افتراضية لتقرير المستخدمين
                if (key.contains('users') || key.contains('providers') || key.contains('admins')) {
                  processedValue = 0;
                } else if (key.contains('percentage') || key.contains('rate')) {
                  processedValue = 0.0;
                }
              }
              break;

            case 'providers':
              if (value == null) {
                // قيم افتراضية لتقرير المزودين
                if (key.contains('providers') || key.contains('pending') || key.contains('certified')) {
                  processedValue = 0;
                } else if (key.contains('rating') || key.contains('average')) {
                  processedValue = 0.0;
                }
              }
              break;

            case 'tenders':
              if (value == null) {
                // قيم افتراضية لتقرير المناقصات
                if (key.contains('tenders') || key.contains('bids') || key.contains('offers')) {
                  processedValue = 0;
                } else if (key.contains('budget') || key.contains('amount')) {
                  processedValue = 0.0;
                }
              }
              break;

            case 'financial':
            default:
              if (value == null) {
                // قيم افتراضية للتقرير المالي
                if (key.contains('transactions') || key.contains('invoices')) {
                  processedValue = 0;
                } else if (key.contains('amount') || key.contains('commission') || key.contains('fee')) {
                  processedValue = 0.0;
                }
              }
          }

          // تحويل القيم الرقمية من String
          if (processedValue is String) {
            if (_isNumeric(processedValue)) {
              // إذا كانت تحتوي على فاصلة عشرية
              if (processedValue.contains('.')) {
                processedValue = double.tryParse(processedValue) ?? 0.0;
              } else {
                processedValue = int.tryParse(processedValue) ?? 0;
              }
            }
          }

          return MapEntry(key, processedValue);
        });

        processedData['summary'] = processedSummary;
      }

      // إضافة نوع التقرير إلى البيانات
      processedData['report_type'] = type;
      processedData['processed_at'] = DateTime.now().toIso8601String();

      return processedData;
    } catch (e) {
      print('❌ خطأ في معالجة البيانات: $e');
      return rawData; // إرجاع البيانات كما هي في حالة الخطأ
    }
  }

// دالة مساعدة للتحقق إذا كانت القيمة رقمية
  bool _isNumeric(String str) {
    if (str.isEmpty) return false;
    final number = str.replaceAll(',', '');
    return double.tryParse(number) != null;
  }
  void clearReport() {
    _reportData = null;
    notifyListeners();
  }
  // دالة خاصة لاستخراج بيانات المناقصات من التقرير المالي
  Map<String, dynamic> _extractTendersFromFinancial(Map<String, dynamic> financialData) {
    final summary = financialData['summary'] ?? {};

    return {
      'summary': {
        'total_tenders': summary['total_tenders'] ?? 0,
        'open_tenders': summary['open_tenders'] ?? 0,
        'completed_tenders': summary['completed_tenders'] ?? 0,
        'awarded_tenders': summary['awarded_tenders'] ?? 0,
        'total_bids': summary['total_bids'] ?? 0,
        'accepted_bids': summary['accepted_bids'] ?? 0,
        'rejected_bids': summary['rejected_bids'] ?? 0,
        'pending_bids': summary['pending_bids'] ?? 0,
        'total_budget': summary['total_budget'] ?? 0.0,
        'average_budget': summary['average_budget'] ?? 0.0,
        'total_bid_amount': summary['total_bid_amount'] ?? 0.0,
        'average_bid_amount': summary['average_bid_amount'] ?? 0.0,
        'avg_bids_per_tender': summary['total_tenders'] > 0
            ? (summary['total_bids'] ?? 0) / (summary['total_tenders'] ?? 1)
            : 0,
      },
      'period': financialData['period'],
      'report_type': 'tenders',
    };
  }

}
