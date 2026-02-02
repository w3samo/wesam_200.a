import 'package:tenders_platform/core/constants/strings.dart';

class Validators {
  static String? requiredField(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.requiredField;
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.requiredField;
    }
    
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    
    if (!emailRegex.hasMatch(value)) {
      return AppStrings.invalidEmail;
    }
    
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.requiredField;
    }
    
    if (value.length < 6) {
      return AppStrings.passwordTooShort;
    }
    
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.requiredField;
    }
    
    // Palestinian phone number pattern: 059|056|057 followed by 7 digits
    final phoneRegex = RegExp(r'^(059|056|057)\d{7}$');
    
    if (!phoneRegex.hasMatch(value)) {
      return 'رقم الهاتف غير صالح';
    }
    
    return null;
  }

  static String? numeric(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.requiredField;
    }
    
    if (double.tryParse(value) == null) {
      return 'يجب أن يكون رقم';
    }
    
    return null;
  }

  static String? positiveNumber(String? value) {
    final numericError = numeric(value);
    if (numericError != null) {
      return numericError;
    }
    
    if (double.parse(value!) <= 0) {
      return 'يجب أن يكون أكبر من صفر';
    }
    
    return null;
  }

  static String? date(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.requiredField;
    }
    
    // Check if it's a valid date format (YYYY-MM-DD)
    final dateRegex = RegExp(r'^\d{4}-\d{2}-\d{2}$');
    
    if (!dateRegex.hasMatch(value)) {
      return 'تاريخ غير صحيح (YYYY-MM-DD)';
    }
    
    try {
      DateTime.parse(value);
    } catch (e) {
      return 'تاريخ غير صحيح';
    }
    
    return null;
  }

  static String? futureDate(String? value) {
    final dateError = date(value);
    if (dateError != null) {
      return dateError;
    }
    
    final selectedDate = DateTime.parse(value!);
    final now = DateTime.now();
    
    if (selectedDate.isBefore(now)) {
      return 'يجب أن يكون تاريخ في المستقبل';
    }
    
    return null;
  }
}