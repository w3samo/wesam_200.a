import 'package:flutter/material.dart';
import 'package:tenders_platform/core/localization/app_localizations.dart';

class AppStrings {
  // ط¯ط§ظ„ط© ظ…ط³ط§ط¹ط¯ط© ظ„ظ„ط­طµظˆظ„ ط¹ظ„ظ‰ ط§ظ„طھط±ط¬ظ…ط©
  static String translate(BuildContext context, String key,
      {List<String>? args}) {
    final localizations = AppLocalizations.of(context);
    if (localizations != null) {
      return localizations.translate(key, args: args);
    }
    return key;
  }

  // ===== App =====
  static String get appName => 'BridgHub'; // ط§ط³ظ… ط§ظ„طھط·ط¨ظٹظ‚ ط«ط§ط¨طھ

  // ===== Auth =====
  static String login(BuildContext context) => translate(context, 'auth.login');
  static String register(BuildContext context) =>
      translate(context, 'auth.register');
  static String email(BuildContext context) => translate(context, 'auth.email');
  static String password(BuildContext context) =>
      translate(context, 'auth.password');
  static String confirmPassword(BuildContext context) =>
      translate(context, 'auth.confirmPassword');
  static String forgotPassword(BuildContext context) =>
      translate(context, 'auth.forgotPassword');
  static String dontHaveAccount(BuildContext context) =>
      translate(context, 'auth.dontHaveAccount');
  static String alreadyHaveAccount(BuildContext context) =>
      translate(context, 'auth.alreadyHaveAccount');
  static String loginSuccess(BuildContext context) =>
      translate(context, 'auth.loginSuccess');
  static String registerSuccess(BuildContext context) =>
      translate(context, 'auth.registerSuccess');
  static String logout(BuildContext context) =>
      translate(context, 'auth.logout');
  static String logoutConfirm(BuildContext context) =>
      translate(context, 'auth.logoutConfirm');

  // ===== User Types =====
  static String company(BuildContext context) =>
      translate(context, 'userTypes.company');
  static String provider(BuildContext context) =>
      translate(context, 'userTypes.provider');
  static String admin(BuildContext context) =>
      translate(context, 'userTypes.admin');
  static String selectUserType(BuildContext context) =>
      translate(context, 'userTypes.selectUserType');
  static String switchAccount(BuildContext context) =>
      translate(context, 'userTypes.switchAccount');

  // ===== Validation =====
  static String requiredField(BuildContext context) =>
      translate(context, 'validation.requiredField');
  static String invalidEmail(BuildContext context) =>
      translate(context, 'validation.invalidEmail');
  static String invalidPhone(BuildContext context) =>
      translate(context, 'validation.invalidPhone');
  static String passwordTooShort(BuildContext context) =>
      translate(context, 'validation.passwordTooShort');
  static String passwordsNotMatch(BuildContext context) =>
      translate(context, 'validation.passwordsNotMatch');

  // ===== Errors =====
  static String networkError(BuildContext context) =>
      translate(context, 'errors.networkError');
  static String serverError(BuildContext context) =>
      translate(context, 'errors.serverError');
  static String unknownError(BuildContext context) =>
      translate(context, 'errors.unknownError');
  static String unauthorized(BuildContext context) =>
      translate(context, 'errors.unauthorized');
  static String notFound(BuildContext context) =>
      translate(context, 'errors.notFound');
  static String tryAgain(BuildContext context) =>
      translate(context, 'errors.tryAgain');
  static String refresh(BuildContext context) =>
      translate(context, 'errors.refresh');
  static String errorOccurred(BuildContext context) =>
      translate(context, 'errors.errorOccurred');
  static String loadDataFailed(BuildContext context) =>
      translate(context, 'errors.loadDataFailed');
  static String retry(BuildContext context) =>
      translate(context, 'errors.retry');
  static String loadingBidsCount(BuildContext context) =>
      translate(context, 'errors.loadingBidsCount');

  // ===== Success Messages =====
  static String uploadSuccess(BuildContext context) =>
      translate(context, 'success.uploadSuccess');

  // ===== Common =====
  static String save(BuildContext context) => translate(context, 'common.save');
  static String cancel(BuildContext context) =>
      translate(context, 'common.cancel');
  static String delete(BuildContext context) =>
      translate(context, 'common.delete');
  static String edit(BuildContext context) => translate(context, 'common.edit');
  static String search(BuildContext context) =>
      translate(context, 'common.search');
  static String filter(BuildContext context) =>
      translate(context, 'common.filter');
  static String sort(BuildContext context) => translate(context, 'common.sort');
  static String back(BuildContext context) => translate(context, 'common.back');
  static String next(BuildContext context) => translate(context, 'common.next');
  static String done(BuildContext context) => translate(context, 'common.done');
  static String loading(BuildContext context) =>
      translate(context, 'common.loading');
  static String noData(BuildContext context) =>
      translate(context, 'common.noData');
  static String yes(BuildContext context) => translate(context, 'common.yes');
  static String no(BuildContext context) => translate(context, 'common.no');
  static String confirm(BuildContext context) =>
      translate(context, 'common.confirm');
  static String close(BuildContext context) =>
      translate(context, 'common.close');

  // ===== Navigation / Layout =====
  static String home(BuildContext context) =>
      translate(context, 'navigation.home');
  static String tenders(BuildContext context) =>
      translate(context, 'navigation.tenders');
  static String bids(BuildContext context) =>
      translate(context, 'navigation.bids');
  static String payments(BuildContext context) =>
      translate(context, 'navigation.payments');
  static String chat(BuildContext context) =>
      translate(context, 'navigation.chat');
  static String profile(BuildContext context) =>
      translate(context, 'navigation.profile');

  // ===== Tenders =====
  static String availableTenders(BuildContext context) =>
      translate(context, 'tenders.availableTenders');
  static String myTenders(BuildContext context) =>
      translate(context, 'tenders.myTenders');
  static String createTender(BuildContext context) =>
      translate(context, 'tenders.createTender');
  static String tenderDetails(BuildContext context) =>
      translate(context, 'tenders.tenderDetails');
  static String tenderTitle(BuildContext context) =>
      translate(context, 'tenders.tenderTitle');
  static String tenderDescription(BuildContext context) =>
      translate(context, 'tenders.tenderDescription');
  static String budget(BuildContext context) =>
      translate(context, 'tenders.budget');
  static String deadline(BuildContext context) =>
      translate(context, 'tenders.deadline');
  static String status(BuildContext context) =>
      translate(context, 'tenders.status');
  static String open(BuildContext context) =>
      translate(context, 'tenders.open');
  static String closed(BuildContext context) =>
      translate(context, 'tenders.closed');
  static String inProgress(BuildContext context) =>
      translate(context, 'tenders.inProgress');
  static String category(BuildContext context) =>
      translate(context, 'tenders.category');
  static String attachments(BuildContext context) =>
      translate(context, 'tenders.attachments');
  static String noAttachments(BuildContext context) =>
      translate(context, 'tenders.noAttachments');
  static String addAttachment(BuildContext context) =>
      translate(context, 'tenders.addAttachment');
  static String deleteAttachment(BuildContext context) =>
      translate(context, 'tenders.deleteAttachment');
  static String downloadAttachment(BuildContext context) =>
      translate(context, 'tenders.downloadAttachment');
  static String viewAttachment(BuildContext context) =>
      translate(context, 'tenders.viewAttachment');
  static String closeTender(BuildContext context) =>
      translate(context, 'tenders.closeTender');
  static String reopenTender(BuildContext context) =>
      translate(context, 'tenders.reopenTender');
  static String confirmClose(BuildContext context) =>
      translate(context, 'tenders.confirmClose');
  static String tenderClosed(BuildContext context) =>
      translate(context, 'tenders.tenderClosed');
  static String browseTenders(BuildContext context) =>
      translate(context, 'tenders.browseTenders');
  static String daysLeft(BuildContext context, int days) =>
      translate(context, 'tenders.daysLeft', args: [days.toString()]);

  // ===== Bids =====
  static String myBids(BuildContext context) =>
      translate(context, 'bids.myBids');
  static String submitBid(BuildContext context) =>
      translate(context, 'bids.submitBid');
  static String bidDetails(BuildContext context) =>
      translate(context, 'bids.bidDetails');
  static String bidAmount(BuildContext context) =>
      translate(context, 'bids.bidAmount');
  static String bidDescription(BuildContext context) =>
      translate(context, 'bids.bidDescription');
  static String bidDocuments(BuildContext context) =>
      translate(context, 'bids.bidDocuments');
  static String bidStatus(BuildContext context) =>
      translate(context, 'bids.bidStatus');
  static String pending(BuildContext context) =>
      translate(context, 'bids.pending');
  static String accepted(BuildContext context) =>
      translate(context, 'bids.accepted');
  static String rejected(BuildContext context) =>
      translate(context, 'bids.rejected');
  static String underReview(BuildContext context) =>
      translate(context, 'bids.underReview');
  static String awarded(BuildContext context) =>
      translate(context, 'bids.awarded');
  static String submitDate(BuildContext context) =>
      translate(context, 'bids.submitDate');
  static String companyName(BuildContext context) =>
      translate(context, 'bids.companyName');
  static String providerName(BuildContext context) =>
      translate(context, 'bids.providerName');
  static String selectWinner(BuildContext context) =>
      translate(context, 'bids.selectWinner');
  static String awardBid(BuildContext context) =>
      translate(context, 'bids.awardBid');
  static String confirmAward(BuildContext context) =>
      translate(context, 'bids.confirmAward');

  // ===== Financial =====
  static String financial(BuildContext context) =>
      translate(context, 'financial.financial');
  static String invoices(BuildContext context) =>
      translate(context, 'financial.invoices');
  static String transactions(BuildContext context) =>
      translate(context, 'financial.transactions');
  static String paymentProof(BuildContext context) =>
      translate(context, 'financial.paymentProof');
  static String uploadProof(BuildContext context) =>
      translate(context, 'financial.uploadProof');
  static String paymentAmount(BuildContext context) =>
      translate(context, 'financial.paymentAmount');
  static String paymentDate(BuildContext context) =>
      translate(context, 'financial.paymentDate');
  static String paymentMethod(BuildContext context) =>
      translate(context, 'financial.paymentMethod');
  static String paymentStatus(BuildContext context) =>
      translate(context, 'financial.paymentStatus');
  static String paid(BuildContext context) =>
      translate(context, 'financial.paid');
  static String unpaid(BuildContext context) =>
      translate(context, 'financial.unpaid');
  static String partiallyPaid(BuildContext context) =>
      translate(context, 'financial.partiallyPaid');
  static String refunded(BuildContext context) =>
      translate(context, 'financial.refunded');
  static String invoiceNumber(BuildContext context) =>
      translate(context, 'financial.invoiceNumber');
  static String invoiceDate(BuildContext context) =>
      translate(context, 'financial.invoiceDate');
  static String dueDate(BuildContext context) =>
      translate(context, 'financial.dueDate');
  static String totalAmount(BuildContext context) =>
      translate(context, 'financial.totalAmount');
  static String vat(BuildContext context) =>
      translate(context, 'financial.vat');
  static String subtotal(BuildContext context) =>
      translate(context, 'financial.subtotal');

  // ===== Profile =====
  static String editProfile(BuildContext context) =>
      translate(context, 'profile.editProfile');
  static String companyProfile(BuildContext context) =>
      translate(context, 'profile.companyProfile');
  static String providerProfile(BuildContext context) =>
      translate(context, 'profile.providerProfile');
  static String fullName(BuildContext context) =>
      translate(context, 'profile.fullName');
  static String phoneNumber(BuildContext context) =>
      translate(context, 'profile.phoneNumber');
  static String address(BuildContext context) =>
      translate(context, 'profile.address');
  static String website(BuildContext context) =>
      translate(context, 'profile.website');
  static String commercialRegister(BuildContext context) =>
      translate(context, 'profile.commercialRegister');
  static String taxNumber(BuildContext context) =>
      translate(context, 'profile.taxNumber');
  static String bankAccount(BuildContext context) =>
      translate(context, 'profile.bankAccount');
  static String profileImage(BuildContext context) =>
      translate(context, 'profile.profileImage');
  static String updateSuccess(BuildContext context) =>
      translate(context, 'profile.updateSuccess');
  static String changePassword(BuildContext context) =>
      translate(context, 'profile.changePassword');
  static String oldPassword(BuildContext context) =>
      translate(context, 'profile.oldPassword');
  static String newPassword(BuildContext context) =>
      translate(context, 'profile.newPassword');
  static String confirmNewPassword(BuildContext context) =>
      translate(context, 'profile.confirmNewPassword');
  static String passwordChanged(BuildContext context) =>
      translate(context, 'profile.passwordChanged');
  static String accountInfo(BuildContext context) =>
      translate(context, 'profile.accountInfo');

  // ===== Notifications =====
  static String notifications(BuildContext context) =>
      translate(context, 'notifications.notifications');
  static String markAllRead(BuildContext context) =>
      translate(context, 'notifications.markAllRead');
  static String noNotifications(BuildContext context) =>
      translate(context, 'notifications.noNotifications');
  static String newBid(BuildContext context) =>
      translate(context, 'notifications.newBid');
  static String bidAccepted(BuildContext context) =>
      translate(context, 'notifications.bidAccepted');
  static String bidRejected(BuildContext context) =>
      translate(context, 'notifications.bidRejected');
  static String paymentReceived(BuildContext context) =>
      translate(context, 'notifications.paymentReceived');
  static String newMessage(BuildContext context) =>
      translate(context, 'notifications.newMessage');

  // ===== Chat =====
  static String messages(BuildContext context) =>
      translate(context, 'chat.messages');
  static String typeMessage(BuildContext context) =>
      translate(context, 'chat.typeMessage');
  static String send(BuildContext context) => translate(context, 'chat.send');
  static String noMessages(BuildContext context) =>
      translate(context, 'chat.noMessages');
  static String startChat(BuildContext context) =>
      translate(context, 'chat.startChat');
  static String conversations(BuildContext context) =>
      translate(context, 'chat.conversations');
  static String noConversations(BuildContext context) =>
      translate(context, 'chat.noConversations');
  static String attachment(BuildContext context) =>
      translate(context, 'chat.attachment');
  static String image(BuildContext context) => translate(context, 'chat.image');
  static String document(BuildContext context) =>
      translate(context, 'chat.document');
  static String fileTooLarge(BuildContext context) =>
      translate(context, 'chat.fileTooLarge');
  static String fileTypeNotAllowed(BuildContext context) =>
      translate(context, 'chat.fileTypeNotAllowed');

  // ===== Admin =====
  static String adminDashboard(BuildContext context) =>
      translate(context, 'admin.adminDashboard');
  static String users(BuildContext context) =>
      translate(context, 'admin.users');
  static String providers(BuildContext context) =>
      translate(context, 'admin.providers');
  static String companies(BuildContext context) =>
      translate(context, 'admin.companies');
  static String statistics(BuildContext context) =>
      translate(context, 'admin.statistics');
  static String reports(BuildContext context) =>
      translate(context, 'admin.reports');
  static String settings(BuildContext context) =>
      translate(context, 'admin.settings');
  static String pendingApproval(BuildContext context) =>
      translate(context, 'admin.pendingApproval');
  static String approved(BuildContext context) =>
      translate(context, 'admin.approved');
  static String blocked(BuildContext context) =>
      translate(context, 'admin.blocked');
  static String activate(BuildContext context) =>
      translate(context, 'admin.activate');
  static String deactivate(BuildContext context) =>
      translate(context, 'admin.deactivate');
  static String deleteUser(BuildContext context) =>
      translate(context, 'admin.deleteUser');
  static String confirmDelete(BuildContext context) =>
      translate(context, 'admin.confirmDelete');

  // ===== Dashboard =====
  static String dashboard(BuildContext context) =>
      translate(context, 'dashboard.dashboard');
  static String welcomeBack(BuildContext context) =>
      translate(context, 'dashboard.welcomeBack');
  static String activeTenders(BuildContext context) =>
      translate(context, 'dashboard.activeTenders');
  static String pendingBids(BuildContext context) =>
      translate(context, 'dashboard.pendingBids');
  static String completedTenders(BuildContext context) =>
      translate(context, 'dashboard.completedTenders');
  static String totalTenders(BuildContext context) =>
      translate(context, 'dashboard.totalTenders');
  static String totalEarnings(BuildContext context) =>
      translate(context, 'dashboard.totalEarnings');
  static String wonBids(BuildContext context) =>
      translate(context, 'dashboard.wonBids');
  static String quickActions(BuildContext context) =>
      translate(context, 'dashboard.quickActions');
  static String recentActivity(BuildContext context) =>
      translate(context, 'dashboard.recentActivity');
  static String viewAll(BuildContext context) =>
      translate(context, 'dashboard.viewAll');
  static String quickStats(BuildContext context) =>
      translate(context, 'dashboard.quickStats');
  static String recentTenders(BuildContext context) =>
      translate(context, 'dashboard.recentTenders');
  static String recentBids(BuildContext context) =>
      translate(context, 'dashboard.recentBids');
  static String completed(BuildContext context) =>
      translate(context, 'dashboard.completed');
  static String totalSpent(BuildContext context) =>
      translate(context, 'dashboard.totalSpent');
  static String totalSpentShort(BuildContext context) =>
      translate(context, 'dashboard.totalSpentShort');

  // Dashboard Welcome (ط¯ظˆط§ظ„ ظ…ط®طµطµط©)
  static String welcomeBackCompany(BuildContext context, String companyName) =>
      'ظ…ط±ط­ط¨ط§ظ‹ ط¨ظƒطŒ $companyName ًں‘‹';
  static String dashboardSummary(
          BuildContext context, int activeTenders, int pendingBids) =>
      'ظ„ط¯ظٹظƒ $activeTenders ظ…ظ†ط§ظ‚طµط© ظ†ط´ط·ط© ظˆ $pendingBids ط¹ط±ط¶ طھط­طھ ط§ظ„ظ…ط±ط§ط¬ط¹ط©';
  static String completedTendersCount(BuildContext context, int count) =>
      'ط£ظƒظ…ظ„طھ $count ظ…ظ†ط§ظ‚طµط©';

  // Tender Status
  static String paymentConfirmed(BuildContext context) =>
      translate(context, 'tender.status.paymentConfirmed');
  static String paymentRejected(BuildContext context) =>
      translate(context, 'tender.status.paymentRejected');
  static String readyForExecution(BuildContext context) =>
      translate(context, 'tender.status.readyForExecution');
  static String inProgressTitle(BuildContext context) =>
      translate(context, 'tender.status.inProgressTitle');
  static String paymentConfirmedAdmin(BuildContext context) =>
      translate(context, 'tender.status.paymentConfirmedAdmin');
  static String paymentConfirmedAdminDesc(BuildContext context) =>
      translate(context, 'tender.status.paymentConfirmedAdminDesc');
  static String paymentConfirmedDesc(BuildContext context) =>
      translate(context, 'tender.status.paymentConfirmedDesc');
  static String readyForExecutionDesc(BuildContext context) =>
      translate(context, 'tender.status.readyForExecutionDesc');
  static String inProgressDesc(BuildContext context) =>
      translate(context, 'tender.status.inProgressDesc');

  // Tender Actions
  static String uploadReceipt(BuildContext context) =>
      translate(context, 'tender.actions.uploadReceipt');
  static String uploadReceiptAgain(BuildContext context) =>
      translate(context, 'tender.actions.uploadReceiptAgain');
  static String reviewingReceipt(BuildContext context) =>
      translate(context, 'tender.actions.reviewingReceipt');
  static String viewBids(BuildContext context) =>
      translate(context, 'tender.actions.viewBids');
  static String viewDetails(BuildContext context) =>
      translate(context, 'tender.actions.viewDetails');
  static String details(BuildContext context) =>
      translate(context, 'tender.actions.details');
  static String inactive(BuildContext context) =>
      translate(context, 'tender.actions.inactive');

  // Tender Info
  static String unknown(BuildContext context) =>
      translate(context, 'tender.info.unknown');
  static String unknownTender(BuildContext context) =>
      translate(context, 'tender.info.unknownTender');
  static String unknownProvider(BuildContext context) =>
      translate(context, 'tender.info.unknownProvider');
  static String daysLeftFormat(BuildContext context, int days) =>
      days == 1 ? 'ظٹظˆظ… ظˆط§ط­ط¯' : '$days ط£ظٹط§ظ…';

  // Bid Info
  static String bidsCountFormat(BuildContext context, int count) => count == 0
      ? 'ظ„ط§ طھظˆط¬ط¯ ط¹ط±ظˆط¶'
      : count == 1
          ? 'ط¹ط±ط¶ ظˆط§ط­ط¯'
          : '$count ط¹ط±ظˆط¶';
  // ===== Provider Dashboard Welcome =====
  static String welcomeBackProvider(
          BuildContext context, String providerName) =>
      'ظ…ط±ط­ط¨ط§ظ‹ ط¨ظƒطŒ $providerName ًں‘‹';
  static String providerDashboardSummary(
          BuildContext context, int availableTenders) =>
      'ظ‡ظ†ط§ظƒ $availableTenders ظ…ظ†ط§ظ‚طµط© ظ…طھط§ط­ط© ظپظٹ طھط®طµطµظƒ';
  static String wonBidsCount(BuildContext context, int count) =>
      'ظ„ظ‚ط¯ ط±ط¨ط­طھ $count ظ…ظ†ط§ظ‚طµط©';

// ===== Provider Stats =====
  static String activeBids(BuildContext context) =>
      translate(context, 'dashboard.activeBids');

// ===== Bid Actions =====
  static String submitBidNow(BuildContext context) =>
      translate(context, 'bids.submitBidNow');
  static String durationFormat(BuildContext context, int days) =>
      days == 1 ? 'ظٹظˆظ… ظˆط§ط­ط¯' : '$days ط£ظٹط§ظ…';
  static String postTenders(BuildContext context) =>
      translate(context, 'userTypes.postTenders'); // âœ… ط£ط¶ظپ ظ‡ط°ظ‡
  static String submitBids(BuildContext context) =>
      translate(context, 'userTypes.submitBids'); // âœ… ط£ط¶ظپ ظ‡ط°ظ‡
// ===== Close Tender =====
  static String rateProvider(BuildContext context) =>
      translate(context, 'tender.close.rateProvider');
  static String completionNotes(BuildContext context) =>
      translate(context, 'tender.close.completionNotes');
  static String completionNotesHint(BuildContext context) =>
      translate(context, 'tender.close.completionNotesHint');
  static String completionNotesDesc(BuildContext context) =>
      translate(context, 'tender.close.completionNotesDesc');
  static String tenderInfo(BuildContext context) =>
      translate(context, 'tender.close.tenderInfo');
  static String readyToClose(BuildContext context) =>
      translate(context, 'tender.close.readyToClose');
  static String winningProvider(BuildContext context) =>
      translate(context, 'tender.close.winningProvider');
  static String amount(BuildContext context) =>
      translate(context, 'tender.close.amount');
  static String duration(BuildContext context) =>
      translate(context, 'tender.close.duration');
  static String days(BuildContext context) =>
      translate(context, 'tender.close.days');
  static String completionNotesRequired(BuildContext context) =>
      translate(context, 'tender.close.completionNotesRequired');
  static String error(BuildContext context) =>
      translate(context, 'tender.close.error');
  static String searchTenders(BuildContext context) =>
      translate(context, 'tenders.searchTenders'); // âœ…
  static String noSearchResults(BuildContext context) =>
      translate(context, 'tenders.noSearchResults'); // âœ…
  static String noTendersAvailable(BuildContext context) =>
      translate(context, 'tenders.noTendersAvailable'); // âœ…
  static String loadMore(BuildContext context) =>
      translate(context, 'tenders.loadMore'); // âœ…
// ===== Tender Management =====
  static String confirmDeleteTender(BuildContext context) =>
      translate(context, 'tender.confirmDelete');
  static String tenderDeleted(BuildContext context) =>
      translate(context, 'tender.deleted');
  static String deleteFailed(BuildContext context) =>
      translate(context, 'tender.deleteFailed');
  static String executionStarted(BuildContext context) =>
      translate(context, 'tender.executionStarted');
  static String executionFailed(BuildContext context) =>
      translate(context, 'tender.executionFailed');
  static String noTenders(BuildContext context) =>
      translate(context, 'tender.noTenders');
  static String createFirstTender(BuildContext context) =>
      translate(context, 'tender.createFirst');
  static String manageAttachments(BuildContext context) =>
      translate(context, 'tender.manageAttachments');
  static String startExecution(BuildContext context) =>
      translate(context, 'tender.startExecution');
  static String all(BuildContext context) => translate(context, 'common.all');
  static String draft(BuildContext context) =>
      translate(context, 'tender.draft');
  static String paymentPending(BuildContext context) =>
      translate(context, 'tender.status.paymentPending');
// ===== Filter =====
  static String filterTenders(BuildContext context) =>
      translate(context, 'filter.tenders');
  static String budgetRange(BuildContext context) =>
      translate(context, 'filter.budgetRange');
  static String minBudget(BuildContext context) =>
      translate(context, 'filter.minBudget');
  static String maxBudget(BuildContext context) =>
      translate(context, 'filter.maxBudget');
  static String enterCity(BuildContext context) =>
      translate(context, 'filter.enterCity');
  static String applyFilter(BuildContext context) =>
      translate(context, 'filter.apply');
  static String filtered(BuildContext context) =>
      translate(context, 'filter.filtered');
  static String tendersCount(BuildContext context, int count) => count == 0
      ? 'ظ„ط§ طھظˆط¬ط¯ ظ…ظ†ط§ظ‚طµط§طھ'
      : count == 1
          ? 'ظ…ظ†ط§ظ‚طµط© ظˆط§ط­ط¯ط©'
          : '$count ظ…ظ†ط§ظ‚طµط§طھ ظ…طھط§ط­ط©';
  static String noOpenTenders(BuildContext context) =>
      translate(context, 'tenders.noOpen');
  // ===== Tenders =====
  static String location(BuildContext context) =>
      translate(context, 'tenders.location'); // âœ…
// ===== File Size =====
  static String bytes(BuildContext context) => translate(context, 'file.bytes');
  static String kb(BuildContext context) => translate(context, 'file.kb');
  static String mb(BuildContext context) => translate(context, 'file.mb');
  static String unknownSize(BuildContext context) =>
      translate(context, 'file.unknownSize');
  static String file(BuildContext context) => translate(context, 'file.file');
  static String compressed(BuildContext context) =>
      translate(context, 'file.compressed');

// ===== Tender Details =====
  static String formatError(BuildContext context) =>
      translate(context, 'tender.formatError');
  static String errorLoadingTender(BuildContext context) =>
      translate(context, 'tender.errorLoading');
  static String viewingFile(BuildContext context) =>
      translate(context, 'tender.viewingFile');
  static String errorViewingFile(BuildContext context) =>
      translate(context, 'tender.errorViewingFile');
  static String fileSaved(BuildContext context) =>
      translate(context, 'tender.fileSaved');
  static String tenderNotFound(BuildContext context) =>
      translate(context, 'tender.notFound');
  static String closingDate(BuildContext context) =>
      translate(context, 'tender.closingDate');
  static String description(BuildContext context) =>
      translate(context, 'tender.description');
  static String clickToView(BuildContext context) =>
      translate(context, 'tender.clickToView');
  static String loadingFile(BuildContext context) =>
      translate(context, 'tender.loadingFile');
  static String inquireAboutTender(BuildContext context) =>
      translate(context, 'tender.inquire');
// ===== Bids =====
  static String bidNotFound(BuildContext context) =>
      translate(context, 'bids.notFound');
  static String tender(BuildContext context) =>
      translate(context, 'bids.tender');
  static String financialDetails(BuildContext context) =>
      translate(context, 'bids.financialDetails');
  static String technicalProposal(BuildContext context) =>
      translate(context, 'bids.technicalProposal');
  static String notes(BuildContext context) => translate(context, 'bids.notes');
  static String financialAmount(BuildContext context) =>
      translate(context, 'bids.financialAmount');
  static String executionDuration(BuildContext context) =>
      translate(context, 'bids.executionDuration');
  static String selectAsWinner(BuildContext context) =>
      translate(context, 'bids.selectAsWinner');
  static String companyBids(BuildContext context) =>
      translate(context, 'bids.companyBids');
  static String loadingBids(BuildContext context) =>
      translate(context, 'bids.loading');
  static String searchBids(BuildContext context) =>
      translate(context, 'bids.search');
  static String noBids(BuildContext context) =>
      translate(context, 'bids.noBids');
  static String noBidsOnTenders(BuildContext context) =>
      translate(context, 'bids.noBidsOnTenders');
  static String totalBids(BuildContext context) =>
      translate(context, 'bids.total');
  static String pendingReview(BuildContext context) =>
      translate(context, 'bids.pendingReview');
  static String averagePrice(BuildContext context) =>
      translate(context, 'bids.averagePrice');
  static String allTenderBids(BuildContext context) =>
      translate(context, 'bids.allTenderBids');
  static String month(BuildContext context) => translate(context, 'time.month');
  static String day(BuildContext context) => translate(context, 'time.day');
  static String hour(BuildContext context) => translate(context, 'time.hour');
  static String now(BuildContext context) => translate(context, 'time.now');
// ===== My Bids =====
  static String noBidsFound(BuildContext context) =>
      translate(context, 'bids.noBidsFound');
// ===== Submit Bid =====
  static String bidSubmittedSuccess(BuildContext context) =>
      translate(context, 'bids.submittedSuccess');
  static String notificationSentToCompany(BuildContext context) =>
      translate(context, 'bids.notificationSent');
  static String tenderBudget(BuildContext context) =>
      translate(context, 'bids.tenderBudget');
  static String enterFinancialAmount(BuildContext context) =>
      translate(context, 'bids.enterFinancialAmount');
  static String enterValidNumber(BuildContext context) =>
      translate(context, 'bids.enterValidNumber');
  static String amountTooHigh(BuildContext context) =>
      translate(context, 'bids.amountTooHigh');
  static String enterDuration(BuildContext context) =>
      translate(context, 'bids.enterDuration');
  static String enterTechnicalProposal(BuildContext context) =>
      translate(context, 'bids.enterTechnicalProposal');
  static String technicalProposalTooShort(BuildContext context) =>
      translate(context, 'bids.technicalProposalTooShort');
  static String additionalNotes(BuildContext context) =>
      translate(context, 'bids.additionalNotes');
// ===== Tender Bids =====
  static String tenderBids(BuildContext context) =>
      translate(context, 'tender.bids.title');
  static String confirmSelectWinner(BuildContext context) =>
      translate(context, 'tender.bids.confirmSelectWinner');
  static String winnerSelected(BuildContext context) =>
      translate(context, 'tender.bids.winnerSelected');
  static String notificationSentToProvider(BuildContext context) =>
      translate(context, 'tender.bids.notificationSent');
  static String noBidsOnThisTender(BuildContext context) =>
      translate(context, 'tender.bids.noBids');
  static String bidSummary(BuildContext context) =>
      translate(context, 'tender.bids.summary');
  static String winner(BuildContext context) =>
      translate(context, 'tender.bids.winner');
  // ===== Payments =====
  static String paymentsAndRevenue(BuildContext context) =>
      translate(context, 'payments.title');
  static String testAPI(BuildContext context) =>
      translate(context, 'payments.testAPI');
  static String loadingFinancialData(BuildContext context) =>
      translate(context, 'payments.loading');
  static String pendingAmount(BuildContext context) =>
      translate(context, 'payments.pendingAmount');
  static String completedPayments(BuildContext context) =>
      translate(context, 'payments.completedPayments');
  static String paymentSummary(BuildContext context) =>
      translate(context, 'payments.summary');
  static String averageTransaction(BuildContext context) =>
      translate(context, 'payments.averageTransaction');
  static String recentTransactions(BuildContext context) =>
      translate(context, 'payments.recentTransactions');
  static String noRecentTransactions(BuildContext context) =>
      translate(context, 'payments.noRecentTransactions');
  static String searchTransactions(BuildContext context) =>
      translate(context, 'payments.searchTransactions');
  static String allTransactions(BuildContext context) =>
      translate(context, 'payments.allTransactions');
  static String completedOnly(BuildContext context) =>
      translate(context, 'payments.completedOnly');
  static String pendingOnly(BuildContext context) =>
      translate(context, 'payments.pendingOnly');
  static String transaction(BuildContext context) =>
      translate(context, 'payments.transaction');
  static String noTransactions(BuildContext context) =>
      translate(context, 'payments.noTransactions');
  static String noTransactionsYet(BuildContext context) =>
      translate(context, 'payments.noTransactionsYet');
  static String searchInvoices(BuildContext context) =>
      translate(context, 'payments.searchInvoices');
  static String allInvoices(BuildContext context) =>
      translate(context, 'payments.allInvoices');
  static String paidOnly(BuildContext context) =>
      translate(context, 'payments.paidOnly');
  static String unpaidOnly(BuildContext context) =>
      translate(context, 'payments.unpaidOnly');
  static String invoice(BuildContext context) =>
      translate(context, 'payments.invoice');
  static String noInvoices(BuildContext context) =>
      translate(context, 'payments.noInvoices');
  static String noInvoicesYet(BuildContext context) =>
      translate(context, 'payments.noInvoicesYet');
  static String issueDate(BuildContext context) =>
      translate(context, 'payments.issueDate');
  static String downloadReport(BuildContext context) =>
      translate(context, 'payments.downloadReport');
  static String requestInvoice(BuildContext context) =>
      translate(context, 'payments.requestInvoice');
  static String invoicesFetched(BuildContext context) =>
      translate(context, 'payments.invoicesFetched');
  static String myTransactions(BuildContext context) =>
      translate(context, 'payments.myTransactions');
  static String noTendersForPayment(BuildContext context) =>
      translate(context, 'payments.noTendersForPayment');
  static String selectTenderForReceipt(BuildContext context) =>
      translate(context, 'payments.selectTenderForReceipt');
  static String overview(BuildContext context) =>
      translate(context, 'payments.overview');
  static String upcoming(BuildContext context) =>
      translate(context, 'payments.upcoming');
  static String confirmed(BuildContext context) =>
      translate(context, 'payments.confirmed');
  static String processing(BuildContext context) =>
      translate(context, 'payments.processing');
  static String failed(BuildContext context) =>
      translate(context, 'payments.failed');
  static String payment(BuildContext context) =>
      translate(context, 'payments.payment');
  static String deposit(BuildContext context) =>
      translate(context, 'payments.deposit');
  static String withdrawal(BuildContext context) =>
      translate(context, 'payments.withdrawal');
  static String refund(BuildContext context) =>
      translate(context, 'payments.refund');
  static String fee(BuildContext context) => translate(context, 'payments.fee');
  static String commission(BuildContext context) =>
      translate(context, 'payments.commission');
// ===== Payment Flow =====
  static String paymentFlow(BuildContext context) =>
      translate(context, 'payment.flow.title');
  static String paymentSteps(BuildContext context) =>
      translate(context, 'payment.flow.steps');
  static String step1UploadProof(BuildContext context) =>
      translate(context, 'payment.flow.step1');
  static String step2WaitForAdmin(BuildContext context) =>
      translate(context, 'payment.flow.step2');
  static String step3CloseTender(BuildContext context) =>
      translate(context, 'payment.flow.step3');
  static String step4TransferToProvider(BuildContext context) =>
      translate(context, 'payment.flow.step4');
  static String startUploadReceipt(BuildContext context) =>
      translate(context, 'payment.flow.startUpload');
  static String viewFlowInfo(BuildContext context) =>
      translate(context, 'payment.flow.viewInfo');
  static String goBack(BuildContext context) =>
      translate(context, 'payment.flow.goBack');

// ===== Receipt Upload =====
  static String bankTransfer(BuildContext context) =>
      translate(context, 'payment.receipt.bankTransfer');
  static String errorSelectingImage(BuildContext context) =>
      translate(context, 'payment.receipt.errorSelectingImage');
  static String selectImageFirst(BuildContext context) =>
      translate(context, 'payment.receipt.selectImageFirst');
  static String receiptUploaded(BuildContext context) =>
      translate(context, 'payment.receipt.uploaded');
  static String receiptUploadFailed(BuildContext context) =>
      translate(context, 'payment.receipt.uploadFailed');
  static String errorUploading(BuildContext context) =>
      translate(context, 'payment.receipt.errorUploading');
  static String noImageSelected(BuildContext context) =>
      translate(context, 'payment.receipt.noImageSelected');
  static String errorLoadingImage(BuildContext context) =>
      translate(context, 'payment.receipt.errorLoadingImage');
  static String importantInfo(BuildContext context) =>
      translate(context, 'payment.receipt.importantInfo');
  static String receiptInfo1(BuildContext context) =>
      translate(context, 'payment.receipt.info1');
  static String receiptInfo2(BuildContext context) =>
      translate(context, 'payment.receipt.info2');
  static String receiptInfo3(BuildContext context) =>
      translate(context, 'payment.receipt.info3');
  static String receiptInfo4(BuildContext context) =>
      translate(context, 'payment.receipt.info4');
  static String bankReference(BuildContext context) =>
      translate(context, 'payment.receipt.bankReference');
  static String bankReferenceHint(BuildContext context) =>
      translate(context, 'payment.receipt.bankReferenceHint');
  static String notesHint(BuildContext context) =>
      translate(context, 'payment.receipt.notesHint');
  static String receiptImage(BuildContext context) =>
      translate(context, 'payment.receipt.image');
  static String selectClearImage(BuildContext context) =>
      translate(context, 'payment.receipt.selectClearImage');
  static String changeImage(BuildContext context) =>
      translate(context, 'payment.receipt.changeImage');
  static String uploadReceiptImage(BuildContext context) =>
      translate(context, 'payment.receipt.uploadImage');
  static String uploadedSuccessfully(BuildContext context) =>
      translate(context, 'payment.receipt.uploadedSuccessfully');
  static String sendToAdmin(BuildContext context) =>
      translate(context, 'payment.receipt.sendToAdmin');
// ===== Provider Financial =====
  static String withdrawalRequest(BuildContext context) =>
      translate(context, 'financial.provider.withdrawalRequest');
  static String availableBalance(BuildContext context) =>
      translate(context, 'financial.provider.availableBalance');
  static String requestedAmount(BuildContext context) =>
      translate(context, 'financial.provider.requestedAmount');
  static String bankAccountNumber(BuildContext context) =>
      translate(context, 'financial.provider.bankAccountNumber');
  static String withdrawalProcessTime(BuildContext context) =>
      translate(context, 'financial.provider.withdrawalProcessTime');
  static String enterValidAmount(BuildContext context) =>
      translate(context, 'financial.provider.enterValidAmount');
  static String enterBankAccount(BuildContext context) =>
      translate(context, 'financial.provider.enterBankAccount');
  static String amountExceedsBalance(BuildContext context) =>
      translate(context, 'financial.provider.amountExceedsBalance');
  static String withdrawalRequestSent(BuildContext context) =>
      translate(context, 'financial.provider.withdrawalRequestSent');
  static String withdrawalFailed(BuildContext context) =>
      translate(context, 'financial.provider.withdrawalFailed');
  static String confirmRequest(BuildContext context) =>
      translate(context, 'financial.provider.confirmRequest');
  static String totalBalance(BuildContext context) =>
      translate(context, 'financial.provider.totalBalance');
  static String completedEarnings(BuildContext context) =>
      translate(context, 'financial.provider.completedEarnings');
  static String transactionsCount(BuildContext context) =>
      translate(context, 'financial.provider.transactionsCount');
  static String withdrawals(BuildContext context) =>
      translate(context, 'financial.provider.withdrawals');
  static String commissionPaid(BuildContext context) =>
      translate(context, 'financial.provider.commissionPaid');
  static String statement(BuildContext context) =>
      translate(context, 'financial.provider.statement');
  static String comingSoon(BuildContext context) =>
      translate(context, 'financial.provider.comingSoon');
  static String transactionsWillAppearHere(BuildContext context) =>
      translate(context, 'financial.provider.transactionsWillAppearHere');
  static String tenderNumber(BuildContext context) =>
      translate(context, 'payment.receipt.tenderNumber');
// ===== Invoices =====
  static String downloadingInvoice(BuildContext context) =>
      translate(context, 'invoices.downloading');
  static String invoiceDownloaded(BuildContext context, String invoiceNumber) =>
      'طھظ… طھط­ظ…ظٹظ„ ط§ظ„ظپط§طھظˆط±ط©: $invoiceNumber';
  static String invoiceDownloadFailed(BuildContext context) =>
      translate(context, 'invoices.downloadFailed');
  static String filterInvoices(BuildContext context) =>
      translate(context, 'invoices.filter');
  static String invoiceStatus(BuildContext context) =>
      translate(context, 'invoices.status');
  static String cancelled(BuildContext context) =>
      translate(context, 'invoices.cancelled');
  static String dateRange(BuildContext context) =>
      translate(context, 'invoices.dateRange');
  static String fromDate(BuildContext context) =>
      translate(context, 'invoices.fromDate');
  static String toDate(BuildContext context) =>
      translate(context, 'invoices.toDate');
  static String reset(BuildContext context) =>
      translate(context, 'invoices.reset');
  static String loadingInvoices(BuildContext context) =>
      translate(context, 'invoices.loading');
  static String noInvoicesMatchFilter(BuildContext context) =>
      translate(context, 'invoices.noInvoicesMatchFilter');
  static String invoicesWillAppearHere(BuildContext context) =>
      translate(context, 'invoices.willAppearHere');
  static String clearFilters(BuildContext context) =>
      translate(context, 'invoices.clearFilters');
  static String totalInvoices(BuildContext context) =>
      translate(context, 'invoices.total');
  static String netAmount(BuildContext context) =>
      translate(context, 'invoices.netAmount');
  static String downloadInvoice(BuildContext context) =>
      translate(context, 'invoices.download');
// ===== Transactions =====
  static String filterTransactions(BuildContext context) =>
      translate(context, 'transactions.filter');
  static String transactionType(BuildContext context) =>
      translate(context, 'transactions.type');
  static String income(BuildContext context) =>
      translate(context, 'transactions.income');
  static String dateRangeError(BuildContext context) =>
      translate(context, 'transactions.dateRangeError');
  static String activeFilters(BuildContext context) =>
      translate(context, 'transactions.activeFilters');
  static String clearAll(BuildContext context) =>
      translate(context, 'transactions.clearAll');
  static String type(BuildContext context) =>
      translate(context, 'transactions.type');
  static String from(BuildContext context) =>
      translate(context, 'transactions.from');
  static String to(BuildContext context) =>
      translate(context, 'transactions.to');
  static String loadingTransactions(BuildContext context) =>
      translate(context, 'transactions.loading');
  static String noTransactionsMatchFilter(BuildContext context) =>
      translate(context, 'transactions.noMatchFilter');
  static String totalIncome(BuildContext context) =>
      translate(context, 'transactions.totalIncome');
  static String totalWithdrawals(BuildContext context) =>
      translate(context, 'transactions.totalWithdrawals');
  static String totalCommission(BuildContext context) =>
      translate(context, 'transactions.totalCommission');
  static String pendingCount(BuildContext context) =>
      translate(context, 'transactions.pendingCount');
// ===== Transaction Details =====
  static String paymentReceipt(BuildContext context) =>
      translate(context, 'transaction.details.paymentReceipt');
  static String transactionNumber(BuildContext context) =>
      translate(context, 'transaction.details.transactionNumber');
  static String date(BuildContext context) =>
      translate(context, 'transaction.details.date');
  static String transactionRef(BuildContext context) =>
      translate(context, 'transaction.details.transactionRef');
  static String platformFee(BuildContext context) =>
      translate(context, 'transaction.details.platformFee');
  static String sender(BuildContext context) =>
      translate(context, 'transaction.details.sender');
  static String recipient(BuildContext context) =>
      translate(context, 'transaction.details.recipient');
  static String generatedOn(BuildContext context) =>
      translate(context, 'transaction.details.generatedOn');
  static String tendersPlatform(BuildContext context) =>
      translate(context, 'transaction.details.tendersPlatform');
  static String commissionPercentage(BuildContext context) =>
      translate(context, 'transaction.details.commissionPercentage');
  static String transactionStatus(BuildContext context) =>
      translate(context, 'transaction.details.transactionStatus');
  static String additionalInfo(BuildContext context) =>
      translate(context, 'transaction.details.additionalInfo');
  static String partyInfo(BuildContext context) =>
      translate(context, 'transaction.details.partyInfo');
  static String pendingStatus(BuildContext context) =>
      translate(context, 'transaction.details.pendingStatus');
  static String pendingTransactionMessage(BuildContext context) =>
      translate(context, 'transaction.details.pendingTransactionMessage');
  static String contactSupport(BuildContext context) =>
      translate(context, 'transaction.details.contactSupport');
  static String downloadReceiptMessage(BuildContext context) =>
      translate(context, 'transaction.details.downloadReceiptMessage');
  static String fileWillBeSaved(BuildContext context) =>
      translate(context, 'transaction.details.fileWillBeSaved');
  static String customerService(BuildContext context) =>
      translate(context, 'transaction.details.customerService');
  static String chooseContactMethod(BuildContext context) =>
      translate(context, 'transaction.details.chooseContactMethod');
  static String phoneCall(BuildContext context) =>
      translate(context, 'transaction.details.phoneCall');
  static String liveChat(BuildContext context) =>
      translate(context, 'transaction.details.liveChat');
  static String available247(BuildContext context) =>
      translate(context, 'transaction.details.available247');
  static String loadingTransactionDetails(BuildContext context) =>
      translate(context, 'transaction.details.loading');
  static String cannotLoadTransactionDetails(BuildContext context) =>
      translate(context, 'transaction.details.cannotLoad');
  static String reportProblem(BuildContext context) =>
      translate(context, 'transaction.details.reportProblem');
  static String reportProblemMessage(BuildContext context) =>
      translate(context, 'transaction.details.reportProblemMessage');
  static String later(BuildContext context) =>
      translate(context, 'transaction.details.later');
  static String sendReport(BuildContext context) =>
      translate(context, 'transaction.details.sendReport');
  static String reportSent(BuildContext context) =>
      translate(context, 'transaction.details.reportSent');
  static String downloadingReceipt(BuildContext context) =>
      translate(context, 'transaction.details.downloadingReceipt');
  static String receiptOpened(BuildContext context) =>
      translate(context, 'transaction.details.receiptOpened');
  static String cannotOpenFile(BuildContext context) =>
      translate(context, 'transaction.details.cannotOpenFile');
  static String cannotShareFile(BuildContext context) =>
      translate(context, 'transaction.details.cannotShareFile');
  static String errorLoadingReceipt(BuildContext context) =>
      translate(context, 'transaction.details.errorLoadingReceipt');
  static String cannotLoadReceipt(BuildContext context) =>
      translate(context, 'transaction.details.cannotLoadReceipt');
  static String youCan(BuildContext context) =>
      translate(context, 'transaction.details.youCan');
  static String copyReceiptDetails(BuildContext context) =>
      translate(context, 'transaction.details.copyReceiptDetails');
  static String copyDetails(BuildContext context) =>
      translate(context, 'transaction.details.copyDetails');
  static String ok(BuildContext context) =>
      translate(context, 'transaction.details.ok');
  static String receiptDetailsCopied(BuildContext context) =>
      translate(context, 'transaction.details.receiptDetailsCopied');
  static String eWallet(BuildContext context) =>
      translate(context, 'transaction.details.eWallet');
  static String cash(BuildContext context) =>
      translate(context, 'transaction.details.cash');
  static String creditCard(BuildContext context) =>
      translate(context, 'transaction.details.creditCard');
  static String downloadReceipt(BuildContext context) =>
      translate(context, 'transaction.details.downloadReceipt');
  static String copyTransactionInfo(BuildContext context) =>
      translate(context, 'transaction.details.copyTransactionInfo');
  static String transactionDetails(BuildContext context) =>
      translate(context, 'transaction.details.title');
// ===== Company Profile =====
  static String noTokenWarning(BuildContext context) =>
      translate(context, 'profile.company.noTokenWarning');
  static String companyStats(BuildContext context) =>
      translate(context, 'profile.company.stats');
  static String totalBudget(BuildContext context) =>
      translate(context, 'profile.company.totalBudget');
  static String averageBids(BuildContext context) =>
      translate(context, 'profile.company.averageBids');
  static String usingLocalData(BuildContext context) =>
      translate(context, 'profile.company.usingLocalData');
  static String profileUpdated(BuildContext context) =>
      translate(context, 'profile.company.profileUpdated');
  static String phoneAlreadyUsed(BuildContext context) =>
      translate(context, 'profile.company.phoneAlreadyUsed');
  static String nameRequired(BuildContext context) =>
      translate(context, 'profile.company.nameRequired');
  static String phoneRequired(BuildContext context) =>
      translate(context, 'profile.company.phoneRequired');
  static String companyNameRequired(BuildContext context) =>
      translate(context, 'profile.company.companyNameRequired');
  static String bankAccountRequired(BuildContext context) =>
      translate(context, 'profile.company.bankAccountRequired');
  static String logoutSuccess(BuildContext context) =>
      translate(context, 'profile.company.logoutSuccess');
  static String currentPassword(BuildContext context) =>
      translate(context, 'profile.company.currentPassword');
  static String passwordChangeRequested(BuildContext context) =>
      translate(context, 'profile.company.passwordChangeRequested');
  static String change(BuildContext context) =>
      translate(context, 'profile.company.change');
  static String notAvailable(BuildContext context) =>
      translate(context, 'profile.company.notAvailable');
  static String editCompanyProfile(BuildContext context) =>
      translate(context, 'profile.company.edit');
  static String localData(BuildContext context) =>
      translate(context, 'profile.company.localData');
  static String managerName(BuildContext context) =>
      translate(context, 'profile.company.managerName');
  static String phoneExample(BuildContext context) =>
      translate(context, 'profile.company.phoneExample');
  static String currentPhone(BuildContext context) =>
      translate(context, 'profile.company.currentPhone');
  static String notSpecified(BuildContext context) =>
      translate(context, 'profile.company.notSpecified');
  static String bankName(BuildContext context) =>
      translate(context, 'profile.company.bankName');
  static String authorizedPersonName(BuildContext context) =>
      translate(context, 'profile.company.authorizedPersonName');
  static String authorizedPersonTitle(BuildContext context) =>
      translate(context, 'profile.company.authorizedPersonTitle');
  static String saveChanges(BuildContext context) =>
      translate(context, 'profile.company.saveChanges');
// ===== Provider Profile =====
  static String idCard(BuildContext context) =>
      translate(context, 'profile.provider.idCard');
  static String tradeLicense(BuildContext context) =>
      translate(context, 'profile.provider.tradeLicense');
  static String taxCard(BuildContext context) =>
      translate(context, 'profile.provider.taxCard');
  static String otherDocument(BuildContext context) =>
      translate(context, 'profile.provider.otherDocument');
  static String selectDocumentType(BuildContext context) =>
      translate(context, 'profile.provider.selectDocumentType');
  static String cannotReadFile(BuildContext context) =>
      translate(context, 'profile.provider.cannotReadFile');
  static String uploadingFile(BuildContext context) =>
      translate(context, 'profile.provider.uploadingFile');
  static String documentUploaded(BuildContext context) =>
      translate(context, 'profile.provider.documentUploaded');
  static String documentUploadFailed(BuildContext context) =>
      translate(context, 'profile.provider.documentUploadFailed');
  static String fileReadError(BuildContext context) =>
      translate(context, 'profile.provider.fileReadError');
  static String timeoutError(BuildContext context) =>
      translate(context, 'profile.provider.timeoutError');
  static String connectionError(BuildContext context) =>
      translate(context, 'profile.provider.connectionError');
  static String uploadFailed(BuildContext context) =>
      translate(context, 'profile.provider.uploadFailed');
  static String profileLoadFailed(BuildContext context) =>
      translate(context, 'profile.provider.profileLoadFailed');
  static String profileUpdateFailed(BuildContext context) =>
      translate(context, 'profile.provider.profileUpdateFailed');
  static String documentsRequired(BuildContext context) =>
      translate(context, 'profile.provider.documentsRequired');
  static String requestCertification(BuildContext context) =>
      translate(context, 'profile.provider.requestCertification');
  static String confirmCertificationRequest(BuildContext context) =>
      translate(context, 'profile.provider.confirmCertificationRequest');
  static String uploadedDocuments(BuildContext context) =>
      translate(context, 'profile.provider.uploadedDocuments');
  static String documents(BuildContext context) =>
      translate(context, 'profile.provider.documents');
  static String sendRequest(BuildContext context) =>
      translate(context, 'profile.provider.sendRequest');
  static String certificationRequestSent(BuildContext context) =>
      translate(context, 'profile.provider.certificationRequestSent');
  static String requestFailed(BuildContext context) =>
      translate(context, 'profile.provider.requestFailed');
  static String deleteDocument(BuildContext context) =>
      translate(context, 'profile.provider.deleteDocument');
  static String confirmDeleteDocument(BuildContext context) =>
      translate(context, 'profile.provider.confirmDeleteDocument');
  static String documentDeleted(BuildContext context) =>
      translate(context, 'profile.provider.documentDeleted');
  static String switchFailed(BuildContext context) =>
      translate(context, 'profile.provider.switchFailed');
  static String switchRequestCancelled(BuildContext context) =>
      translate(context, 'profile.provider.switchRequestCancelled');
  static String respectedProvider(BuildContext context) =>
      translate(context, 'profile.provider.respectedProvider');
  static String certified(BuildContext context) =>
      translate(context, 'profile.provider.certified');
  static String pendingReviewProvider(BuildContext context) =>
      translate(context, 'profile.provider.pendingReview');
  static String aboutMe(BuildContext context) =>
      translate(context, 'profile.provider.aboutMe');
  static String accountStats(BuildContext context) =>
      translate(context, 'profile.provider.accountStats');
  static String refreshStats(BuildContext context) =>
      translate(context, 'profile.provider.refreshStats');
  static String loadingStats(BuildContext context) =>
      translate(context, 'profile.provider.loadingStats');
  static String noStatsAvailable(BuildContext context) =>
      translate(context, 'profile.provider.noStatsAvailable');
  static String documentsAndCertificates(BuildContext context) =>
      translate(context, 'profile.provider.documentsAndCertificates');
  static String uploadRequiredDocuments(BuildContext context) =>
      translate(context, 'profile.provider.uploadRequiredDocuments');
  static String documentType(BuildContext context) =>
      translate(context, 'profile.provider.documentType');
  static String documentNotes(BuildContext context) =>
      translate(context, 'profile.provider.documentNotes');
  static String uploading(BuildContext context) =>
      translate(context, 'profile.provider.uploading');
  static String uploadDocument(BuildContext context) =>
      translate(context, 'profile.provider.uploadDocument');
  static String certificationRequest(BuildContext context) =>
      translate(context, 'profile.provider.certificationRequest');
  static String uploadedDocumentsCount(BuildContext context) =>
      translate(context, 'profile.provider.uploadedDocumentsCount');
  static String sendCertificationRequest(BuildContext context) =>
      translate(context, 'profile.provider.sendCertificationRequest');
  static String certificationPending(BuildContext context) =>
      translate(context, 'profile.provider.certificationPending');
  static String certificationPendingMessage(BuildContext context) =>
      translate(context, 'profile.provider.certificationPendingMessage');
  static String companyNameOptional(BuildContext context) =>
      translate(context, 'profile.provider.companyNameOptional');
  static String addressOptional(BuildContext context) =>
      translate(context, 'profile.provider.addressOptional');
  static String websiteOptional(BuildContext context) =>
      translate(context, 'profile.provider.websiteOptional');
  static String aboutMeOptional(BuildContext context) =>
      translate(context, 'profile.provider.aboutMeOptional');
  static String switchAccountType(BuildContext context) =>
      translate(context, 'profile.provider.switchAccountType');
  static String switchAccountDescription(BuildContext context) =>
      translate(context, 'profile.provider.switchAccountDescription');
  static String switchRequestPending(BuildContext context) =>
      translate(context, 'profile.provider.switchRequestPending');
  static String switching(BuildContext context) =>
      translate(context, 'profile.provider.switching');
  static String switchToCompany(BuildContext context) =>
      translate(context, 'profile.provider.switchToCompany');
  static String revertToOriginal(BuildContext context) =>
      translate(context, 'profile.provider.revertToOriginal');
  // ===== Notifications =====
  static String notificationsLoadFailed(BuildContext context) =>
      translate(context, 'notifications.loadFailed');
  static String notificationMarkedRead(BuildContext context) =>
      translate(context, 'notifications.markedRead');
  static String allNotificationsRead(BuildContext context) =>
      translate(context, 'notifications.allMarkedRead');
  static String notificationDeleted(BuildContext context) =>
      translate(context, 'notifications.deleted');
  static String notificationDeleteFailed(BuildContext context) =>
      translate(context, 'notifications.deleteFailed');
  static String confirmDeleteAll(BuildContext context) =>
      translate(context, 'notifications.confirmDeleteAll');
  static String confirmDeleteAllMessage(BuildContext context) =>
      translate(context, 'notifications.confirmDeleteAllMessage');
  static String allNotificationsDeleted(BuildContext context) =>
      translate(context, 'notifications.allDeleted');
  static String deleteAllFailed(BuildContext context) =>
      translate(context, 'notifications.deleteAllFailed');
  static String refreshNotifications(BuildContext context) =>
      translate(context, 'notifications.refresh');
  static String markAllAsRead(BuildContext context) =>
      translate(context, 'notifications.markAllAsRead');
  static String deleteAll(BuildContext context) =>
      translate(context, 'notifications.deleteAll');
  static String unread(BuildContext context) =>
      translate(context, 'notifications.unread');
  static String read(BuildContext context) =>
      translate(context, 'notifications.read');
  static String total(BuildContext context) =>
      translate(context, 'notifications.total');
  static String bid(BuildContext context) =>
      translate(context, 'notifications.bid');
  static String bidWon(BuildContext context) =>
      translate(context, 'notifications.bidWon');
  static String alert(BuildContext context) =>
      translate(context, 'notifications.alert');
  static String reminder(BuildContext context) =>
      translate(context, 'notifications.reminder');
  static String promotion(BuildContext context) =>
      translate(context, 'notifications.promotion');
  static String system(BuildContext context) =>
      translate(context, 'notifications.system');
  static String general(BuildContext context) =>
      translate(context, 'notifications.general');
  static String newBids(BuildContext context) =>
      translate(context, 'notifications.newBids');
  static String alerts(BuildContext context) =>
      translate(context, 'notifications.alerts');
  static String noUnreadNotifications(BuildContext context) =>
      translate(context, 'notifications.noUnread');
  static String noReadNotifications(BuildContext context) =>
      translate(context, 'notifications.noRead');
  static String noNotificationsOfType(BuildContext context) =>
      translate(context, 'notifications.noOfType');
  static String notificationsWillAppearHere(BuildContext context) =>
      translate(context, 'notifications.willAppearHere');
  static String markAsRead(BuildContext context) =>
      translate(context, 'notifications.markAsRead');
// ===== Chat =====
  static String online(BuildContext context) =>
      translate(context, 'chat.online');
  static String muteConversation(BuildContext context) =>
      translate(context, 'chat.mute');
  static String leaveConversation(BuildContext context) =>
      translate(context, 'chat.leave');
  static String noConversationsYet(BuildContext context) =>
      translate(context, 'chat.noConversationsYet');
  static String conversation(BuildContext context) =>
      translate(context, 'chat.conversation');
  static String noMessagesYet(BuildContext context) =>
      translate(context, 'chat.noMessagesYet');
  static String daysAbbr(BuildContext context) =>
      translate(context, 'chat.daysAbbr');
  static String hoursAbbr(BuildContext context) =>
      translate(context, 'chat.hoursAbbr');
  static String minutesAbbr(BuildContext context) =>
      translate(context, 'chat.minutesAbbr');
  static String nowAbbr(BuildContext context) =>
      translate(context, 'chat.nowAbbr');
  // ===== Transaction Details =====
  static String amounts(BuildContext context) =>
      translate(context, 'transaction.details.amounts');
  static String parties(BuildContext context) =>
      translate(context, 'transaction.details.parties');

// ===== Chat =====
// ظپظٹ ظ‚ط³ظ… Common ط£ظˆ ط£ظ†ط´ط¦ ظ‚ط³ظ… ط¬ط¯ظٹط¯ ظ„ظ„ط¹ظ‚ظˆط¯ ظˆط§ظ„ط¥ط­طµط§ط¦ظٹط§طھ
  static String contracts(BuildContext context) =>
      translate(context, 'admin.contracts');
  static String contract(BuildContext context) =>
      translate(context, 'admin.contract');
  static String contractNumber(BuildContext context) =>
      translate(context, 'admin.contractNumber');
  static String noContracts(BuildContext context) =>
      translate(context, 'admin.noContracts');
  static String noContractsYet(BuildContext context) =>
      translate(context, 'admin.noContractsYet');
  static String noContractsAvailable(BuildContext context) =>
      translate(context, 'admin.noContractsAvailable');
  static String downloadContract(BuildContext context) =>
      translate(context, 'admin.downloadContract');
  static String copyText(BuildContext context) =>
      translate(context, 'admin.copyText');
  static String contractTextCopied(BuildContext context) =>
      translate(context, 'admin.contractTextCopied');
  static String contractDownloadLinkOpened(
          BuildContext context, String contractNumber) =>
      translate(context, 'admin.contractDownloadLinkOpened',
          args: [contractNumber]);
  static String downloadError(BuildContext context) =>
      translate(context, 'admin.downloadError');
  static String noDataAvailableForDownload(BuildContext context) =>
      translate(context, 'admin.noDataAvailableForDownload');
  static String openLinkManually(BuildContext context) =>
      translate(context, 'admin.openLinkManually');
  static String contractsLoadFailed(BuildContext context) =>
      translate(context, 'admin.contractsLoadFailed');

// ط£ط´ظ‡ط± ط§ظ„ط³ظ†ط©
  static String january(BuildContext context) =>
      translate(context, 'months.january');
  static String february(BuildContext context) =>
      translate(context, 'months.february');
  static String march(BuildContext context) =>
      translate(context, 'months.march');
  static String april(BuildContext context) =>
      translate(context, 'months.april');
  static String may(BuildContext context) => translate(context, 'months.may');
  static String june(BuildContext context) => translate(context, 'months.june');
  static String july(BuildContext context) => translate(context, 'months.july');
  static String august(BuildContext context) =>
      translate(context, 'months.august');
  static String september(BuildContext context) =>
      translate(context, 'months.september');
  static String october(BuildContext context) =>
      translate(context, 'months.october');
  static String november(BuildContext context) =>
      translate(context, 'months.november');
  static String december(BuildContext context) =>
      translate(context, 'months.december');
  static String currentMonth(BuildContext context) =>
      translate(context, 'months.current');

// ط¥ط­طµط§ط¦ظٹط§طھ ط§ظ„ط¹ظ…ظˆظ„ط§طھ
  static String totalPlatformCommission(BuildContext context) =>
      translate(context, 'analytics.totalPlatformCommission');
  static String providerCommission(BuildContext context) =>
      translate(context, 'analytics.providerCommission');
  static String monthlyRevenue(BuildContext context) =>
      translate(context, 'analytics.monthlyRevenue');
  static String revenue(BuildContext context) =>
      translate(context, 'analytics.revenue');
  static String noDataAvailable(BuildContext context) =>
      translate(context, 'analytics.noDataAvailable');
  static String statsLoadFailed(BuildContext context) =>
      translate(context, 'analytics.statsLoadFailed');
// ===== Admin Dashboard =====
  static String activity(BuildContext context) =>
      translate(context, 'admin.dashboard.activity');
  static String activityDetails(BuildContext context) =>
      translate(context, 'admin.dashboard.activityDetails');
  static String adminPermissions(BuildContext context) =>
      translate(context, 'admin.dashboard.adminPermissions');
  static String admins(BuildContext context) =>
      translate(context, 'admin.dashboard.admins');
  static String allDetailsDisplayed(BuildContext context) =>
      translate(context, 'admin.dashboard.allDetailsDisplayed');
  static String awardedTenders(BuildContext context) =>
      translate(context, 'admin.dashboard.awardedTenders');
  static String awardedTendersSubtitle(BuildContext context) =>
      translate(context, 'admin.dashboard.awardedTendersSubtitle');
  static String bidsPerTender(BuildContext context) =>
      translate(context, 'admin.dashboard.bidsPerTender');
  static String certifiedProviders(BuildContext context) =>
      translate(context, 'admin.dashboard.certifiedProviders');
  static String closedTenders(BuildContext context) =>
      translate(context, 'admin.dashboard.closedTenders');
  static String commissionStats(BuildContext context) =>
      translate(context, 'admin.dashboard.commissionStats');
  static String companyCommission(BuildContext context) =>
      translate(context, 'admin.dashboard.companyCommission');
  static String confirmLogout(BuildContext context) =>
      translate(context, 'admin.dashboard.confirmLogout');
  static String confirmLogoutMessage(BuildContext context) =>
      translate(context, 'admin.dashboard.confirmLogoutMessage');
  static String dataUpdated(BuildContext context) =>
      translate(context, 'admin.dashboard.dataUpdated');
  static String extraDetails(BuildContext context) =>
      translate(context, 'admin.dashboard.extraDetails');
  static String financialInfo(BuildContext context) =>
      translate(context, 'admin.dashboard.financialInfo');
  static String financialOverview(BuildContext context) =>
      translate(context, 'admin.dashboard.financialOverview');
  static String financialTransactionsSubtitle(BuildContext context) =>
      translate(context, 'admin.dashboard.financialTransactionsSubtitle');
  static String id(BuildContext context) =>
      translate(context, 'admin.dashboard.id');
  static String lastLogin(BuildContext context) =>
      translate(context, 'admin.dashboard.lastLogin');
  static String lastUpdate(BuildContext context) =>
      translate(context, 'admin.dashboard.lastUpdate');
  static String loadData(BuildContext context) =>
      translate(context, 'admin.dashboard.loadData');
  static String loadingData(BuildContext context) =>
      translate(context, 'admin.dashboard.loadingData');
  static String mainStatistics(BuildContext context) =>
      translate(context, 'admin.dashboard.mainStatistics');
  static String millionSYP(BuildContext context) =>
      translate(context, 'admin.dashboard.millionSYP');
  static String newActivity(BuildContext context) =>
      translate(context, 'admin.dashboard.newActivity');
  static String new_(BuildContext context) =>
      translate(context, 'admin.dashboard.new');
  static String noDataInSystem(BuildContext context) =>
      translate(context, 'admin.dashboard.noDataInSystem');
  static String noDetailedDescription(BuildContext context) =>
      translate(context, 'admin.dashboard.noDetailedDescription');
  static String none(BuildContext context) =>
      translate(context, 'admin.dashboard.none');
  static String openTenders(BuildContext context) =>
      translate(context, 'admin.dashboard.openTenders');
  static String openTendersSubtitle(BuildContext context) =>
      translate(context, 'admin.dashboard.openTendersSubtitle');
  static String outOfTotal(BuildContext context) =>
      translate(context, 'admin.dashboard.outOfTotal');
  static String pendingTransactions(BuildContext context) =>
      translate(context, 'admin.dashboard.pendingTransactions');
  static String phone(BuildContext context) =>
      translate(context, 'admin.dashboard.phone');
  static String platformRevenue(BuildContext context) =>
      translate(context, 'admin.dashboard.platformRevenue');
  static String reason(BuildContext context) =>
      translate(context, 'admin.dashboard.reason');
  static String recentActivities(BuildContext context) =>
      translate(context, 'admin.dashboard.recentActivities');
  static String refreshData(BuildContext context) =>
      translate(context, 'admin.dashboard.refreshData');
  static String reviewProviders(BuildContext context) =>
      translate(context, 'admin.dashboard.reviewProviders');
  static String serviceProvidersSubtitle(BuildContext context) =>
      translate(context, 'admin.dashboard.serviceProvidersSubtitle');
  static String serviceSeekers(BuildContext context) =>
      translate(context, 'admin.dashboard.serviceSeekers');
  static String serviceSeekersSubtitle(BuildContext context) =>
      translate(context, 'admin.dashboard.serviceSeekersSubtitle');
  static String tenderSuccessRate(BuildContext context) =>
      translate(context, 'admin.dashboard.tenderSuccessRate');
  static String thousandSYP(BuildContext context) =>
      translate(context, 'admin.dashboard.thousandSYP');
  static String totalBidsSubtitle(BuildContext context) =>
      translate(context, 'admin.dashboard.totalBidsSubtitle');
  static String totalTendersSubtitle(BuildContext context) =>
      translate(context, 'admin.dashboard.totalTendersSubtitle');
  static String totalTransactions(BuildContext context) =>
      translate(context, 'admin.dashboard.totalTransactions');
  static String totalUsersSubtitle(BuildContext context) =>
      translate(context, 'admin.dashboard.totalUsersSubtitle');
  static String totalValue(BuildContext context) =>
      translate(context, 'admin.dashboard.totalValue');
  static String user(BuildContext context) =>
      translate(context, 'admin.dashboard.user');
  static String welcomeAdmin(BuildContext context) =>
      translate(context, 'admin.dashboard.welcomeAdmin');

// ===== Contracts =====
  static String cannotDetermineContractNumber(BuildContext context) =>
      translate(context, 'admin.contracts.cannotDetermineContractNumber');
  static String cannotGetContractData(BuildContext context) =>
      translate(context, 'admin.contracts.cannotGetContractData');

// ===== Commission Stats =====
  static String commissionDetails(BuildContext context) =>
      translate(context, 'admin.commission.details');
  // ===== Financial Overview =====
  static String financialTotals(BuildContext context) =>
      translate(context, 'financial.overview.totals');
  static String count(BuildContext context) =>
      translate(context, 'financial.overview.count');
  static String pendingPayments(BuildContext context) =>
      translate(context, 'financial.overview.pendingPayments');
  static String noRecentPayments(BuildContext context) =>
      translate(context, 'financial.overview.noRecentPayments');
  static String recentPayments(BuildContext context) =>
      translate(context, 'financial.overview.recentPayments');

// ===== Financial Transactions =====
  static String manageFinancialTransactions(BuildContext context) =>
      translate(context, 'financial.transactions.manage');
  static String noTransactionsCurrently(BuildContext context) =>
      translate(context, 'financial.transactions.noCurrently');
  static String noMoreTransactions(BuildContext context) =>
      translate(context, 'financial.transactions.noMore');
  static String confirmTransaction(BuildContext context) =>
      translate(context, 'financial.transactions.confirm');
  static String confirmTransactionMessage(BuildContext context) =>
      translate(context, 'financial.transactions.confirmMessage');
  static String additionalNotesOptional(BuildContext context) =>
      translate(context, 'financial.transactions.additionalNotesOptional');
  static String rejectTransaction(BuildContext context) =>
      translate(context, 'financial.transactions.reject');
  static String rejectionReason(BuildContext context) =>
      translate(context, 'financial.transactions.rejectionReason');
  static String reasonRequired(BuildContext context) =>
      translate(context, 'financial.transactions.reasonRequired');
  static String transactionConfirmed(BuildContext context) =>
      translate(context, 'financial.transactions.confirmedSuccess');
  static String transactionRejected(BuildContext context) =>
      translate(context, 'financial.transactions.rejectedSuccess');
  static String viewReceipt(BuildContext context) =>
      translate(context, 'financial.transactions.viewReceipt');
  static String sendMessage(BuildContext context) =>
      translate(context, 'financial.transactions.sendMessage');
  static String viewInvoice(BuildContext context) =>
      translate(context, 'financial.transactions.viewInvoice');
  static String pdfFile(BuildContext context) =>
      translate(context, 'financial.transactions.pdfFile');
  static String clickDownloadToView(BuildContext context) =>
      translate(context, 'financial.transactions.clickDownloadToView');
  static String downloadFile(BuildContext context) =>
      translate(context, 'financial.transactions.downloadFile');
  static String loadingImage(BuildContext context) =>
      translate(context, 'financial.transactions.loadingImage');
  static String imageLoadFailed(BuildContext context) =>
      translate(context, 'financial.transactions.imageLoadFailed');
  static String noReceiptForTransaction(BuildContext context) =>
      translate(context, 'financial.transactions.noReceipt');
  static String receiptDownloaded(BuildContext context) =>
      translate(context, 'financial.transactions.receiptDownloaded');
  static String receiptDownloadFailed(BuildContext context) =>
      translate(context, 'financial.transactions.receiptDownloadFailed');
  static String clearFilter(BuildContext context) =>
      translate(context, 'financial.transactions.clearFilter');
  static String apply(BuildContext context) =>
      translate(context, 'financial.transactions.apply');
// ===== Certified Providers =====
  static String noCertifiedProviders(BuildContext context) =>
      translate(context, 'admin.certifiedProviders.noCertifiedProviders');
  static String noCertifiedProvidersYet(BuildContext context) =>
      translate(context, 'admin.certifiedProviders.noCertifiedProvidersYet');
  static String specialization(BuildContext context) =>
      translate(context, 'admin.certifiedProviders.specialization');
  static String certificationDate(BuildContext context) =>
      translate(context, 'admin.certifiedProviders.certificationDate');
  static String revokeCertification(BuildContext context) =>
      translate(context, 'admin.certifiedProviders.revokeCertification');
  static String revokeCertificationMessage(BuildContext context) =>
      translate(context, 'admin.certifiedProviders.revokeCertificationMessage');
  static String revocationReason(BuildContext context) =>
      translate(context, 'admin.certifiedProviders.revocationReason');
  static String revokedByAdmin(BuildContext context) =>
      translate(context, 'admin.certifiedProviders.revokedByAdmin');
  static String certificationRevoked(BuildContext context) =>
      translate(context, 'admin.certifiedProviders.certificationRevoked');

// ===== Pending Providers =====
  static String pendingProviders(BuildContext context) =>
      translate(context, 'admin.pendingProviders.title');
  static String refreshList(BuildContext context) =>
      translate(context, 'admin.pendingProviders.refreshList');
  static String instructions(BuildContext context) =>
      translate(context, 'admin.pendingProviders.instructions');
  static String sufficientDocuments(BuildContext context) =>
      translate(context, 'admin.pendingProviders.sufficientDocuments');
  static String noPendingRequests(BuildContext context) =>
      translate(context, 'admin.pendingProviders.noPendingRequests');
  static String allProvidersReviewed(BuildContext context) =>
      translate(context, 'admin.pendingProviders.allProvidersReviewed');
  static String documentsCount(BuildContext context) =>
      translate(context, 'admin.pendingProviders.documentsCount');
  static String registrationDate(BuildContext context) =>
      translate(context, 'admin.pendingProviders.registrationDate');
  static String viewDocuments(BuildContext context) =>
      translate(context, 'admin.pendingProviders.viewDocuments');
  static String noDocuments(BuildContext context) =>
      translate(context, 'admin.pendingProviders.noDocuments');
  static String approveProvider(BuildContext context) =>
      translate(context, 'admin.pendingProviders.approveProvider');
  static String rejectRequest(BuildContext context) =>
      translate(context, 'admin.pendingProviders.rejectRequest');
  static String listUpdated(BuildContext context) =>
      translate(context, 'admin.pendingProviders.listUpdated');
  static String confirmApproveProvider(
          BuildContext context, String providerName) =>
      'هل أنت متأكد من اعتماد المزود "$providerName"؟';
  static String enterApprovalNotes(BuildContext context) =>
      translate(context, 'admin.pendingProviders.enterApprovalNotes');
  static String approve(BuildContext context) =>
      translate(context, 'admin.pendingProviders.approve');
  static String providerApproved(BuildContext context, String providerName) =>
      'تم اعتماد المزود "$providerName" بنجاح';
  static String providerApprovalFailed(BuildContext context) =>
      translate(context, 'admin.pendingProviders.providerApprovalFailed');
  static String rejectProviderRequest(BuildContext context) =>
      translate(context, 'admin.pendingProviders.rejectProviderRequest');
  static String confirmRejectProvider(
          BuildContext context, String providerName) =>
      'يرجى تحديد سبب رفض طلب المزود "$providerName":';
  static String reject(BuildContext context) =>
      translate(context, 'admin.pendingProviders.reject');
  static String providerRejected(BuildContext context, String providerName) =>
      'تم رفض طلب المزود "$providerName"';
  static String providerRejectionFailed(BuildContext context) =>
      translate(context, 'admin.pendingProviders.providerRejectionFailed');
  static String reviewInstructions(BuildContext context) =>
      translate(context, 'admin.pendingProviders.reviewInstructions');
  static String viewDocumentsInstruction(BuildContext context) =>
      translate(context, 'admin.pendingProviders.viewDocumentsInstruction');
  static String approveProviderInstruction(BuildContext context) =>
      translate(context, 'admin.pendingProviders.approveProviderInstruction');
  static String rejectRequestInstruction(BuildContext context) =>
      translate(context, 'admin.pendingProviders.rejectRequestInstruction');
  static String documentsRequiredNote(BuildContext context) =>
      translate(context, 'admin.pendingProviders.documentsRequiredNote');

// ===== Provider Documents =====
  static String documentsFor(BuildContext context) =>
      translate(context, 'admin.providerDocuments.documentsFor');
  static String insufficientDocuments(BuildContext context) =>
      translate(context, 'admin.providerDocuments.insufficientDocuments');
  static String cannotApproveProviderReason(BuildContext context) =>
      translate(context, 'admin.providerDocuments.cannotApproveProviderReason');
  static String requiredDocuments(BuildContext context) =>
      translate(context, 'admin.providerDocuments.requiredDocuments');
  static String requiredDocumentsMessage(BuildContext context) =>
      translate(context, 'admin.providerDocuments.requiredDocumentsMessage');
  static String minimumRequired(BuildContext context) =>
      translate(context, 'admin.providerDocuments.minimumRequired');
  static String requiredDocumentsList(BuildContext context) =>
      translate(context, 'admin.providerDocuments.requiredDocumentsList');
  static String proceedAnyway(BuildContext context) =>
      translate(context, 'admin.providerDocuments.proceedAnyway');
  static String confirmApproval(BuildContext context) =>
      translate(context, 'admin.providerDocuments.confirmApproval');
  static String notesTooLong(BuildContext context) =>
      translate(context, 'admin.providerDocuments.notesTooLong');
  static String errorDetails(BuildContext context) =>
      translate(context, 'admin.providerDocuments.errorDetails');
  static String downloadingFile(BuildContext context) =>
      translate(context, 'admin.providerDocuments.downloadingFile');
  static String fileDownloaded(BuildContext context, String fileName) =>
      'âœ… طھظ… طھط­ظ…ظٹظ„ $fileName';
  static String tokenNotFound(BuildContext context) =>
      translate(context, 'admin.providerDocuments.tokenNotFound');
  static String allDownloadAttemptsFailed(BuildContext context) =>
      translate(context, 'admin.providerDocuments.allDownloadAttemptsFailed');
  static String documentViewFailed(BuildContext context) =>
      translate(context, 'admin.providerDocuments.documentViewFailed');
  static String approving(BuildContext context) =>
      translate(context, 'admin.providerDocuments.approving');
  static String viewDocument(BuildContext context) =>
      translate(context, 'admin.providerDocuments.viewDocument');
  static String download(BuildContext context) =>
      translate(context, 'admin.providerDocuments.download');
  static String documentInfo(BuildContext context) =>
      translate(context, 'admin.providerDocuments.documentInfo');
  static String fileName(BuildContext context) =>
      translate(context, 'admin.providerDocuments.fileName');
  static String fileSize(BuildContext context) =>
      translate(context, 'admin.providerDocuments.fileSize');
  static String uploadDate(BuildContext context) =>
      translate(context, 'admin.providerDocuments.uploadDate');
// ظپظٹ ظ‚ط³ظ… Providers ط£ظˆ Documents
  static String noDocumentsUploaded(BuildContext context) =>
      translate(context, 'providers.noDocumentsUploaded');

  static String providerNoDocuments(BuildContext context) =>
      translate(context, 'providers.providerNoDocuments');
  // ===== Reports =====
  static String reportsAndStatistics(BuildContext context) =>
      translate(context, 'admin.reports.title');
  static String selectDateRangeAndGenerate(BuildContext context) =>
      translate(context, 'admin.reports.selectDateRangeAndGenerate');
  static String selectDate(BuildContext context) =>
      translate(context, 'admin.reports.selectDate');
  static String week(BuildContext context) =>
      translate(context, 'admin.reports.week');
  static String months(BuildContext context) =>
      translate(context, 'admin.reports.months');
  static String year(BuildContext context) =>
      translate(context, 'admin.reports.year');
  static String reportType(BuildContext context) =>
      translate(context, 'admin.reports.reportType');
  static String financialReport(BuildContext context) =>
      translate(context, 'admin.reports.financialReport');
  static String usersReport(BuildContext context) =>
      translate(context, 'admin.reports.usersReport');
  static String tendersReport(BuildContext context) =>
      translate(context, 'admin.reports.tendersReport');
  static String providersReport(BuildContext context) =>
      translate(context, 'admin.reports.providersReport');
  static String generateReport(BuildContext context) =>
      translate(context, 'admin.reports.generateReport');
  static String financialSummary(BuildContext context) =>
      translate(context, 'admin.reports.financialSummary');
  static String totalRevenue(BuildContext context) =>
      translate(context, 'admin.reports.totalRevenue');
  static String usersSummary(BuildContext context) =>
      translate(context, 'admin.reports.usersSummary');
  static String totalUsers(BuildContext context) =>
      translate(context, 'admin.reports.totalUsers');
  static String newUsers(BuildContext context) =>
      translate(context, 'admin.reports.newUsers');
  static String activeUsers(BuildContext context) =>
      translate(context, 'admin.reports.activeUsers');
  static String typeDetails(BuildContext context) =>
      translate(context, 'admin.reports.typeDetails');
  static String tendersSummary(BuildContext context) =>
      translate(context, 'admin.reports.tendersSummary');
  static String active(BuildContext context) =>
      translate(context, 'admin.reports.active');
  static String providersSummary(BuildContext context) =>
      translate(context, 'admin.reports.providersSummary');
  static String totalProviders(BuildContext context) =>
      translate(context, 'admin.reports.totalProviders');
  static String newProviders(BuildContext context) =>
      translate(context, 'admin.reports.newProviders');
  static String averageRating(BuildContext context) =>
      translate(context, 'admin.reports.averageRating');
  static String errorDisplayingProvidersReport(BuildContext context) =>
      translate(context, 'admin.reports.errorDisplayingProvidersReport');
  static String noPendingProvidersMessage(BuildContext context) =>
      translate(context, 'admin.reports.noPendingProvidersMessage');
  static String period(BuildContext context) =>
      translate(context, 'admin.reports.period');
  static String generationTime(BuildContext context) =>
      translate(context, 'admin.reports.generationTime');
  static String generatedBy(BuildContext context) =>
      translate(context, 'admin.reports.generatedBy');
  static String report(BuildContext context) =>
      translate(context, 'admin.reports.report');
  static String noDetailedDataInPeriod(BuildContext context) =>
      translate(context, 'admin.reports.noDetailedDataInPeriod');
  static String selectDateRangeFirst(BuildContext context) =>
      translate(context, 'admin.reports.selectDateRangeFirst');
  static String reportWillBePDF(BuildContext context) =>
      translate(context, 'admin.reports.reportWillBePDF');
  static String downloadingReport(BuildContext context) =>
      translate(context, 'admin.reports.downloadingReport');

// ===== Admin Users =====
  static String manageUsers(BuildContext context) =>
      translate(context, 'admin.users.manage');
  static String searchForUser(BuildContext context) =>
      translate(context, 'admin.users.searchForUser');
  static String noMoreUsers(BuildContext context) =>
      translate(context, 'admin.users.noMoreUsers');
  static String unverified(BuildContext context) =>
      translate(context, 'admin.users.unverified');
  static String filterUsers(BuildContext context) =>
      translate(context, 'admin.users.filterUsers');
  static String selectFilterType(BuildContext context) =>
      translate(context, 'admin.users.selectFilterType');
  static String companiesOnly(BuildContext context) =>
      translate(context, 'admin.users.companiesOnly');
  static String providersOnly(BuildContext context) =>
      translate(context, 'admin.users.providersOnly');
  static String activateAccount(BuildContext context) =>
      translate(context, 'admin.users.activateAccount');
  static String blockUser(BuildContext context) =>
      translate(context, 'admin.users.blockUser');
  static String accountType(BuildContext context) =>
      translate(context, 'admin.users.accountType');
  static String businessName(BuildContext context) =>
      translate(context, 'admin.users.businessName');
  static String accountStatus(BuildContext context) =>
      translate(context, 'admin.users.accountStatus');
  static String rating(BuildContext context) =>
      translate(context, 'admin.users.rating');
  static String confirmAction(BuildContext context) =>
      translate(context, 'admin.users.confirmAction');
  static String notesOptional(BuildContext context) =>
      translate(context, 'admin.users.notesOptional');
  static String block(BuildContext context) =>
      translate(context, 'admin.users.block');
  static String sendMessageTo(BuildContext context) =>
      translate(context, 'admin.users.sendMessageTo');
  static String typeYourMessageHere(BuildContext context) =>
      translate(context, 'admin.users.typeYourMessageHere');
  static String messageSent(BuildContext context) =>
      translate(context, 'admin.users.messageSent');
// ============================================
// ط¯ظˆط§ظ„ ط§ظ„ط®ط¯ظ…ط§طھ (BidService, FinancialService, ChatService)
// ============================================

// ط¯ظˆط§ظ„ ط§ظ„ط£ط®ط·ط§ط، ط§ظ„ط¹ط§ظ…ط©
  static String errorFetchingBids(BuildContext context) =>
      translate(context, 'services.errors.errorFetchingBids');
  static String errorFetchingCompanyBidStats(BuildContext context) =>
      translate(context, 'services.errors.errorFetchingCompanyBidStats');
  static String errorFetchingCompanyBids(BuildContext context) =>
      translate(context, 'services.errors.errorFetchingCompanyBids');
  static String errorFetchingFinancialSummary(BuildContext context) =>
      translate(context, 'services.errors.errorFetchingFinancialSummary');
  static String errorFetchingFinancialTransactions(BuildContext context) =>
      translate(context, 'services.errors.errorFetchingFinancialTransactions');
  static String errorFetchingInvoiceDetails(BuildContext context) =>
      translate(context, 'services.errors.errorFetchingInvoiceDetails');
  static String errorFetchingInvoiceStats(BuildContext context) =>
      translate(context, 'services.errors.errorFetchingInvoiceStats');
  static String errorFetchingInvoices(BuildContext context) =>
      translate(context, 'services.errors.errorFetchingInvoices');
  static String errorFetchingMessages(BuildContext context) =>
      translate(context, 'services.errors.errorFetchingMessages');
  static String errorFetchingMyInvoices(BuildContext context) =>
      translate(context, 'services.errors.errorFetchingMyInvoices');
  static String errorFetchingMyPayments(BuildContext context) =>
      translate(context, 'services.errors.errorFetchingMyPayments');
  static String errorFetchingPaymentProofHistory(BuildContext context) =>
      translate(context, 'services.errors.errorFetchingPaymentProofHistory');
  static String errorFetchingProviderBalance(BuildContext context) =>
      translate(context, 'services.errors.errorFetchingProviderBalance');
  static String errorFetchingProviderFinancialSummary(BuildContext context) =>
      translate(
          context, 'services.errors.errorFetchingProviderFinancialSummary');
  static String errorFetchingProviderTransactionDetails(BuildContext context) =>
      translate(
          context, 'services.errors.errorFetchingProviderTransactionDetails');
  static String errorFetchingRejectionDetails(BuildContext context) =>
      translate(context, 'services.errors.errorFetchingRejectionDetails');
  static String errorFetchingTenderBids(BuildContext context) =>
      translate(context, 'services.errors.errorFetchingTenderBids');
  static String errorFetchingTransactionDetails(BuildContext context) =>
      translate(context, 'services.errors.errorFetchingTransactionDetails');
  static String errorFetchingTransactionDetailsGeneral(BuildContext context) =>
      translate(
          context, 'services.errors.errorFetchingTransactionDetailsGeneral');
  static String errorFetchingUnreadCount(BuildContext context) =>
      translate(context, 'services.errors.errorFetchingUnreadCount');
  static String errorFilteringBids(BuildContext context) =>
      translate(context, 'services.errors.errorFilteringBids');
  static String errorLeavingConversation(BuildContext context) =>
      translate(context, 'services.errors.errorLeavingConversation');
  static String errorMarkingAsRead(BuildContext context) =>
      translate(context, 'services.errors.errorMarkingAsRead');
  static String errorRequestingWithdrawal(BuildContext context) =>
      translate(context, 'services.errors.errorRequestingWithdrawal');
  static String errorSelectingWinningBid(BuildContext context) =>
      translate(context, 'services.errors.errorSelectingWinningBid');
  static String errorSelectingWinningBidWithNotification(
          BuildContext context) =>
      translate(
          context, 'services.errors.errorSelectingWinningBidWithNotification');
  static String errorSendingMessage(BuildContext context) =>
      translate(context, 'services.errors.errorSendingMessage');
  static String errorStartingInquiry(BuildContext context) =>
      translate(context, 'services.errors.errorStartingInquiry');
  static String errorStartingNegotiation(BuildContext context) =>
      translate(context, 'services.errors.errorStartingNegotiation');
  static String errorTogglingMute(BuildContext context) =>
      translate(context, 'services.errors.errorTogglingMute');
  static String errorUpdatingBalance(BuildContext context) =>
      translate(context, 'services.errors.errorUpdatingBalance');
  static String errorUpdatingBidStatus(BuildContext context) =>
      translate(context, 'services.errors.errorUpdatingBidStatus');
  static String errorUploadingPaymentProof(BuildContext context) =>
      translate(context, 'services.errors.errorUploadingPaymentProof');
  static String errorUploadingPaymentProofLegacy(BuildContext context) =>
      translate(context, 'services.errors.errorUploadingPaymentProofLegacy');

// ط¯ظˆط§ظ„ ط¬ظ„ط¨ ط§ظ„ط¨ظٹط§ظ†ط§طھ
  static String fetchingBidDetails(BuildContext context) =>
      translate(context, 'services.fetching.fetchingBidDetails');
  static String fetchingBidStats(BuildContext context) =>
      translate(context, 'services.fetching.fetchingBidStats');
  static String fetchingCompanyBidStats(BuildContext context) =>
      translate(context, 'services.fetching.fetchingCompanyBidStats');
  static String fetchingCompanyBids(BuildContext context) =>
      translate(context, 'services.fetching.fetchingCompanyBids');
  static String fetchingCurrentBalance(BuildContext context) =>
      translate(context, 'services.fetching.fetchingCurrentBalance');
  static String fetchingFinancialTransactions(BuildContext context) =>
      translate(context, 'services.fetching.fetchingFinancialTransactions');
  static String fetchingInvoiceDetails(BuildContext context) =>
      translate(context, 'services.fetching.fetchingInvoiceDetails');
  static String fetchingMyInvoices(BuildContext context) =>
      translate(context, 'services.fetching.fetchingMyInvoices');
  static String fetchingPaymentProofHistory(BuildContext context) =>
      translate(context, 'services.fetching.fetchingPaymentProofHistory');
  static String fetchingProviderBalance(BuildContext context) =>
      translate(context, 'services.fetching.fetchingProviderBalance');
  static String fetchingProviderBids(BuildContext context) =>
      translate(context, 'services.fetching.fetchingProviderBids');
  static String fetchingProviderFinancialSummary(BuildContext context) =>
      translate(context, 'services.fetching.fetchingProviderFinancialSummary');
  static String fetchingProviderFinancialSummaryNew(BuildContext context) =>
      translate(
          context, 'services.fetching.fetchingProviderFinancialSummaryNew');
  static String fetchingProviderTransactionDetails(BuildContext context) =>
      translate(
          context, 'services.fetching.fetchingProviderTransactionDetails');
  static String fetchingRejectionDetails(BuildContext context) =>
      translate(context, 'services.fetching.fetchingRejectionDetails');
  static String fetchingTenderBidsForCompany(BuildContext context) =>
      translate(context, 'services.fetching.fetchingTenderBidsForCompany');
  static String fetchingTransactionDetails(BuildContext context) =>
      translate(context, 'services.fetching.fetchingTransactionDetails');

// ط¯ظˆط§ظ„ ط§ظ„طھطµظپظٹط© ظˆط§ظ„ط¨ط­ط«
  static String filteringBids(BuildContext context) =>
      translate(context, 'services.filtering.filteringBids');

// ط¯ظˆط§ظ„ ظ†ط¬ط§ط­/ظپط´ظ„ ط§ظ„ظ€ endpoints
  static String financialSummaryEndpointFailed(BuildContext context) =>
      translate(context, 'services.endpoints.financialSummaryEndpointFailed');
  static String financialSummaryFetchedFromEndpoint(BuildContext context) =>
      translate(
          context, 'services.endpoints.financialSummaryFetchedFromEndpoint');
  static String financialTransactionsEndpointFailed(BuildContext context) =>
      translate(
          context, 'services.endpoints.financialTransactionsEndpointFailed');
  static String financialTransactionsEndpointSuccess(BuildContext context) =>
      translate(
          context, 'services.endpoints.financialTransactionsEndpointSuccess');
  static String financialTransactionsFetched(BuildContext context) =>
      translate(context, 'services.endpoints.financialTransactionsFetched');
  static String generalEndpointFailed(BuildContext context) =>
      translate(context, 'services.endpoints.generalEndpointFailed');
  static String invoiceDetailsFetchFailed(BuildContext context) =>
      translate(context, 'services.endpoints.invoiceDetailsFetchFailed');
  static String invoiceDetailsFetched(BuildContext context) =>
      translate(context, 'services.endpoints.invoiceDetailsFetched');
  static String myPaymentsEndpointSuccess(BuildContext context) =>
      translate(context, 'services.endpoints.myPaymentsEndpointSuccess');
  static String providerEndpointFailed(BuildContext context) =>
      translate(context, 'services.endpoints.providerEndpointFailed');
  static String providerFinancialSummaryFetched(BuildContext context) =>
      translate(context, 'services.endpoints.providerFinancialSummaryFetched');
  static String providerFinancialSummaryNotFetched(BuildContext context) =>
      translate(
          context, 'services.endpoints.providerFinancialSummaryNotFetched');
  static String providerTransactionDetailsFailed(BuildContext context) =>
      translate(context, 'services.endpoints.providerTransactionDetailsFailed');
  static String providerTransactionDetailsFetched(BuildContext context) =>
      translate(
          context, 'services.endpoints.providerTransactionDetailsFetched');

// ط¯ظˆط§ظ„ طھط­ظ…ظٹظ„ ط§ظ„ط¥ظٹطµط§ظ„ط§طھ
  static String receiptDownloadedFromGeneralEndpoint(BuildContext context) =>
      translate(
          context, 'services.receipt.receiptDownloadedFromGeneralEndpoint');
  static String receiptDownloadedFromProviderEndpoint(BuildContext context) =>
      translate(
          context, 'services.receipt.receiptDownloadedFromProviderEndpoint');

// ط¯ظˆط§ظ„ ط§ظ„ظ…ط¹ط§ظ…ظ„ط§طھ
  static String transactionDetailsFromGeneralEndpoint(BuildContext context) =>
      translate(context,
          'services.transactions.transactionDetailsFromGeneralEndpoint');
  static String transactionDetailsFromProviderEndpoint(BuildContext context) =>
      translate(context,
          'services.transactions.transactionDetailsFromProviderEndpoint');
  static String transactionFetchFailed(BuildContext context) =>
      translate(context, 'services.transactions.transactionFetchFailed');
  static String transactionFoundInList(BuildContext context) =>
      translate(context, 'services.transactions.transactionFoundInList');
  static String transactionNotFoundInAnyEndpoint(BuildContext context) =>
      translate(
          context, 'services.transactions.transactionNotFoundInAnyEndpoint');

// ط¯ظˆط§ظ„ ظ…ط­ط§ظˆظ„ط© ط§ظ„ظ€ endpoints
  static String tryGeneralEndpoint(BuildContext context) =>
      translate(context, 'services.trying.tryGeneralEndpoint');
  static String tryProviderEndpoint(BuildContext context) =>
      translate(context, 'services.trying.tryProviderEndpoint');
  static String trySearchInLoadedTransactions(BuildContext context) =>
      translate(context, 'services.trying.trySearchInLoadedTransactions');
  static String tryingFinancialTransactionsEndpoint(BuildContext context) =>
      translate(context, 'services.trying.tryingFinancialTransactionsEndpoint');
  static String tryingMyPaymentsEndpoint(BuildContext context) =>
      translate(context, 'services.trying.tryingMyPaymentsEndpoint');

// ط¯ظˆط§ظ„ ط±ظپط¹ ط¥ط«ط¨ط§طھ ط§ظ„ط¯ظپط¹
  static String paymentProofUploadFailed(BuildContext context) =>
      translate(context, 'services.payment.paymentProofUploadFailed');
  static String paymentProofUploadFailedLegacy(BuildContext context) =>
      translate(context, 'services.payment.paymentProofUploadFailedLegacy');
  static String paymentProofUploaded(BuildContext context) =>
      translate(context, 'services.payment.paymentProofUploaded');
  static String paymentProofUploadedLegacy(BuildContext context) =>
      translate(context, 'services.payment.paymentProofUploadedLegacy');
  static String uploadingPaymentProof(BuildContext context) =>
      translate(context, 'services.payment.uploadingPaymentProof');
  static String uploadingPaymentProofLegacy(BuildContext context) =>
      translate(context, 'services.payment.uploadingPaymentProofLegacy');

// ط¯ظˆط§ظ„ ط·ظ„ط¨ ط§ظ„ط³ط­ط¨
  static String requestingWithdrawal(BuildContext context) =>
      translate(context, 'services.withdrawal.requestingWithdrawal');
  static String withdrawalRequestFailed(BuildContext context) =>
      translate(context, 'services.withdrawal.withdrawalRequestFailed');
  static String withdrawalRequestNote(BuildContext context) =>
      translate(context, 'services.withdrawal.withdrawalRequestNote');

// ط¯ظˆط§ظ„ ط§ظ„ط¹ط±ظˆط¶ ط§ظ„ظپط§ط¦ط²ط©
  static String selectingWinningBid(BuildContext context) =>
      translate(context, 'services.bids.selectingWinningBid');
  static String selectingWinningBidWithNotification(BuildContext context) =>
      translate(context, 'services.bids.selectingWinningBidWithNotification');
  static String winningBidFailed(BuildContext context) =>
      translate(context, 'services.bids.winningBidFailed');
  static String winningBidSelected(BuildContext context) =>
      translate(context, 'services.bids.winningBidSelected');
  static String winningBidSelectedMsg(BuildContext context) =>
      translate(context, 'services.bids.winningBidSelectedMsg');
  static String winningBidWithNotificationMsg(BuildContext context) =>
      translate(context, 'services.bids.winningBidWithNotificationMsg');
  static String winningNotificationSent(BuildContext context) =>
      translate(context, 'services.bids.winningNotificationSent');

// ط¯ظˆط§ظ„ طھط­ط¯ظٹط« ط§ظ„ط­ط§ظ„ط©
  static String updatingBalanceAfterWin(BuildContext context) =>
      translate(context, 'services.updating.updatingBalanceAfterWin');
  static String updatingBidStatus(BuildContext context) =>
      translate(context, 'services.updating.updatingBidStatus');

// ط¯ظˆط§ظ„ ط§ظ„ط¥ط´ط¹ط§ط±ط§طھ
  static String notificationFailed(BuildContext context) =>
      translate(context, 'services.notifications.notificationFailed');
  static String notificationFailedAlt(BuildContext context) =>
      translate(context, 'services.notifications.notificationFailedAlt');
  static String notificationSentAlt(BuildContext context) =>
      translate(context, 'services.notifications.notificationSentAlt');

// ط¯ظˆط§ظ„ ط¹ط§ظ…ط©
  static String loginRequired(BuildContext context) =>
      translate(context, 'services.general.loginRequired');
  static String newBidOnTender(BuildContext context) =>
      translate(context, 'services.general.newBidOnTender');
  static String newProvider(BuildContext context) =>
      translate(context, 'services.general.newProvider');
  static String newTenderStatus(BuildContext context) =>
      translate(context, 'services.general.newTenderStatus');
  static String noCompanyBids(BuildContext context) =>
      translate(context, 'services.general.noCompanyBids');
  static String noFinancialTransactions(BuildContext context) =>
      translate(context, 'services.general.noFinancialTransactions');
  static String providerBalanceFetched(BuildContext context) =>
      translate(context, 'services.general.providerBalanceFetched');
  static String providerBalanceNotFetched(BuildContext context) =>
      translate(context, 'services.general.providerBalanceNotFetched');
  static String providerSubmittedBid(BuildContext context) =>
      translate(context, 'services.general.providerSubmittedBid');
  static String searchInListFailed(BuildContext context) =>
      translate(context, 'services.general.searchInListFailed');
  static String startingTenderInquiry(BuildContext context) =>
      translate(context, 'services.general.startingTenderInquiry');
  static String statusUpdatedToUnderReview(BuildContext context) =>
      translate(context, 'services.general.statusUpdatedToUnderReview');
  static String tenderBidsFetched(BuildContext context) =>
      translate(context, 'services.general.tenderBidsFetched');
  static String unexpectedError(BuildContext context) =>
      translate(context, 'services.general.unexpectedError');
  static String unsupportedFileType(BuildContext context) =>
      translate(context, 'services.general.unsupportedFileType');
  static String usingAlternativeCalculation(BuildContext context) =>
      translate(context, 'services.general.usingAlternativeCalculation');
  static String yourCommissionPaid(BuildContext context) =>
      translate(context, 'services.general.yourCommissionPaid');
  static String yourNetEarnings(BuildContext context) =>
      translate(context, 'services.general.yourNetEarnings');
  static String yourStatistics(BuildContext context) =>
      translate(context, 'services.general.yourStatistics');
// ظپظٹ ظ…ظ„ظپ lib/core/constants/strings.dart - ط£ط¶ظپ طھط­طھ ظ‚ط³ظ… services

// ط¯ظˆط§ظ„ ط¥ط¶ط§ظپظٹط© ظ…ظ† financial_service.dart ظˆ bid_service.dart
  static String addedTransaction(BuildContext context) =>
      translate(context, 'services.financial.addedTransaction');
  static String alternativeCalculationDone(BuildContext context) =>
      translate(context, 'services.financial.alternativeCalculationDone');
  static String apiResponseForSummary(BuildContext context) =>
      translate(context, 'services.financial.apiResponseForSummary');
  static String apiReturnedNoData(BuildContext context) =>
      translate(context, 'services.financial.apiReturnedNoData');
  static String balanceEndpointFailed(BuildContext context) =>
      translate(context, 'services.financial.balanceEndpointFailed');
  static String balanceFromSummary(BuildContext context) =>
      translate(context, 'services.financial.balanceFromSummary');
  static String balanceUpdatedSuccessfully(BuildContext context) =>
      translate(context, 'services.financial.balanceUpdatedSuccessfully');
  static String bidDetailsFetched(BuildContext context) =>
      translate(context, 'services.bids.bidDetailsFetched');
  static String bidStatsFetched(BuildContext context) =>
      translate(context, 'services.bids.bidStatsFetched');
  static String bidStatusUpdated(BuildContext context) =>
      translate(context, 'services.bids.bidStatusUpdated');
  static String bidSubmissionFailed(BuildContext context) =>
      translate(context, 'services.bids.bidSubmissionFailed');
  static String bidsFetched(BuildContext context) =>
      translate(context, 'services.bids.bidsFetched');
  static String bidsFiltered(BuildContext context) =>
      translate(context, 'services.bids.bidsFiltered');
  static String bothEndpointsFailed(BuildContext context) =>
      translate(context, 'services.financial.bothEndpointsFailed');
  static String calculatingFinancialSummary(BuildContext context) =>
      translate(context, 'services.financial.calculatingFinancialSummary');
  static String cannotCheckEligibility(BuildContext context) =>
      translate(context, 'services.financial.cannotCheckEligibility');
  static String cannotCheckExecutionEligibility(BuildContext context) =>
      translate(context, 'services.financial.cannotCheckExecutionEligibility');
  static String cannotFetchBidDetails(BuildContext context) =>
      translate(context, 'services.bids.cannotFetchBidDetails');
  static String checkingExecutionEligibility(BuildContext context) =>
      translate(context, 'services.financial.checkingExecutionEligibility');
  static String checkingPaymentProofEligibility(BuildContext context) =>
      translate(context, 'services.financial.checkingPaymentProofEligibility');
  static String companyBidStatsFetched(BuildContext context) =>
      translate(context, 'services.bids.companyBidStatsFetched');
  static String companyBidsFetched(BuildContext context) =>
      translate(context, 'services.bids.companyBidsFetched');
  static String currentBalanceFetched(BuildContext context) =>
      translate(context, 'services.financial.currentBalanceFetched');
  static String errorCalculatingFinancialSummary(BuildContext context) =>
      translate(context, 'services.financial.errorCalculatingFinancialSummary');
  static String errorCheckingEligibility(BuildContext context) =>
      translate(context, 'services.financial.errorCheckingEligibility');
  static String errorCheckingExecutionEligibility(BuildContext context) =>
      translate(
          context, 'services.financial.errorCheckingExecutionEligibility');
  static String errorConvertingTransaction(BuildContext context) =>
      translate(context, 'services.financial.errorConvertingTransaction');
  static String errorDataConversion(BuildContext context) =>
      translate(context, 'services.bids.errorDataConversion');
  static String errorDownloadingInvoice(BuildContext context) =>
      translate(context, 'services.financial.errorDownloadingInvoice');
  static String errorDownloadingReceipt(BuildContext context) =>
      translate(context, 'services.financial.errorDownloadingReceipt');
  static String errorFetchingAllTransactions(BuildContext context) =>
      translate(context, 'services.financial.errorFetchingAllTransactions');
  static String errorFetchingBalance(BuildContext context) =>
      translate(context, 'services.financial.errorFetchingBalance');
  static String errorFetchingBidDetails(BuildContext context) =>
      translate(context, 'services.bids.errorFetchingBidDetails');
  static String errorFetchingBidStats(BuildContext context) =>
      translate(context, 'services.bids.errorFetchingBidStats');
// Tender Status
  static String tenderStatusPaymentPending(BuildContext context) =>
      translate(context, 'tender.status.paymentPending');
  static String tenderStatusPaymentRejected(BuildContext context) =>
      translate(context, 'tender.status.paymentRejected');
  static String tenderStatusUnderReview(BuildContext context) =>
      translate(context, 'tender.status.underReview');
  static String tenderStatusPaymentConfirmed(BuildContext context) =>
      translate(context, 'tender.status.paymentConfirmed');
  static String tenderStatusReadyForExecution(BuildContext context) =>
      translate(context, 'tender.status.readyForExecution');
  static String tenderStatusOpen(BuildContext context) =>
      translate(context, 'tender.status.open');
  static String tenderStatusDraft(BuildContext context) =>
      translate(context, 'tender.status.draft');
  static String tenderStatusInProgress(BuildContext context) =>
      translate(context, 'tender.status.inProgress');
  static String tenderStatusCompleted(BuildContext context) =>
      translate(context, 'tender.status.completed');
  static String tenderStatusAwarded(BuildContext context) =>
      translate(context, 'tender.status.awarded');
  static String tenderStatusClosed(BuildContext context) =>
      translate(context, 'tender.status.closed');
  static String tenderStatusCancelled(BuildContext context) =>
      translate(context, 'tender.status.cancelled');

// Bid Status
  static String bidStatusPending(BuildContext context) =>
      translate(context, 'bids.pending');
  static String bidStatusAccepted(BuildContext context) =>
      translate(context, 'bids.accepted');
  static String bidStatusRejected(BuildContext context) =>
      translate(context, 'bids.rejected');
}
