// lib/app_router.dart - النسخة المحدثة مع إضافة المسارات الإدارية
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/features/admin/screens/dashboard/admin_dashboard_screen.dart';
import 'package:tenders_platform/features/auth/presentation/pages/login_page.dart';
import 'package:tenders_platform/features/auth/presentation/pages/register_page.dart';
import 'package:tenders_platform/features/dashboard/presentation/pages/company_dashboard.dart';
import 'package:tenders_platform/features/dashboard/presentation/pages/provider_dashboard.dart';
import 'package:tenders_platform/features/splash/presentation/pages/splash_page.dart';
import 'package:tenders_platform/features/bids/presentation/pages/bid_details_page.dart';
import 'package:tenders_platform/features/bids/presentation/pages/my_bids_page.dart';
import 'package:tenders_platform/features/bids/presentation/pages/submit_bid_page.dart';
import 'package:tenders_platform/features/financial/presentation/pages/provider_financial_dashboard.dart';
import 'package:tenders_platform/features/financial/presentation/pages/provider_invoices_page.dart';
import 'package:tenders_platform/features/financial/presentation/pages/provider_transactions_page.dart';
import 'package:tenders_platform/features/financial/presentation/pages/transaction_details_page.dart';
import 'package:tenders_platform/features/tenders/presentation/pages/available_tenders_page.dart';
import 'package:tenders_platform/features/tenders/presentation/pages/company_tenders_page.dart';
import 'package:tenders_platform/features/tenders/presentation/pages/create_tender_page.dart';
import 'package:tenders_platform/features/tenders/presentation/pages/tender_details_page.dart';
import 'package:tenders_platform/features/profile/presentation/pages/provider_profile_page.dart';
import 'package:tenders_platform/features/profile/presentation/pages/company_profile_page.dart';
import 'package:tenders_platform/features/notifications/presentation/pages/notifications_page.dart';

// إضافة استيرادات المسارات الإدارية


import 'features/admin/screens/financial/financial_transactions_screen.dart';
import 'features/admin/screens/providers/pending_providers_screen.dart';
import 'features/admin/screens/reports/reports_screen.dart';
import 'features/admin/screens/users/admin_users_screen.dart';
import 'features/bids/presentation/pages/tender_bids_page.dart';
import 'features/financial/presentation/pages/company_payments_page.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/',
        redirect: (context, state) => '/splash',
      ),
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),

      // ===== مسارات المورد =====
      GoRoute(
        path: '/provider/dashboard',
        builder: (context, state) => const ProviderDashboard(),
      ),
      GoRoute(
        path: '/provider/tenders',
        builder: (context, state) => const AvailableTendersPage(),
      ),
      GoRoute(
        path: '/provider/tenders/:id',
        builder: (context, state) {
          final tenderId = int.tryParse(state.pathParameters['id'] ?? '0');
          return TenderDetailsPage(tenderId: tenderId ?? 0);
        },
      ),
      GoRoute(
        path: '/provider/tenders/:id/submit-bid',
        builder: (context, state) {
          final tenderId = int.tryParse(state.pathParameters['id'] ?? '0');
          return SubmitBidPage(tenderId: tenderId ?? 0);
        },
      ),
      GoRoute(
        path: '/provider/bids',
        builder: (context, state) => const MyBidsPage(),
      ),
      GoRoute(
        path: '/provider/bids/:id',
        builder: (context, state) {
          final bidId = int.tryParse(state.pathParameters['id'] ?? '0');
          return BidDetailsPage(bidId: bidId ?? 0);
        },
      ),
      GoRoute(
        path: '/provider/profile',
        name: 'provider_profile',
        builder: (context, state) => const ProviderProfilePage(),
      ),

      // ===== مسارات المالية للمورد =====
      GoRoute(
        path: '/provider/financial',
        name: 'provider_financial',
        builder: (context, state) => const ProviderFinancialDashboard(),
      ),
      GoRoute(
        path: '/provider/financial/transactions',
        name: 'provider_transactions',
        builder: (context, state) => const ProviderTransactionsPage(),
      ),
      GoRoute(
        path: '/provider/financial/transactions/:id',
        name: 'transaction_details',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '0') ?? 0;
          return TransactionDetailsPage(transactionId: id);
        },
      ),
      GoRoute(
        path: '/provider/financial/invoices',
        name: 'provider_invoices',
        builder: (context, state) => const ProviderInvoicesPage(),
      ),

      // ===== مسارات الشركة =====
      GoRoute(
        path: '/company/dashboard',
        builder: (context, state) => const CompanyDashboard(),
      ),
      GoRoute(
        path: '/company/tenders',
        builder: (context, state) => const CompanyTendersPage(),
      ),
      GoRoute(
        path: '/company/tenders/create',
        builder: (context, state) => const CreateTenderPage(),
      ),
      GoRoute(
        path: '/company/tenders/:id',
        builder: (context, state) {
          final tenderId = int.tryParse(state.pathParameters['id'] ?? '0');
          return TenderDetailsPage(tenderId: tenderId ?? 0);
        },
      ),
      GoRoute(
        path: '/company/tenders/:id/bids',
        builder: (context, state) {
          final tenderId = int.tryParse(state.pathParameters['id'] ?? '0');
          return TenderDetailsPage(tenderId: tenderId ?? 0);
        },
      ),
      GoRoute(
        path: '/company/bids',
        builder: (context, state) => const MyBidsPage(),
      ),
      GoRoute(
        path: '/company/bids/:id',
        builder: (context, state) {
          final bidId = int.tryParse(state.pathParameters['id'] ?? '0');
          return BidDetailsPage(bidId: bidId ?? 0);
        },
      ),
      GoRoute(
        path: '/company/profile',
        builder: (context, state) => const CompanyProfilePage(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const CompanyProfilePage(),
      ),

      // ===== مسارات لوحة التحكم الإدارية =====
      GoRoute(
        path: '/admin',
        name: 'admin_dashboard',
        builder: (context, state) => const AdminDashboardScreen(),
      ),
      GoRoute(
        path: '/admin/users',
        name: 'admin_users',
        builder: (context, state) => const AdminUsersScreen(),
      ),
      GoRoute(
        path: '/admin/providers',
        name: 'admin_providers',
        builder: (context, state) => const PendingProvidersScreen(),
      ),
      GoRoute(
        path: '/admin/financial',
        name: 'admin_financial',
        builder: (context, state) => const FinancialTransactionsScreen(),
      ),
      GoRoute(
        path: '/admin/reports',
        name: 'admin_reports',
        builder: (context, state) => const ReportsScreen(),
      ),

      // ===== مسارات مشتركة =====
      GoRoute(
        path: '/notifications',
        name: 'notifications',
        builder: (context, state) => const NotificationsPage(),
      ),
      GoRoute(
        path: '/company/financial',
        builder: (context, state) => const CompanyPaymentsPage(),
      ),
      GoRoute(
        path: '/company/tenders/:tenderId/bids',
        builder: (context, state) {
          final tenderId = int.tryParse(state.pathParameters['tenderId'] ?? '0') ?? 0;
          return TenderBidsPage(tenderId: tenderId);
        },
      ),
      GoRoute(
        path: '/switch-account',
        name: 'switch_account',
        builder: (context, state) {
          // يمكنك إنشاء صفحة مخصصة للتحويل إذا أردت
          return const Scaffold(
            body: Center(child: Text('تحويل الحساب')),
          );
        },
      ),

    ],

    // إضافة error handling
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('خطأ')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            const Text(
              'الصفحة غير موجودة',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'المسار: ${state.matchedLocation}',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go('/provider/dashboard'),
              child: const Text('العودة للرئيسية'),
            ),
          ],
        ),
      ),
    ),
  );
}