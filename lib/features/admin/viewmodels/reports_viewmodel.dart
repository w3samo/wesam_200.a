// lib/features/admin/viewmodels/reports_viewmodel.dart
import 'package:flutter/material.dart';
import '../../../core/api/api_response.dart';
import '../services/admin_service.dart';
import 'package:dio/dio.dart';
import 'package:tenders_platform/core/constants/strings.dart';

class ReportsViewModel extends ChangeNotifier {
  final AdminService _adminService = AdminService();

  Map<String, dynamic>? _reportData;
  bool _isLoading = false;
  String? _errorMessage;

  Map<String, dynamic>? get reportData => _reportData;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // ظپظٹ reports_viewmodel.dart
  // ظپظٹ reports_viewmodel.dart - طھط­ط¯ظٹط« ط¯ط§ظ„ط© generateReport
  Future<void> generateReport({
    required BuildContext context,
    required String startDate,
    required String endDate,
    required String type,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _reportData = null;
    notifyListeners();

    try {
      ApiResponse<Map<String, dynamic>> response;

      // ط§ط³طھط®ط¯ط§ظ… ط§ظ„ط¯ظˆط§ظ„ ط§ظ„ظ…ظ†ظپطµظ„ط© ط§ظ„ط¬ط¯ظٹط¯ط© ط§ظ„طھظٹ ط£ط¶ظپطھظ‡ط§ ظپظٹ admin_service.dart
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
          // ط®ظٹط§ط± 1: ط§ط³طھط®ط¯ط§ظ… ط§ظ„طھظ‚ط±ظٹط± ط§ظ„ظ…ط§ظ„ظٹ ط§ظ„ط­ط§ظ„ظٹ (ظ„ط¯ظٹظ‡ ط¨ظٹط§ظ†ط§طھ ظ…ظ†ط§ظ‚طµط§طھ)
          response = await _adminService.getFinancialReport(
            startDate: startDate,
            endDate: endDate,
            type: 'tenders', // ظ‡ط°ظ‡ ط§ظ„ظ…ط¹ظ„ظ…ط© ظ‚ط¯ طھطھط¬ط§ظ‡ظ„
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

        // ط·ط¨ط§ط¹ط© ظ„ظ„طھطµط­ظٹط­

        if (_reportData?['summary'] != null) {
          final summary = _reportData!['summary'] as Map<String, dynamic>;
          summary.forEach((key, value) {});
        }
      } else {
        _errorMessage = response.message;

        // ط¥ط°ط§ ظپط´ظ„ ط¬ظ„ط¨ ط§ظ„طھظ‚ط±ظٹط± ط§ظ„ظ…ط­ط¯ط¯طŒ ظ†ط³طھط®ط¯ظ… ط§ظ„طھظ‚ط±ظٹط± ط§ظ„ظ…ط§ظ„ظٹ ظƒظ€ fallback
        if (type != 'financial') {
          response = await _adminService.getFinancialReport(
            startDate: startDate,
            endDate: endDate,
            type: 'financial',
          );

          if (response.success) {
            _reportData = _processReportData(response.data, type);
            _errorMessage = null;
          }
        }
      }
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      if (statusCode == 500) {
        if (!context.mounted) return;
        _errorMessage = AppStrings.serverError(context);
      } else {
        if (!context.mounted) return;
        _errorMessage =
            '${AppStrings.connectionError(context)}: ${e.message ?? e.toString()}';
      }
    } catch (e) {
      if (!context.mounted) return;
      _errorMessage = '${AppStrings.connectionError(context)}: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

// دالة لمعالجة البيانات
// في reports_viewmodel.dart - تحديث دالة _processReportData
  Map<String, dynamic> _processReportData(
      Map<String, dynamic>? rawData, String type) {
    if (rawData == null) return {};

    try {
      // إنشاء نسخة من البيانات
      final processedData = Map<String, dynamic>.from(rawData);

      // ط¥ط°ط§ ظƒط§ظ† summary ظ…ظˆط¬ظˆط¯ط§ظ‹طŒ ظ‚ظ… ط¨ظ…ط¹ط§ظ„ط¬طھظ‡
      if (processedData['summary'] != null) {
        final summary =
            Map<String, dynamic>.from(processedData['summary'] ?? {});

        // طھط®طµظٹطµ ط§ظ„ظ…ط¹ط§ظ„ط¬ط© ط¨ظ†ط§ط،ظ‹ ط¹ظ„ظ‰ ظ†ظˆط¹ ط§ظ„طھظ‚ط±ظٹط±
        final processedSummary = summary.map((key, value) {
          dynamic processedValue = value;

          // ظ…ط¹ط§ظ„ط¬ط© ط­ط³ط¨ ظ†ظˆط¹ ط§ظ„طھظ‚ط±ظٹط±
          switch (type) {
            case 'users':
              if (value == null) {
                // ظ‚ظٹظ… ط§ظپطھط±ط§ط¶ظٹط© ظ„طھظ‚ط±ظٹط± ط§ظ„ظ…ط³طھط®ط¯ظ…ظٹظ†
                if (key.contains('users') ||
                    key.contains('providers') ||
                    key.contains('admins')) {
                  processedValue = 0;
                } else if (key.contains('percentage') || key.contains('rate')) {
                  processedValue = 0.0;
                }
              }
              break;

            case 'providers':
              if (value == null) {
                // ظ‚ظٹظ… ط§ظپطھط±ط§ط¶ظٹط© ظ„طھظ‚ط±ظٹط± ط§ظ„ظ…ط²ظˆط¯ظٹظ†
                if (key.contains('providers') ||
                    key.contains('pending') ||
                    key.contains('certified')) {
                  processedValue = 0;
                } else if (key.contains('rating') || key.contains('average')) {
                  processedValue = 0.0;
                }
              }
              break;

            case 'tenders':
              if (value == null) {
                // ظ‚ظٹظ… ط§ظپطھط±ط§ط¶ظٹط© ظ„طھظ‚ط±ظٹط± ط§ظ„ظ…ظ†ط§ظ‚طµط§طھ
                if (key.contains('tenders') ||
                    key.contains('bids') ||
                    key.contains('offers')) {
                  processedValue = 0;
                } else if (key.contains('budget') || key.contains('amount')) {
                  processedValue = 0.0;
                }
              }
              break;

            case 'financial':
            default:
              if (value == null) {
                // ظ‚ظٹظ… ط§ظپطھط±ط§ط¶ظٹط© ظ„ظ„طھظ‚ط±ظٹط± ط§ظ„ظ…ط§ظ„ظٹ
                if (key.contains('transactions') || key.contains('invoices')) {
                  processedValue = 0;
                } else if (key.contains('amount') ||
                    key.contains('commission') ||
                    key.contains('fee')) {
                  processedValue = 0.0;
                }
              }
          }

          // طھط­ظˆظٹظ„ ط§ظ„ظ‚ظٹظ… ط§ظ„ط±ظ‚ظ…ظٹط© ظ…ظ† String
          if (processedValue is String) {
            if (_isNumeric(processedValue)) {
              // ط¥ط°ط§ ظƒط§ظ†طھ طھط­طھظˆظٹ ط¹ظ„ظ‰ ظپط§طµظ„ط© ط¹ط´ط±ظٹط©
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

      // ط¥ط¶ط§ظپط© ظ†ظˆط¹ ط§ظ„طھظ‚ط±ظٹط± ط¥ظ„ظ‰ ط§ظ„ط¨ظٹط§ظ†ط§طھ
      processedData['report_type'] = type;
      processedData['processed_at'] = DateTime.now().toIso8601String();

      return processedData;
    } catch (e) {
      return rawData; // ط¥ط±ط¬ط§ط¹ ط§ظ„ط¨ظٹط§ظ†ط§طھ ظƒظ…ط§ ظ‡ظٹ ظپظٹ ط­ط§ظ„ط© ط§ظ„ط®ط·ط£
    }
  }

// ط¯ط§ظ„ط© ظ…ط³ط§ط¹ط¯ط© ظ„ظ„طھط­ظ‚ظ‚ ط¥ط°ط§ ظƒط§ظ†طھ ط§ظ„ظ‚ظٹظ…ط© ط±ظ‚ظ…ظٹط©
  bool _isNumeric(String str) {
    if (str.isEmpty) return false;
    final number = str.replaceAll(',', '');
    return double.tryParse(number) != null;
  }

  void clearReport() {
    _reportData = null;
    notifyListeners();
  }

  // ط¯ط§ظ„ط© ط®ط§طµط© ظ„ط§ط³طھط®ط±ط§ط¬ ط¨ظٹط§ظ†ط§طھ ط§ظ„ظ…ظ†ط§ظ‚طµط§طھ ظ…ظ† ط§ظ„طھظ‚ط±ظٹط± ط§ظ„ظ…ط§ظ„ظٹ
}
