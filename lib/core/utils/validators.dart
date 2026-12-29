import 'package:flutter/material.dart';
import 'package:tenders_platform/core/constants/strings.dart';

class Validators {
  // التحقق من الحقل المطلوب
  static String? requiredField(String? value, BuildContext context) {
    if (value == null || value.isEmpty) {
      return AppStrings.requiredField(context);
    }
    return null;
  }

  // التحقق من البريد الإلكتروني
  static String? email(String? value, BuildContext context) {
    if (value == null || value.isEmpty) {
      return AppStrings.requiredField(context);
    }

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(value)) {
      return AppStrings.invalidEmail(context);
    }

    return null;
  }

  // التحقق من كلمة المرور
  static String? password(String? value, BuildContext context) {
    if (value == null || value.isEmpty) {
      return AppStrings.requiredField(context);
    }

    if (value.length < 6) {
      return AppStrings.passwordTooShort(context);
    }

    return null;
  }

  // التحقق من تأكيد كلمة المرور
  static String? confirmPassword(
    String? password,
    String? confirmPassword,
    BuildContext context,
  ) {
    if (confirmPassword == null || confirmPassword.isEmpty) {
      return AppStrings.requiredField(context);
    }

    if (password != confirmPassword) {
      return AppStrings.passwordsNotMatch(context);
    }

    return null;
  }

  // التحقق من رقم الهاتف
  static String? phone(String? value, BuildContext context) {
    if (value == null || value.isEmpty) {
      return AppStrings.requiredField(context);
    }

    // Palestinian phone number pattern: 059|056|057 followed by 7 digits
    final phoneRegex = RegExp(r'^(059|056|057)\d{7}$');

    if (!phoneRegex.hasMatch(value)) {
      return AppStrings.invalidPhone(context);
    }

    return null;
  }

  // التحقق من الرقم
  static String? numeric(String? value, BuildContext context) {
    if (value == null || value.isEmpty) {
      return AppStrings.requiredField(context);
    }

    if (double.tryParse(value) == null) {
      return 'يجب أن يكون رقم'; // مؤقتاً، لو حاب نضيفها للترجمة
    }

    return null;
  }

  // التحقق من الرقم الموجب
  static String? positiveNumber(String? value, BuildContext context) {
    final numericError = numeric(value, context);
    if (numericError != null) {
      return numericError;
    }

    if (double.parse(value!) <= 0) {
      return 'يجب أن يكون أكبر من صفر'; // مؤقتاً
    }

    return null;
  }

  // التحقق من التاريخ
  static String? date(String? value, BuildContext context) {
    if (value == null || value.isEmpty) {
      return AppStrings.requiredField(context);
    }

    // Check if it's a valid date format (YYYY-MM-DD)
    final dateRegex = RegExp(r'^\d{4}-\d{2}-\d{2}$');

    if (!dateRegex.hasMatch(value)) {
      return 'تاريخ غير صحيح (YYYY-MM-DD)'; // مؤقتاً
    }

    try {
      DateTime.parse(value);
    } catch (e) {
      return 'تاريخ غير صحيح'; // مؤقتاً
    }

    return null;
  }

  // التحقق من التاريخ في المستقبل
  static String? futureDate(String? value, BuildContext context) {
    final dateError = date(value, context);
    if (dateError != null) {
      return dateError;
    }

    final selectedDate = DateTime.parse(value!);
    final now = DateTime.now();

    if (selectedDate.isBefore(now)) {
      return 'يجب أن يكون تاريخ في المستقبل'; // مؤقتاً
    }

    return null;
  }
}
