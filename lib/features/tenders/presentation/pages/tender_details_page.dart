import 'package:tenders_platform/core/constants/app_constants.dart';
import 'package:tenders_platform/core/utils/open_url.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:open_filex/open_filex.dart';
import 'package:provider/provider.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/constants/strings.dart';
import 'package:tenders_platform/core/services/chat_service.dart';
import 'package:tenders_platform/core/services/tender_service.dart';
import 'package:tenders_platform/features/bids/presentation/pages/submit_bid_page.dart';
import 'package:tenders_platform/features/bids/viewmodels/bids_viewmodel.dart';
import 'package:tenders_platform/shared/models/tender_model.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';
import 'package:tenders_platform/shared/widgets/empty_state.dart';
import 'package:tenders_platform/shared/widgets/layout/dashboard_page_background.dart';
import 'package:tenders_platform/shared/widgets/loading_screen.dart';

class TenderDetailsPage extends StatefulWidget {
  final int tenderId;

  const TenderDetailsPage({super.key, required this.tenderId});

  @override
  State<TenderDetailsPage> createState() => _TenderDetailsPageState();
}

class _TenderDetailsPageState extends State<TenderDetailsPage> {
  final TenderService _tenderService = TenderService();

  TenderModel? _tender;
  List<dynamic> _attachments = [];
  bool _isLoading = true;
  bool _isDownloading = false;
  bool _isUpdatingStatus = false;

  @override
  void initState() {
    super.initState();
    _loadTenderDetails();
  }

  Future<void> _loadTenderDetails() async {
    setState(() => _isLoading = true);
    try {
      final tender = await _tenderService.getTenderDetails(widget.tenderId);
      final attachments =
          await _tenderService.getTenderAttachments(widget.tenderId);

      if (!mounted) return;

      setState(() {
        _tender = tender;
        _attachments = attachments;
        _isLoading = false;
      });

      await _loadTenderBids();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppStrings.errorLoadingTender(context)}: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _loadTenderBids() async {
    if (_tender == null) return;

    try {
      final bidsVM = Provider.of<BidsViewModel>(context, listen: false);
      final bids =
          await bidsVM.getBidsForTender(_tender!.id, forceRefresh: true);

      for (var _ in bids) {}

      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      if (mounted) {}
    }
  }

  Future<void> _navigateToSubmitBid() async {
    if (_tender == null) return;

    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => SubmitBidPage(tenderId: _tender!.id),
      ),
    );

    if (result == true && mounted) {
      await _loadTenderBids();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم تقديم عرضك بنجاح!'),
          backgroundColor: AppColors.success,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _changeTenderStatus() async {
    if (_tender == null || _isUpdatingStatus) return;

    final options = <MapEntry<String, String>>[
      MapEntry('open', AppStrings.tenderStatusOpen(context)),
      MapEntry('ready_for_execution',
          AppStrings.tenderStatusReadyForExecution(context)),
      MapEntry('in_progress', AppStrings.tenderStatusInProgress(context)),
      MapEntry('completed', AppStrings.tenderStatusCompleted(context)),
      MapEntry('closed', AppStrings.tenderStatusClosed(context)),
    ];

    final selected = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تغيير حالة المناقصة'),
        content: SizedBox(
          width: 380,
          child: ListView(
            shrinkWrap: true,
            children: options
                .map(
                  (option) => ListTile(
                    title: Text(option.value),
                    onTap: () => Navigator.pop(context, option.key),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );

    if (selected == null) return;
    await _updateTenderStatus(selected);
  }

  Future<void> _updateTenderStatus(String newStatus) async {
    setState(() => _isUpdatingStatus = true);
    try {
      await _tenderService.updateTenderStatus(widget.tenderId, newStatus);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم تحديث حالة المناقصة بنجاح'),
          backgroundColor: AppColors.success,
        ),
      );
      await _loadTenderDetails();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppStrings.error(context)}: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isUpdatingStatus = false);
    }
  }

  Future<void> _showOwnerSettings() async {
    if (_tender == null) return;
    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.edit, color: AppColors.info),
                  title: Text(AppStrings.edit(context)),
                  onTap: () async {
                    Navigator.pop(context);
                    await _editTender();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.delete, color: AppColors.error),
                  title: Text(
                    AppStrings.delete(context),
                    style: const TextStyle(color: AppColors.error),
                  ),
                  onTap: () async {
                    Navigator.pop(context);
                    await _showDeleteConfirmDialog();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _editTender() async {
    if (_tender == null) return;
    await context.push(
      '/company/tenders/${_tender!.id}/edit',
      extra: {'tender': _tender},
    );
    if (mounted) {
      await _loadTenderDetails();
    }
  }

  Future<void> _showDeleteConfirmDialog() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.confirmDelete(context)),
        content: Text(
            '${AppStrings.confirmDeleteTender(context)} "${_tender?.title ?? ''}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppStrings.cancel(context)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: Text(AppStrings.delete(context)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _deleteTender();
    }
  }

  Future<void> _deleteTender() async {
    if (_tender == null) return;
    try {
      await _tenderService.deleteTender(_tender!.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.tenderDeleted(context)),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppStrings.deleteFailed(context)}: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _viewAttachment(dynamic attachment) async {
    try {
      final attachmentId = attachment['id'];
      final fileName =
          attachment['file_name'] ?? attachment['name'] ?? 'attachment.pdf';
      final filePath = attachment['file_path'];

      setState(() => _isDownloading = true);

      if (kIsWeb) {
        final url = (filePath != null && filePath.toString().isNotEmpty)
            ? '${AppConstants.baseUrl}/storage/$filePath'
            : '${AppConstants.baseUrl}/api/tenders/attachments/$attachmentId/download';
        await openUrl(url);
        setState(() => _isDownloading = false);
        return;
      }

      final result = (filePath != null &&
              filePath is String &&
              filePath.isNotEmpty)
          ? await _tenderService.viewAttachmentDirect(attachmentId, fileName)
          : await _tenderService.viewAttachment(attachmentId, fileName);

      setState(() => _isDownloading = false);

      if (result['success'] == true) {
        if (result['is_web'] == true) {
          await openUrl(result['url'] as String);
        } else {
          final localPath = result['file_path'] as String?;
          if (localPath != null) {
            await _openFile(localPath);
          }
        }
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ ${result['message']}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      setState(() => _isDownloading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppStrings.errorViewingFile(context)}: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _openFile(String filePath) async {
    final result = await OpenFilex.open(filePath);
    if (result.type == ResultType.done || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${AppStrings.fileSaved(context)}: $filePath'),
        action: SnackBarAction(
          label: AppStrings.open(context),
          onPressed: () => OpenFilex.open(filePath),
        ),
      ),
    );
  }

  Widget _getFileIcon(String fileType) {
    final type = fileType.toLowerCase();
    if (type.contains('image')) {
      return const Icon(Icons.image, color: Colors.green);
    }
    if (type.contains('pdf')) {
      return const Icon(Icons.picture_as_pdf, color: Colors.red);
    }
    if (type.contains('word') || type.contains('doc')) {
      return const Icon(Icons.description, color: AppColors.primary);
    }
    if (type.contains('excel') || type.contains('xls')) {
      return const Icon(Icons.table_chart, color: Colors.green);
    }
    if (type.contains('zip') || type.contains('rar')) {
      return const Icon(Icons.archive, color: Colors.orange);
    }
    return const Icon(Icons.insert_drive_file, color: Colors.grey);
  }

  String _formatFileSize(dynamic size) {
    final bytes = size is int ? size : int.tryParse(size.toString()) ?? 0;
    if (bytes < 1024) return '$bytes ${AppStrings.bytes(context)}';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} ${AppStrings.kb(context)}';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} ${AppStrings.mb(context)}';
  }

  String _getFileTypeText(String fileType) {
    if (fileType.contains('pdf')) return 'PDF';
    if (fileType.contains('image')) return AppStrings.image(context);
    if (fileType.contains('word') || fileType.contains('doc')) return 'Word';
    if (fileType.contains('excel') || fileType.contains('xls')) return 'Excel';
    if (fileType.contains('zip') || fileType.contains('rar')) {
      return AppStrings.compressed(context);
    }
    return AppStrings.file(context);
  }

  Widget _buildAttachmentCard(dynamic attachment) {
    final fileName = attachment['file_name'] ??
        attachment['name'] ??
        AppStrings.file(context);
    final fileType = attachment['file_type'] ?? attachment['type'] ?? '';
    final fileSize = attachment['file_size'];
    final isImage = fileType.toLowerCase().contains('image');

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => _viewAttachment(attachment),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F5392),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: _getFileIcon(fileType),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fileName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          _getFileTypeText(fileType),
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey.shade600),
                        ),
                        if (fileSize != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            _formatFileSize(fileSize),
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey.shade600),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  isImage ? Icons.remove_red_eye : Icons.open_in_new,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: const TextStyle(fontSize: 14)),
        ),
      ],
    );
  }

  String _currencySymbol(String? currency) {
    if ((currency ?? '').toUpperCase() == 'USD') return '\$';
    return 'ILS';
  }

  Widget _buildWinnerSection() {
    if (_tender == null || !_tender!.hasWinner) return const SizedBox.shrink();

    final winningBid = _tender!.winningBid;
    final winnerName =
        winningBid?.user?.name ?? _tender!.awardedTo ?? 'غير محدد';
    final symbol = _currencySymbol(winningBid?.currency ?? _tender!.currency);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.emoji_events, color: AppColors.success),
              SizedBox(width: 8),
              Text(
                'بيانات الفائز بالمناقصة',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildDetailItem(Icons.person, 'الفائز: $winnerName'),
          if (winningBid?.financialAmount != null)
            _buildDetailItem(
              Icons.payments_outlined,
              'قيمة العرض الفائز: ${winningBid!.financialAmount.toStringAsFixed(0)} $symbol',
            ),
          if (winningBid?.durationDays != null)
            _buildDetailItem(
              Icons.timelapse_outlined,
              'مدة التنفيذ: ${winningBid!.durationDays} يوم',
            ),
          if (_tender!.awardedAt != null)
            _buildDetailItem(
              Icons.event_available,
              'تاريخ الإرساء: ${_tender!.awardedAt!.toString().split(' ').first}',
            ),
        ],
      ),
    );
  }

  Widget _buildMainContent() {
    if (_isLoading) return LoadingScreen(message: AppStrings.loading(context));
    if (_tender == null) {
      return EmptyState(
        icon: Icons.assignment_late_outlined,
        title: AppStrings.tenderNotFound(context),
        subtitle: AppStrings.errorLoadingTender(context),
        actionText: AppStrings.retry(context),
        onAction: _loadTenderDetails,
      );
    }

    final canUploadReceipt = _tender!.isOwner == true &&
        (_tender!.status == 'payment_pending' ||
            _tender!.status == 'payment_rejected');

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _tender!.title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.black,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildDetailItem(
                      Icons.business,
                      '${AppStrings.company(context)}: ${_tender!.companyName ?? AppStrings.unknown(context)}',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildDetailItem(
                      Icons.category,
                      '${AppStrings.category(context)}: ${_tender!.categoryName ?? AppStrings.unknown(context)}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildDetailItem(
                      Icons.attach_money,
                      '${AppStrings.budget(context)}: ${_tender!.budget.toStringAsFixed(0)} ${_currencySymbol(_tender!.currency)}',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildDetailItem(
                      Icons.location_on,
                      '${AppStrings.location(context)}: ${_tender!.location}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildDetailItem(
                Icons.calendar_today,
                '${AppStrings.closingDate(context)}: ${_tender!.closingDate.toString().split(' ')[0]}',
              ),
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: _tender!.daysLeft <= 3
                      ? AppColors.error.withValues(alpha: 0.1)
                      : AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.timer,
                      color: _tender!.daysLeft <= 3
                          ? AppColors.error
                          : AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        AppStrings.daysLeftFormat(context, _tender!.daysLeft),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _tender!.daysLeft <= 3
                              ? AppColors.error
                              : AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                AppStrings.description(context),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.black,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _tender!.description,
                  style: const TextStyle(
                      fontSize: 16, color: AppColors.darkGray, height: 1.5),
                ),
              ),
              const SizedBox(height: 24),
              if (_tender!.hasWinner) ...[
                _buildWinnerSection(),
                const SizedBox(height: 24),
              ],
              if (_attachments.isNotEmpty) ...[
                Text(
                  AppStrings.attachments(context),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(height: 12),
                ..._attachments
                    .map((attachment) => _buildAttachmentCard(attachment)),
                const SizedBox(height: 8),
                Text(
                  AppStrings.clickToView(context),
                  style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                      fontStyle: FontStyle.italic),
                ),
              ],
              const SizedBox(height: 32),
              if (_tender?.isOwner == true) ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isUpdatingStatus ? null : _changeTenderStatus,
                    icon: const Icon(Icons.update),
                    label: const Text('تغيير الحالة'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.info,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 48),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (canUploadReceipt) ...[
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        context.push(
                          '/company/tenders/${_tender!.id}/upload-proof',
                          extra: {'tenderTitle': _tender!.title},
                        );
                      },
                      icon: const Icon(Icons.receipt_long_outlined),
                      label: Text(AppStrings.uploadReceipt(context)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.warning,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
              if (_tender?.isOwner != true) ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _navigateToSubmitBid,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    child: Text(
                      AppStrings.submitBid(context),
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final chatService = context.read<ChatService>();
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (_) =>
                          const Center(child: CircularProgressIndicator()),
                    );
                    try {
                      final conversation =
                          await chatService.startTenderInquiry(widget.tenderId);
                      if (!mounted) return;
                      Navigator.pop(context);
                      if (conversation != null) {
                        chatService.fetchConversations();
                        final chatTitle =
                            (conversation.title ?? '').trim().isNotEmpty
                                ? conversation.title!
                                : _tender?.title ??
                                    AppStrings.tenderDetails(context);
                        context.push('/chat/${conversation.id}',
                            extra: {'title': chatTitle});
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('تعذر إنشاء المحادثة حالياً'),
                            backgroundColor: AppColors.error,
                          ),
                        );
                      }
                    } catch (e) {
                      if (!mounted) return;
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${AppStrings.error(context)}: $e'),
                          backgroundColor: AppColors.error,
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.chat),
                  label: Text(AppStrings.inquireAboutTender(context)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 48),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDownloadOverlay() {
    return Container(
      color: Colors.black.withValues(alpha: 0.5),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
            const SizedBox(height: 16),
            Text(
              AppStrings.loadingFile(context),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: AppStrings.tenderDetails(context),
        showBackButton: true,
        actions: [
          if (_tender?.isOwner == true)
            IconButton(
              icon: const Icon(Icons.settings, color: AppColors.black),
              tooltip: 'الإعدادات',
              onPressed: _showOwnerSettings,
            ),
        ],
      ),
      body: Stack(
        children: [
          DashboardPageBackground(child: _buildMainContent()),
          if (_isDownloading) _buildDownloadOverlay(),
        ],
      ),
    );
  }
}
