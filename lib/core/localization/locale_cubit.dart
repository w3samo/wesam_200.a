import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleCubit extends Cubit<Locale> {
  static const String _localeKey = 'app_locale';

  LocaleCubit() : super(const Locale('ar')) {
    _loadSavedLocale();
  }

  Future<void> _loadSavedLocale() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final languageCode = prefs.getString(_localeKey) ?? 'ar';
      emit(Locale(languageCode));
    } catch (e) {
      emit(const Locale('ar'));
    }
  }

  Future<void> changeLocale(String languageCode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_localeKey, languageCode);
      emit(Locale(languageCode));
    } catch (e) {
      // Best-effort: failure is intentionally ignored here.
    }
  }

  Future<void> toggleLocale() async {
    if (state.languageCode == 'ar') {
      await changeLocale('en');
    } else {
      await changeLocale('ar');
    }
  }

  bool get isArabic => state.languageCode == 'ar';
  bool get isEnglish => state.languageCode == 'en';

  String get currentLanguageCode => state.languageCode;
  String get currentLanguageName => isArabic ? 'العربية' : 'English';
}
