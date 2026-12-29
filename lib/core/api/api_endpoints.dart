import '../constants/app_constants.dart';

class ApiEndpoints {
  // ✅ Base URL من AppConstants
  static String get baseUrl => AppConstants.baseUrl;
  static String get apiVersion => AppConstants.apiVersion;

  // ✅ دالة مساعدة لبناء URLs
  static String _buildUrl(String path) {
    // إذا كان المسار يبدأ بـ /api نتركه كما هو
    if (path.startsWith('/api')) {
      return '$baseUrl$path';
    }
    // إذا كان المسار يبدأ بـ / نضيف api قبله
    else if (path.startsWith('/')) {
      return '$baseUrl$apiVersion$path';
    }
    // وإلا نضيف /api في البداية
    else {
      return '$baseUrl$apiVersion/$path';
    }
  }

  // ==================== Authentication ====================
  static String get login => _buildUrl('/login');
  static String get register => _buildUrl('/register');
  static String get logout => _buildUrl('/logout');
  static String get profile => _buildUrl('/profile');

  // ==================== Categories ====================
  static String get categories => _buildUrl('/categories');
  static String categoryDetails(int id) => _buildUrl('/categories/$id');

  // ==================== Tenders ====================
  static String get tenders => _buildUrl('/tenders');
  static String tenderDetails(int id) => _buildUrl('/tenders/$id');
  static String get myTenders => _buildUrl('/my-tenders');
  static String tenderAttachments(int id) =>
      _buildUrl('/tenders/$id/attachments');
  static String closeTender(int id) => _buildUrl('/tenders/$id/close');
  static String tenderHistory(int id) => _buildUrl('/tenders/$id/history');
  static String tenderBids(int tenderId) =>
      _buildUrl('/tenders/$tenderId/bids');
  static String tenderBidsCount(int tenderId) =>
      _buildUrl('/tenders/$tenderId/bids-count');

  // ==================== Bids ====================
  static String submitBid(int tenderId) => _buildUrl('/tenders/$tenderId/bids');
  static String get providerBids => _buildUrl('/provider/bids');
  static String get bids => _buildUrl('/bids');
  static String bidDetails(int id) => _buildUrl('/bids/$id');
  static String selectBid(int tenderId, int bidId) =>
      _buildUrl('/tenders/$tenderId/select-bid/$bidId');
  static String getProviderBidForTender(int tenderId, int userId) =>
      _buildUrl('/tenders/$tenderId/provider-bid/$userId');
  static String deleteBid(int bidId) => _buildUrl('/bids/$bidId');

  // ==================== Financial ====================
  static String uploadPaymentProof(int tenderId) =>
      _buildUrl('/tenders/$tenderId/upload-proof');
  static String get myPayments => _buildUrl('/my-payments');
  static String get myInvoices => _buildUrl('/my-invoices');
  static String invoiceDetails(int id) => _buildUrl('/invoices/$id');
  static String downloadReceipt(int transactionId) =>
      _buildUrl('/transactions/$transactionId/receipt');
  static String get financialTransactions =>
      _buildUrl('/financial-transactions');

  // ==================== Documents ====================
  static String get uploadDocument => _buildUrl('/profile/documents');
  static String get getDocuments => _buildUrl('/profile/documents');
  static String deleteDocument(int documentId) =>
      _buildUrl('/profile/documents/$documentId');
  static String get requestCertification =>
      _buildUrl('/provider/certify-request');
  static String downloadDocument(int documentId) =>
      _buildUrl('/profile/documents/$documentId/download');
  static String getDocumentInfo(int documentId) =>
      _buildUrl('/profile/documents/$documentId');
  static String getDocumentViewUrl(String filePath) =>
      '$baseUrl/storage/$filePath';
  static String downloadUserDocument(int documentId) =>
      _buildUrl('/profile/documents/$documentId/download');
  static String viewDocument(int documentId) =>
      _buildUrl('/documents/$documentId/view');

  // ==================== Notifications ====================
  static const String myNotifications = '/api/notifications/my';
  static const String notificationStats = '/api/notifications/stats';
  static String markNotificationAsRead(int id) =>
      _buildUrl('/notifications/$id/read');
  static const String markAllAsRead = '/api/notifications/read-all';
  static const String userDocuments = '/api/profile/documents';
  static const String sendBidSubmittedNotification =
      '/api/notifications/send-bid-submitted';
  static const String sendBidWonNotification =
      '/api/notifications/send-bid-won';
  static const String createNotification = '/api/notifications/create';
  static String deleteNotification(int id) =>
      _buildUrl('/notifications/$id'); // حذف إشعار واحد
  // static const String clearAllNotifications = '/api/notifications/clear-all'; // حذف الكل
  static String get clearAllNotifications =>
      _buildUrl('/notifications/clear-all'); // صح

  // ==================== Admin ====================
  // Dashboard & Stats
  static String get adminDashboard => _buildUrl('/admin/dashboard');
  static String get adminStats => _buildUrl('/admin/stats');
  static String get adminFinancialOverview =>
      _buildUrl('/admin/financial-overview');
  static String get adminCommissionStats =>
      _buildUrl('/admin/commission-stats');
  static String get adminComprehensiveReport =>
      _buildUrl('/admin/comprehensive-report');

  // User Management
  static String get adminUsers => _buildUrl('/admin/users');
  static String adminUserDetails(int userId) =>
      _buildUrl('/admin/users/$userId');
  static String adminVerifyUser(int userId) =>
      _buildUrl('/admin/users/$userId/verify');
  static String adminBlockUser(int userId) =>
      _buildUrl('/admin/users/$userId/block');
  static String adminUpdateCompany(int companyId) =>
      _buildUrl('/admin/companies/$companyId');
  static String adminUpdateCompanyStatus(int companyId) =>
      _buildUrl('/admin/companies/$companyId/status');

  // Provider Management
  static String get adminPendingProviders =>
      _buildUrl('/admin/providers/pending');
  static String get adminCertifiedProviders =>
      _buildUrl('/admin/providers/certified');
  static String adminShowProvider(int providerId) =>
      _buildUrl('/admin/providers/$providerId');
  static String adminProviderDocuments(int providerId) =>
      _buildUrl('/admin/providers/$providerId/documents');
  static String adminApproveProvider(int providerId) =>
      _buildUrl('/admin/providers/$providerId/approve');
  static String adminCertifyProvider(int providerId) =>
      _buildUrl('/admin/providers/$providerId/certify');
  static String adminCertifyProviderWithReason(int providerId) =>
      _buildUrl('/admin/providers/$providerId/certify-with-reason');
  static String adminRejectProvider(int providerId) =>
      _buildUrl('/admin/providers/$providerId/reject');
  static String adminUpdateProviderStatus(int providerId) =>
      _buildUrl('/admin/providers/$providerId/status');

  // Tender Management
  static String get adminTenders => _buildUrl('/admin/tenders');
  static String adminShowTender(int tenderId) =>
      _buildUrl('/admin/tenders/$tenderId');
  static String adminUpdateTenderStatus(int tenderId) =>
      _buildUrl('/admin/tenders/$tenderId/status');
  static String adminViewContract(int tenderId) =>
      _buildUrl('/admin/tenders/$tenderId/contract');

  // Financial Management
  static String get adminFinancialTransactions =>
      _buildUrl('/admin/financial-transactions');
  static String get adminPendingTransactions =>
      _buildUrl('/admin/financial-transactions/pending');
  static String get adminCompletedTransactions =>
      _buildUrl('/admin/financial-transactions/completed');
  static String adminConfirmTransaction(int transactionId) =>
      _buildUrl('/admin/financial-transactions/$transactionId/confirm');
  static String adminConfirmPayment(int transactionId) =>
      _buildUrl('/admin/confirm-payment/$transactionId');
  static String adminRejectTransaction(int transactionId) =>
      _buildUrl('/admin/financial-transactions/$transactionId/reject');
  static String adminIssuePaymentOrder(int transactionId) =>
      _buildUrl('/admin/transactions/$transactionId/issue-payment');
  static String get adminPaymentOrders => _buildUrl('/admin/payment-orders');
  static String get adminPendingPaymentOrders =>
      _buildUrl('/admin/payment-orders/pending');
  static String get adminFinancialReport =>
      _buildUrl('/admin/financial-report');
  static const String switchAccountType = '/api/switch-account-type';

  // تحويل نوع المستخدم
  static const String switchUserType = '/api/user/switch/request';
  static const String switchRequestStatus = '/api/user/switch/status';
  static const String switchUserTypeDirect = '/api/user/switch/direct';
  static const String revertUserType = '/api/user/switch/revert';
  static const String canSwitchUserType = '/api/user/switch/can-switch';

  // Reports & Analytics
  static String get adminFinancialReports =>
      _buildUrl('/admin/reports/financial');
  static String get adminTenderReports => _buildUrl('/admin/reports/tenders');
  static String get adminUserReports => _buildUrl('/admin/reports/users');
  static String get adminDailyAnalytics => _buildUrl('/admin/analytics/daily');
  static String get adminMonthlyAnalytics =>
      _buildUrl('/admin/analytics/monthly');

  // Contract Management
  static String get adminContracts => _buildUrl('/admin/contracts');
  static String adminViewContractDetails(int contractId) =>
      _buildUrl('/admin/contracts/$contractId');
  static String adminApproveContract(int contractId) =>
      _buildUrl('/admin/contracts/$contractId/approve');
  static String adminRejectContract(int contractId) =>
      _buildUrl('/admin/contracts/$contractId/reject');
  static String adminDownloadContract(int contractId) =>
      _buildUrl('/admin/contracts/$contractId/download');

  // System
  static String get adminSystemLogs => _buildUrl('/admin/system/logs');
  static String get adminNotifications => _buildUrl('/admin/notifications');

  // ========== 🆕 نظام المراسلة - مع البناء الصحيح ==========
  // 🔴 **هذه هي التعديلات المهمة**

  static String get conversations => _buildUrl('/chat/conversations');
  static String get unreadMessagesCount =>
      _buildUrl('/user/unread-messages-count');

  static String startTenderInquiry(int tenderId) =>
      _buildUrl('/chat/tenders/$tenderId/inquire');

  static String startNegotiation(int bidId) =>
      _buildUrl('/chat/bids/$bidId/negotiate');

  static String conversationMessages(int conversationId) =>
      _buildUrl('/chat/conversations/$conversationId/messages');

  static String sendMessage(int conversationId) =>
      _buildUrl('/chat/conversations/$conversationId/messages');

  static String markConversationRead(int conversationId) =>
      _buildUrl('/chat/conversations/$conversationId/mark-read');

  static String toggleMute(int conversationId) =>
      _buildUrl('/chat/conversations/$conversationId/toggle-mute');

  static String leaveConversation(int conversationId) =>
      _buildUrl('/chat/conversations/$conversationId/leave');
}
