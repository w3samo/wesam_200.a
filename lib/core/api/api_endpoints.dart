import '../constants/app_constants.dart';

class ApiEndpoints {
  // Base URL
  static String get baseUrl => AppConstants.baseUrl;

  // ==================== Authentication ====================
  static String get login => '/api/login';
  static String get register => '/api/register';
  static String get logout => '/api/logout';
  static String get profile => '/api/profile';

  // ==================== Categories ====================
  static String get categories => '/api/categories';
  static String categoryDetails(int id) => '/api/categories/$id';

  // ==================== Tenders ====================
  static String get tenders => '/api/tenders';
  static String tenderDetails(int id) => '/api/tenders/$id';
  static String get myTenders => '/api/my-tenders';
  static String tenderAttachments(int id) => '/api/tenders/$id/attachments';
  static String closeTender(int id) => '/api/tenders/$id/close';
  static String tenderHistory(int id) => '/api/tenders/$id/history';
  static String tenderBids(int tenderId) => '/api/tenders/$tenderId/bids';
  static String tenderBidsCount(int tenderId) => '/api/tenders/$tenderId/bids-count';

  // ==================== Bids ====================
  static String submitBid(int tenderId) => '/api/tenders/$tenderId/bids';
  static String get providerBids => '/api/provider/bids';
  static String get bids => '/api/bids';
  static String bidDetails(int id) => '/api/bids/$id';
  static String selectBid(int tenderId, int bidId) => '/api/tenders/$tenderId/select-bid/$bidId';

  // ==================== Financial ====================
  static String uploadPaymentProof(int tenderId) => '/api/tenders/$tenderId/upload-proof';
  static String get myPayments => '/api/my-payments';
  static String get myInvoices => '/api/my-invoices';
  static String invoiceDetails(int id) => '/api/invoices/$id';
  static String downloadReceipt(int transactionId) => '/api/transactions/$transactionId/receipt';
  static String get financialTransactions => '/api/financial-transactions';

  // ==================== Documents ====================
  static String get uploadDocument => '/api/profile/documents';
  static String get getDocuments => '/api/profile/documents';
  static String downloadDocument(int documentId) => '/api/profile/documents/$documentId/download';
  static String deleteDocument(int documentId) => '/api/profile/documents/$documentId';
  static String get requestCertification => '/api/provider/certify-request';

  // ==================== Notifications ====================
  static const String myNotifications = '/notifications/my';
  static const String notificationStats = '/notifications/stats';
  static String markNotificationAsRead(int id) => '/notifications/$id/read';
  static const String markAllAsRead = '/notifications/read-all';

  // ==================== Admin ====================
  // Dashboard & Stats
  static String get adminDashboard => '/api/admin/dashboard';
  static String get adminStats => '/api/admin/stats';
  static String get adminFinancialOverview => '/api/admin/financial-overview';
  static String get adminCommissionStats => '/api/admin/commission-stats';
  static String get adminComprehensiveReport => '/api/admin/comprehensive-report';

  // User Management
  static String get adminUsers => '/api/admin/users';
  static String adminUserDetails(int userId) => '/api/admin/users/$userId';
  static String adminVerifyUser(int userId) => '/api/admin/users/$userId/verify';
  static String adminBlockUser(int userId) => '/api/admin/users/$userId/block';
  static String adminUpdateCompany(int companyId) => '/api/admin/companies/$companyId';
  static String adminUpdateCompanyStatus(int companyId) => '/api/admin/companies/$companyId/status';

  // Provider Management
  static String get adminPendingProviders => '/api/admin/providers/pending';
  static String get adminCertifiedProviders => '/api/admin/providers/certified';
  static String adminShowProvider(int providerId) => '/api/admin/providers/$providerId';
  static String adminProviderDocuments(int providerId) => '/api/admin/providers/$providerId/documents';
  static String adminApproveProvider(int providerId) => '/api/admin/providers/$providerId/approve';
  static String adminCertifyProvider(int providerId) => '/api/admin/providers/$providerId/certify';
  static String adminCertifyProviderWithReason(int providerId) => '/api/admin/providers/$providerId/certify-with-reason';
  static String adminRejectProvider(int providerId) => '/api/admin/providers/$providerId/reject';
  static String adminUpdateProviderStatus(int providerId) => '/api/admin/providers/$providerId/status';

  // Tender Management
  static String get adminTenders => '/api/admin/tenders';
  static String adminShowTender(int tenderId) => '/api/admin/tenders/$tenderId';
  static String adminUpdateTenderStatus(int tenderId) => '/api/admin/tenders/$tenderId/status';
  static String adminViewContract(int tenderId) => '/api/admin/tenders/$tenderId/contract';

  // Financial Management
  static String get adminFinancialTransactions => '/api/admin/financial-transactions';
  static String get adminPendingTransactions => '/api/admin/financial-transactions/pending';
  static String get adminCompletedTransactions => '/api/admin/financial-transactions/completed';
  static String adminConfirmTransaction(int transactionId) => '/api/admin/financial-transactions/$transactionId/confirm';
  static String adminConfirmPayment(int transactionId) => '/api/admin/confirm-payment/$transactionId';
  static String adminRejectTransaction(int transactionId) => '/api/admin/financial-transactions/$transactionId/reject';
  static String adminIssuePaymentOrder(int transactionId) => '/api/admin/transactions/$transactionId/issue-payment';
  static String get adminPaymentOrders => '/api/admin/payment-orders';
  static String get adminPendingPaymentOrders => '/api/admin/payment-orders/pending';
  static String get adminFinancialReport => '/api/admin/financial-report';
  static const String switchAccountType = '/api/switch-account-type';
  // تحويل نوع المستخدم
  static const String switchUserType = '/api/user/switch/request';
  static const String switchRequestStatus = '/api/user/switch/status';
  static const String switchUserTypeDirect = '/api/user/switch/direct';
  static const String revertUserType = '/api/user/switch/revert';
  static const String canSwitchUserType = '/api/user/switch/can-switch';
  // Reports & Analytics
  static String get adminFinancialReports => '/api/admin/reports/financial';
  static String get adminTenderReports => '/api/admin/reports/tenders';
  static String get adminUserReports => '/api/admin/reports/users';
  static String get adminDailyAnalytics => '/api/admin/analytics/daily';
  static String get adminMonthlyAnalytics => '/api/admin/analytics/monthly';

  // Contract Management
  static String get adminContracts => '/api/admin/contracts';
  static String adminViewContractDetails(int contractId) => '/api/admin/contracts/$contractId';
  static String adminApproveContract(int contractId) => '/api/admin/contracts/$contractId/approve';
  static String adminRejectContract(int contractId) => '/api/admin/contracts/$contractId/reject';
  static String adminDownloadContract(int contractId) => '/api/admin/contracts/$contractId/download';

  // System
  static String get adminSystemLogs => '/api/admin/system/logs';
  static String get adminNotifications => '/api/admin/notifications';
}