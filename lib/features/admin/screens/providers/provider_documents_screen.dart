import 'dart:io';
import 'package:tenders_platform/core/constants/app_constants.dart';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:tenders_platform/core/constants/strings.dart'; // âœ… ط¥ط¶ط§ظپط©
import 'package:tenders_platform/core/utils/storage.dart';
import 'package:tenders_platform/features/admin/viewmodels/pending_providers_viewmodel.dart';
import 'package:tenders_platform/features/admin/models/provider_model.dart';
import 'package:tenders_platform/shared/widgets/layout/dashboard_page_background.dart';

import '../../services/admin_service.dart';

class ProviderDocumentsScreen extends StatefulWidget {
  final int providerId;
  final String providerName;

  const ProviderDocumentsScreen({
    super.key,
    required this.providerId,
    required this.providerName,
  });

  @override
  State<ProviderDocumentsScreen> createState() =>
      _ProviderDocumentsScreenState();
}

class _ProviderDocumentsScreenState extends State<ProviderDocumentsScreen> {
  late PendingProvidersViewModel _viewModel;
  bool _isApproving = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _viewModel = PendingProvidersViewModel();
    _loadDocuments();
  }

  Future<void> _loadDocuments() async {
    setState(() {
      _isLoading = true;
    });

    await _viewModel.loadProviderDocuments(widget.providerId);

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _approveProvider(BuildContext context) async {
    const requiredDocumentsCount = 2;

    if (_viewModel.documents.length < requiredDocumentsCount) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.warning, color: Colors.orange),
              const SizedBox(width: 8),
              Text(AppStrings.insufficientDocuments(context)), // âœ…
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppStrings.cannotApproveProviderReason(context)), // âœ…
              const SizedBox(height: 12),

              _buildRequirementItem(
                AppStrings.requiredDocuments(context), // âœ…
                AppStrings.requiredDocumentsMessage(context), // âœ…
              ),

              const SizedBox(height: 8),

              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    _buildDocumentStatus(
                      AppStrings.uploadedDocumentsCount(context), // âœ…
                      '${_viewModel.documents.length} ${AppStrings.documents(context)}', // âœ…
                      _viewModel.documents.length >= requiredDocumentsCount
                          ? Colors.green
                          : Colors.red,
                    ),
                    const SizedBox(height: 8),
                    _buildDocumentStatus(
                      AppStrings.minimumRequired(context), // âœ…
                      '$requiredDocumentsCount ${AppStrings.documents(context)}', // âœ…
                      const Color(0xFF0F5392),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              if (_viewModel.documents.isNotEmpty) ...[
                Text(
                  AppStrings.uploadedDocuments(context), // âœ…
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ..._viewModel.documents
                    .map((doc) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text(
                            'â€¢ ${doc.documentTypeText}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ))
                    .toList(),
              ],

              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F5392).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  AppStrings.requiredDocumentsList(context), // âœ…
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF0F5392),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppStrings.ok(context)), // âœ…
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _showApproveConfirmationDialog(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F5392),
                foregroundColor: Colors.white,
              ),
              child: Text(AppStrings.proceedAnyway(context)), // âœ…
            ),
          ],
        ),
      );
      return;
    }

    _showApproveConfirmationDialog(context);
  }

  Widget _buildRequirementItem(String title, String description) {
    return Row(
      children: [
        const Icon(Icons.info_outline, size: 16, color: Colors.orange),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.orange,
                ),
              ),
              Text(
                description,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDocumentStatus(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showApproveConfirmationDialog(BuildContext context) async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        final TextEditingController notesController = TextEditingController();
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green),
                  const SizedBox(width: 8),
                  Text(AppStrings.approveProvider(context)), // âœ…
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.confirmApproveProvider(
                        context, widget.providerName), // âœ…
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: Colors.green.withValues(alpha: 0.3)),
                    ),
                    child: Column(
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.verified, size: 16, color: Colors.green),
                            SizedBox(width: 8),
                            Text(
                              'ط§ظ„ظˆط«ط§ط¦ظ‚ ظƒط§ظپظٹط©',
                              style: TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${AppStrings.uploadedDocumentsCount(context)}: ${_viewModel.documents.length} ${AppStrings.documents(context)}', // âœ…
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppStrings.additionalNotesOptional(context), // âœ…
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: notesController,
                    decoration: InputDecoration(
                      hintText: AppStrings.enterApprovalNotes(context), // âœ…
                      border: const OutlineInputBorder(),
                      contentPadding: const EdgeInsets.all(12),
                    ),
                    maxLines: 3,
                  ),
                  if (notesController.text.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F5392).withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color:
                                const Color(0xFF0F5392).withValues(alpha: 0.2)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.note,
                                  size: 14, color: Color(0xFF0F5392)),
                              SizedBox(width: 4),
                              Text(
                                'ظ…ظ„ط§ط­ط¸ط§طھظƒ:',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F5392),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            notesController.text,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(AppStrings.cancel(context)), // âœ…
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    if (notesController.text.length > 500) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content:
                              Text(AppStrings.notesTooLong(context)), // âœ…
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }
                    Navigator.pop(context, notesController.text);
                  },
                  child: Text(AppStrings.confirmApproval(context)), // âœ…
                ),
              ],
            );
          },
        );
      },
    );

    if (result != null) {
      setState(() {
        _isApproving = true;
      });

      final success = await _viewModel.approveProvider(
        widget.providerId,
        notes: result.isNotEmpty ? result : null,
      );

      setState(() {
        _isApproving = false;
      });

      if (success && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    AppStrings.providerApproved(
                        context, widget.providerName), // âœ…
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
          ),
        );

        if (context.mounted) {
          Navigator.pop(context, true);
        }
      } else if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child:
                      Text(AppStrings.providerApprovalFailed(context)), // âœ…
                ),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );

        if (_viewModel.errorMessage != null) {
          await showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(AppStrings.errorDetails(context)), // âœ…
              content: Text(_viewModel.errorMessage!),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(AppStrings.ok(context)), // âœ…
                ),
              ],
            ),
          );
        }
      }
    }
  }

  Future<void> _downloadDocument(ProviderDocument document) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          content: Row(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(width: 16),
              Text(AppStrings.downloadingFile(context)), // âœ…
            ],
          ),
        ),
      );

      final adminService = AdminService();

      // ظ…ط­ط§ظˆظ„ط© 1: ط§ط³طھط®ط¯ط§ظ… ظ…ط³ط§ط± ط§ظ„ظ…ط³ط¤ظˆظ„
      try {
        final result = await adminService.downloadDocumentAsAdmin(document.id);

        if (result.success && result.data != null) {
          if (!mounted) return;
          Navigator.of(context).pop();

          final dir = await getApplicationDocumentsDirectory();
          final file = File('${dir.path}/${document.fileName}');
          await file.writeAsBytes(result.data!);

          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  AppStrings.fileDownloaded(context, document.fileName)), // âœ…
              backgroundColor: Colors.green,
            ),
          );

          await OpenFilex.open(file.path);
          return;
        }
      } catch (e) {
        // Best-effort: failure is intentionally ignored here.
      }

      // ظ…ط­ط§ظˆظ„ط© 2: ط§ط³طھط®ط¯ط§ظ… ظ…ط³ط§ط± ط§ظ„ظ…ط³طھط®ط¯ظ… ط§ظ„ط¹ط§ط¯ظٹ ظ…ط¹ ط§ظ„طھظˆظƒظ†
      try {
        // ط§ظ„ط­طµظˆظ„ ط¹ظ„ظ‰ ط§ظ„طھظˆظƒظ† ظ…ظ† storage
        final token = await Storage().getToken();

        if (token == null) {
          if (!mounted) return;
          throw Exception(AppStrings.tokenNotFound(context)); // âœ…
        }

        final dio = Dio();
        final response = await dio.get(
          '${AppConstants.baseUrl}/api/profile/documents/${document.id}/download',
          options: Options(
            responseType: ResponseType.bytes,
            headers: {
              'Authorization': 'Bearer $token',
              'Accept': 'application/octet-stream',
            },
          ),
        );

        if (response.statusCode == 200) {
          if (!mounted) return;
          Navigator.of(context).pop();

          final dir = await getApplicationDocumentsDirectory();
          final file = File('${dir.path}/${document.fileName}');
          await file.writeAsBytes(response.data as List<int>);

          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  AppStrings.fileDownloaded(context, document.fileName)), // âœ…
              backgroundColor: Colors.green,
            ),
          );

          await OpenFilex.open(file.path);
          return;
        }
      } catch (e) {
        // Best-effort: failure is intentionally ignored here.
      }

      // ظ…ط­ط§ظˆظ„ط© 3: ط§ط³طھط®ط¯ط§ظ… ط±ط§ط¨ط· ط§ظ„ط¹ط±ط¶ ط§ظ„ظ…ط¨ط§ط´ط±
      try {
        if (!mounted) return;
        Navigator.of(context).pop();

        // ظپطھط­ ط±ط§ط¨ط· ط§ظ„ط¹ط±ط¶ ظ…ط¨ط§ط´ط±ط©
        final viewUrl = '${AppConstants.baseUrl}/storage/${document.filePath}';

        if (await canLaunchUrl(Uri.parse(viewUrl))) {
          await launchUrl(
            Uri.parse(viewUrl),
            mode: LaunchMode.inAppBrowserView,
          );
          return;
        }
      } catch (e) {
        // Best-effort: failure is intentionally ignored here.
      }

      if (!mounted) return;
      throw Exception(AppStrings.allDownloadAttemptsFailed(context)); // âœ…
    } catch (e) {
      if (context.mounted) {
        if (!mounted) return;
        Navigator.of(context).pop();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('â‌Œ ${AppStrings.error(context)}: $e'), // âœ…
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _viewDocument(ProviderDocument document) async {
    try {
      // ظ…ط­ط§ظˆظ„ط© ظپطھط­ ط±ط§ط¨ط· ط§ظ„ط¹ط±ط¶ ط§ظ„ظ…ط¨ط§ط´ط±
      final viewUrl = '${AppConstants.baseUrl}/storage/${document.filePath}';

      if (await canLaunchUrl(Uri.parse(viewUrl))) {
        await launchUrl(
          Uri.parse(viewUrl),
          mode: LaunchMode.inAppBrowserView,
          webOnlyWindowName: '_blank',
        );
      } else {
        // ط¥ط°ط§ ظپط´ظ„طŒ ط­ط§ظˆظ„ ط§ظ„طھط­ظ…ظٹظ„
        await _downloadDocument(document);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppStrings.documentViewFailed(context)}: $e'), // âœ…
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _getDocumentIcon(String documentType, {double size = 24}) {
    IconData icon;
    Color color;

    switch (documentType) {
      case 'id_card':
        icon = Icons.badge;
        color = const Color(0xFF0F5392);
        break;
      case 'commercial_license':
        icon = Icons.business;
        color = Colors.green;
        break;
      case 'tax_card':
        icon = Icons.receipt;
        color = Colors.orange;
        break;
      case 'bank_statement':
        icon = Icons.account_balance;
        color = AppColors.primary;
        break;
      default:
        icon = Icons.description;
        color = Colors.grey;
    }

    return Icon(icon, color: color, size: size);
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String text;

    switch (status) {
      case 'approved':
        color = Colors.green;
        text = AppStrings.approved(context); // âœ…
        break;
      case 'rejected':
        color = Colors.red;
        text = AppStrings.rejected(context); // âœ…
        break;
      default:
        color = Colors.orange;
        text = AppStrings.pendingReview(context); // âœ…
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: Scaffold(
        backgroundColor: Colors.transparent, // âœ… ط¥ط¶ط§ظپط© ظ‡ط°ط§ ط§ظ„ط³ط·ط±
        appBar: AppBar(
          title: Text(
              '${AppStrings.documentsFor(context)}: ${widget.providerName}'), // âœ…
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => _loadDocuments(),
              tooltip: AppStrings.refresh(context), // âœ…
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () => _confirmLogout(context),
              tooltip: AppStrings.logout(context), // âœ…
            ),
          ],
        ),
        body: DashboardPageBackground(
          maxWidth: 1200,
          child: Consumer<PendingProvidersViewModel>(
            builder: (context, viewModel, child) {
              if (_isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (viewModel.errorMessage != null &&
                  viewModel.documents.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(
                        viewModel.errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => _loadDocuments(),
                        child: Text(AppStrings.retry(context)), // âœ…
                      ),
                    ],
                  ),
                );
              }

              if (viewModel.documents.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.folder_open,
                          size: 64, color: Colors.grey),
                      const SizedBox(height: 16),
                      Text(
                        AppStrings.noDocumentsUploaded(context), // âœ…
                        style:
                            const TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        AppStrings.providerNoDocuments(context), // âœ…
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                );
              }

              return Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    color: Colors.grey[50],
                    child: Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: _isApproving
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.check_circle, size: 20),
                            label: Text(
                              _isApproving
                                  ? AppStrings.approving(context)
                                  : AppStrings.approveProvider(context), // âœ…
                            ),
                            onPressed: _isApproving
                                ? null
                                : () => _approveProvider(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 15),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: viewModel.documents.length,
                      itemBuilder: (context, index) {
                        final document = viewModel.documents[index];
                        return _buildDocumentCard(document, context);
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildDocumentCard(ProviderDocument document, BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F5392).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: _getDocumentIcon(document.documentType),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        document.documentTypeText,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        document.fileName,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                _buildStatusBadge(document.status),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Chip(
                  label: Text(
                      '${(document.fileSize / 1024).toStringAsFixed(1)} KB'),
                  backgroundColor: Colors.grey[100],
                ),
                const SizedBox(width: 8),
                Chip(
                  label: Text(
                    '${document.createdAt.day}/${document.createdAt.month}/${document.createdAt.year}',
                  ),
                  backgroundColor: Colors.grey[100],
                ),
              ],
            ),
            if (document.notes != null && document.notes!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F5392).withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: const Color(0xFF0F5392).withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.note, size: 16, color: Color(0xFF0F5392)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${AppStrings.notes(context)}: ${document.notes!}', // âœ…
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF0F5392),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.visibility, size: 16),
                    label: Text(AppStrings.viewDocument(context)), // âœ…
                    onPressed: () => _viewDocument(document),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF0F5392)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.download, size: 16),
                    label: Text(AppStrings.download(context)), // âœ…
                    onPressed: () => _downloadDocument(document),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.info_outline, size: 16),
              label: Text(AppStrings.documentInfo(context)), // âœ…
              onPressed: () => _showDocumentInfo(document),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: Colors.orange.shade300),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDocumentInfo(ProviderDocument document) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(document.documentTypeText),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                '${AppStrings.fileName(context)}: ${document.fileName}'), // âœ…
            const SizedBox(height: 8),
            Text(
                '${AppStrings.fileSize(context)}: ${(document.fileSize / 1024).toStringAsFixed(1)} KB'), // âœ…
            const SizedBox(height: 8),
            Text(
                '${AppStrings.documentType(context)}: ${document.documentTypeText}'), // âœ…
            const SizedBox(height: 8),
            Text('${AppStrings.status(context)}: ${document.status}'), // âœ…
            if (document.notes != null && document.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('${AppStrings.notes(context)}: ${document.notes}'), // âœ…
            ],
            const SizedBox(height: 8),
            Text(
                '${AppStrings.uploadDate(context)}: ${document.createdAt.toString().substring(0, 10)}'), // âœ…
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppStrings.close(context)), // âœ…
          ),
          ElevatedButton(
            onPressed: () => _downloadDocument(document),
            child: Text(AppStrings.download(context)), // âœ…
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext parentContext) {
    showDialog(
      context: parentContext,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppStrings.confirmLogout(context)), // âœ…
        content: Text(AppStrings.confirmLogoutMessage(context)), // âœ…
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(AppStrings.cancel(context)), // âœ…
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await Storage().clearAll();
              if (!parentContext.mounted) return;
              parentContext.go('/login');
            },
            child: Text(
              AppStrings.logout(context), // âœ…
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
