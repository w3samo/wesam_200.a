import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/utils/storage.dart';

/// Route guard: protected areas require a stored token, and each role
/// is kept inside its own area. Public routes (splash/landing, login,
/// register, password reset) stay reachable without a session.
class AuthMiddleware {
  static const _publicPaths = {
    '/',
    '/splash',
    '/login',
    '/register',
    '/forgot-password',
    '/verify-reset-code',
    '/reset-password',
  };

  static Future<String?> redirect(
    BuildContext context,
    GoRouterState state,
  ) async {
    final location = state.matchedLocation;
    final storage = Storage();
    final token = await storage.getToken();
    final userType = await storage.getUserType();
    final loggedIn = token != null && token.isNotEmpty;

    if (!loggedIn) {
      return _publicPaths.contains(location) ? null : '/login';
    }

    final home = switch (userType) {
      'company' => '/company/dashboard',
      'provider' => '/provider/dashboard',
      'admin' => '/admin',
      _ => '/login',
    };

    if (location == '/login' || location == '/register') return home;
    if (location.startsWith('/company') && userType != 'company') return home;
    if (location.startsWith('/provider') && userType != 'provider') {
      return home;
    }
    if (location.startsWith('/admin') && userType != 'admin') return home;
    return null;
  }
}
