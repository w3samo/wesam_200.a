import 'package:dio/dio.dart';
import 'package:tenders_platform/core/api/api_client.dart';
import 'package:tenders_platform/core/api/api_endpoints.dart';

class AuthRepository {
  final ApiClient _apiClient = ApiClient();

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.login,
        data: {
          'email': email,
          'password': password,
        },
      );

      _throwIfRequestFailed(response, fallbackMessage: 'Login failed');
      return _ensureMap(response.data,
          fallbackMessage: 'Invalid login response');
    } catch (e) {
      if (e is DioException) {}
      rethrow;
    }
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
    required String type,
    String? bankName,
    String? bankAccountNumber,
    String? authorizedPersonName,
    String? authorizedPersonTitle,
    String? specialization,
  }) async {
    try {
      final Map<String, dynamic> registerData = {
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
        'password_confirmation': passwordConfirmation,
        'type': type,
      };

      if (type == 'company') {
        registerData.addAll({
          'bank_name': bankName ?? '',
          'bank_account_number': bankAccountNumber ?? '',
          'authorized_person_name': authorizedPersonName ?? '',
          'authorized_person_title': authorizedPersonTitle ?? '',
        });
      } else if (type == 'provider') {
        registerData.addAll({
          'specialization': specialization ?? 'other',
        });
      }

      final response = await _apiClient.post(
        ApiEndpoints.register,
        data: registerData,
      );

      _throwIfRequestFailed(response, fallbackMessage: 'Register failed');
      return _ensureMap(response.data,
          fallbackMessage: 'Invalid register response');
    } catch (e) {
      if (e is DioException) {}
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getProfile() async {
    final response = await _apiClient.get(ApiEndpoints.profile);
    _throwIfRequestFailed(response, fallbackMessage: 'Get profile failed');
    return _ensureMap(response.data,
        fallbackMessage: 'Invalid profile response');
  }

  Future<void> logout() async {
    final response = await _apiClient.post(ApiEndpoints.logout);
    _throwIfRequestFailed(response, fallbackMessage: 'Logout failed');
  }

  Future<Map<String, dynamic>> forgotPassword({required String email}) async {
    final response = await _apiClient.post(
      '/api/password/forget',
      data: {'email': email},
    );
    _throwIfRequestFailed(response, fallbackMessage: 'Forgot password failed');
    return _ensureMap(response.data,
        fallbackMessage: 'Invalid forgot password response');
  }

  Future<Map<String, dynamic>> verifyResetCode({
    required String email,
    required String code,
  }) async {
    final response = await _apiClient.post(
      '/api/password/verify',
      data: {
        'email': email,
        'code': code,
      },
    );
    _throwIfRequestFailed(response,
        fallbackMessage: 'Verify reset code failed');
    return _ensureMap(response.data,
        fallbackMessage: 'Invalid verify reset code response');
  }

  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String token,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await _apiClient.post(
      '/api/password/reset',
      data: {
        'email': email,
        'token': token,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );
    _throwIfRequestFailed(response, fallbackMessage: 'Reset password failed');
    return _ensureMap(response.data,
        fallbackMessage: 'Invalid reset password response');
  }

  Future<Map<String, dynamic>> resendResetCode({required String email}) async {
    final response = await _apiClient.post(
      '/api/password/resend',
      data: {'email': email},
    );
    _throwIfRequestFailed(response, fallbackMessage: 'Resend code failed');
    return _ensureMap(response.data,
        fallbackMessage: 'Invalid resend code response');
  }

  void _throwIfRequestFailed(Response response,
      {required String fallbackMessage}) {
    final statusCode = response.statusCode ?? 0;
    if (statusCode >= 200 && statusCode < 300) return;

    final serverMessage = _extractServerMessage(response.data);
    throw DioException(
      requestOptions: response.requestOptions,
      response: response,
      type: DioExceptionType.badResponse,
      message: serverMessage ?? fallbackMessage,
      error: response.data,
    );
  }

  Map<String, dynamic> _ensureMap(dynamic data,
      {required String fallbackMessage}) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    throw FormatException(fallbackMessage);
  }

  String? _extractServerMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      final directMessage = data['message']?.toString().trim();
      if (directMessage != null && directMessage.isNotEmpty) {
        return directMessage;
      }

      final errors = data['errors'];
      if (errors is Map) {
        for (final value in errors.values) {
          if (value is List && value.isNotEmpty) {
            final first = value.first.toString().trim();
            if (first.isNotEmpty) return first;
          }
          if (value != null) {
            final asText = value.toString().trim();
            if (asText.isNotEmpty) return asText;
          }
        }
      }
    }

    if (data is String && data.trim().isNotEmpty) return data.trim();
    return null;
  }
}
