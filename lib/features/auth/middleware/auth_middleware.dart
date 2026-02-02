import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/utils/storage.dart';

class AuthMiddleware {
  static Future<String?> redirect(BuildContext context, GoRouterState state) async {
    final storage = Storage();
    final userType = storage.getUserType();
    final token = await storage.getToken();
    
    // إذا لم يكن مسجل دخول
    if (token == null) {
      // إذا كان يحاول الوصول لصفحات محمية
      if (state.matchedLocation.startsWith('/company') || 
          state.matchedLocation.startsWith('/provider') ||
          state.matchedLocation.startsWith('/profile')) {
        return '/login';
      }
      return null;
    }
    
    // إذا كان مسجل دخول
    if (token != null) {
      // إذا كان يحاول الوصول لصفحات تسجيل/دخول
      if (state.matchedLocation == '/login' || state.matchedLocation == '/register') {
        // توجيه حسب نوع المستخدم
        if (userType == 'company') return '/company/dashboard';
        if (userType == 'provider') return '/provider/dashboard';
        return '/login';
      }
      
      // التحقق من صلاحيات الصفحة
      if (state.matchedLocation.startsWith('/company/') && userType != 'company') {
        return '/provider/dashboard';
      }
      
      if (state.matchedLocation.startsWith('/provider/') && userType != 'provider') {
        return '/company/dashboard';
      }
    }
    
    return null;
  }
}