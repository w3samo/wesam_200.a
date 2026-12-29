import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/strings.dart'; // âœ… ط¥ط¶ط§ظپط©
import 'package:tenders_platform/features/admin/screens/providers/provider_documents_screen.dart';
import 'package:tenders_platform/core/utils/storage.dart';
import '../../viewmodels/pending_providers_viewmodel.dart';
import '../../models/provider_model.dart';
import 'package:tenders_platform/shared/widgets/layout/dashboard_page_background.dart';

class PendingProvidersScreen extends StatefulWidget {
  const PendingProvidersScreen({super.key});

  @override
  State<PendingProvidersScreen> createState() => _PendingProvidersScreenState();
}

class _PendingProvidersScreenState extends State<PendingProvidersScreen> {
  late PendingProvidersViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = PendingProvidersViewModel();
    _viewModel.loadPendingProviders();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: Scaffold(
        backgroundColor: Colors.transparent, // âœ… ط¥ط¶ط§ظپط© ظ‡ط°ط§ ط§ظ„ط³ط·ط±
        appBar: AppBar(
          title: Text(AppStrings.pendingProviders(context)), // âœ…
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => _viewModel.loadPendingProviders(refresh: true),
              tooltip: AppStrings.refreshList(context), // âœ…
            ),
            IconButton(
              icon: const Icon(Icons.info_outline),
              onPressed: _showInstructions,
              tooltip: AppStrings.instructions(context), // âœ…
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
              if (viewModel.isLoading && viewModel.providers.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 16),
                      Text(
                        AppStrings.loadingData(context),
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                );
              }

              if (viewModel.errorMessage != null &&
                  viewModel.providers.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          viewModel.errorMessage!,
                          textAlign: TextAlign.center,
                          style:
                              const TextStyle(color: Colors.red, fontSize: 16),
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.refresh),
                        label: Text(AppStrings.retry(context)), // âœ…
                        onPressed: () =>
                            viewModel.loadPendingProviders(refresh: true),
                      ),
                    ],
                  ),
                );
              }

              if (viewModel.providers.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.check_circle,
                          size: 80, color: Colors.green),
                      const SizedBox(height: 20),
                      Text(
                        AppStrings.noPendingRequests(context), // âœ…
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        AppStrings.allProvidersReviewed(context), // âœ…
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.refresh),
                        label: Text(AppStrings.refreshList(context)), // âœ…
                        onPressed: () =>
                            viewModel.loadPendingProviders(refresh: true),
                      ),
                    ],
                  ),
                );
              }

              return Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    color: Colors.grey[50],
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem(
                          icon: Icons.person_outline,
                          value: '${viewModel.providers.length}',
                          label: AppStrings.providers(context), // âœ…
                          color: const Color(0xFF0F5392),
                        ),
                        _buildStatItem(
                          icon: Icons.description,
                          value: viewModel.getDocumentsStats(),
                          label: AppStrings.sufficientDocuments(context), // âœ…
                          color: Colors.green,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () async {
                        await viewModel.loadPendingProviders(refresh: true);
                      },
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: viewModel.providers.length,
                        itemBuilder: (context, index) {
                          final provider = viewModel.providers[index];
                          return _buildProviderCard(provider, context);
                        },
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        floatingActionButton: Consumer<PendingProvidersViewModel>(
          builder: (context, viewModel, child) {
            if (viewModel.providers.isNotEmpty) {
              return FloatingActionButton.extended(
                icon: const Icon(Icons.refresh),
                label: Text(AppStrings.refresh(context)), // âœ…
                onPressed: () => viewModel.loadPendingProviders(refresh: true),
                backgroundColor: const Color(0xFF0F5392),
                foregroundColor: Colors.white,
              );
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildProviderCard(PendingProvider provider, BuildContext context) {
    final documentsCount = _viewModel.getDocumentsCountForProvider(provider.id);
    final hasEnoughDocuments = documentsCount >= 2;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F5392).withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.business_center,
                      color: Color(0xFF0F5392)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        provider.businessName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        provider.name,
                        style: const TextStyle(color: Colors.grey),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: Colors.orange.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.access_time,
                          size: 14, color: Colors.orange),
                      const SizedBox(width: 4),
                      Text(
                        AppStrings.pending(context), // âœ…
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
              icon: Icons.email,
              label: '${AppStrings.email(context)}:', // âœ…
              value: provider.email,
            ),
            _buildInfoRow(
              icon: Icons.phone,
              label: '${AppStrings.phoneNumber(context)}:', // âœ…
              value: provider.phone,
            ),
            if (provider.specialization != null &&
                provider.specialization!.isNotEmpty)
              _buildInfoRow(
                icon: Icons.category,
                label: '${AppStrings.specialization(context)}:', // âœ…
                value: provider.specialization!,
              ),
            _buildInfoRow(
              icon: Icons.description,
              label: '${AppStrings.documentsCount(context)}:', // âœ…
              value: '$documentsCount ${hasEnoughDocuments ? '✓' : '✗'}',
            ),
            _buildInfoRow(
              icon: Icons.calendar_today,
              label: '${AppStrings.registrationDate(context)}:', // âœ…
              value: _formatDate(provider.createdAt),
            ),
            const SizedBox(height: 16),
            const Divider(),
            Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.description, size: 18),
                        label: Text(documentsCount > 0
                            ? '${AppStrings.viewDocuments(context)} ($documentsCount)'
                            : AppStrings.noDocuments(context)), // âœ…
                        onPressed: () => _viewDocuments(provider, context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: documentsCount > 0
                              ? const Color(0xFF0F5392)
                              : Colors.grey,
                          side: BorderSide(
                              color: documentsCount > 0
                                  ? const Color(0xFF0F5392)
                                  : Colors.grey.shade300),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.check_circle, size: 18),
                        label: Text(AppStrings.approveProvider(context)), // âœ…
                        onPressed: !hasEnoughDocuments
                            ? null
                            : () => _approveProvider(provider, context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              hasEnoughDocuments ? Colors.green : Colors.grey,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  icon: const Icon(Icons.cancel, size: 18),
                  label: Text(AppStrings.rejectRequest(context)), // âœ…
                  onPressed: () => _rejectProvider(provider, context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    minimumSize: const Size.fromHeight(45),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            alignment: Alignment.center,
            child: Icon(icon, size: 18, color: Colors.grey),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _viewDocuments(
      PendingProvider provider, BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProviderDocumentsScreen(
          providerId: provider.id,
          providerName: provider.businessName,
        ),
      ),
    );

    if (result == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.listUpdated(context)), // âœ…
          duration: const Duration(seconds: 2),
        ),
      );
      _viewModel.loadPendingProviders(refresh: true);
    }
  }

  Future<void> _approveProvider(
      PendingProvider provider, BuildContext context) async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        final TextEditingController notesController = TextEditingController();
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
            children: [
              Text(AppStrings.confirmApproveProvider(
                  context, provider.businessName)), // âœ…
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
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(AppStrings.cancel(context)), // âœ…
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(context, notesController.text);
              },
              child: Text(AppStrings.approve(context)), // âœ…
            ),
          ],
        );
      },
    );

    if (result != null) {
      final success = await _viewModel.approveProvider(
        provider.id,
        notes: result.isNotEmpty ? result : null,
      );

      if (success && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.providerApproved(
                context, provider.businessName)), // âœ…
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.providerApprovalFailed(context)), // âœ…
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _rejectProvider(
      PendingProvider provider, BuildContext context) async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        final TextEditingController reasonController = TextEditingController();
        bool isValid = false;

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Row(
                children: [
                  const Icon(Icons.cancel, color: Colors.red),
                  const SizedBox(width: 8),
                  Text(AppStrings.rejectProviderRequest(context)), // âœ…
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(AppStrings.confirmRejectProvider(
                      context, provider.businessName)), // âœ…
                  const SizedBox(height: 16),
                  TextField(
                    controller: reasonController,
                    decoration: InputDecoration(
                      hintText: AppStrings.rejectionReason(context), // âœ…
                      border: const OutlineInputBorder(),
                      contentPadding: const EdgeInsets.all(12),
                      errorText: !isValid && reasonController.text.isEmpty
                          ? AppStrings.reasonRequired(context) // âœ…
                          : null,
                    ),
                    maxLines: 4,
                    onChanged: (value) {
                      setState(() {
                        isValid = value.trim().isNotEmpty;
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text(AppStrings.cancel(context)), // âœ…
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: !isValid
                      ? null
                      : () {
                          Navigator.pop(context, reasonController.text);
                        },
                  child: Text(AppStrings.reject(context)), // âœ…
                ),
              ],
            );
          },
        );
      },
    );

    if (result != null) {
      final success = await _viewModel.rejectProvider(provider.id, result);

      if (success && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.providerRejected(
                context, provider.businessName)), // âœ…
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.providerRejectionFailed(context)), // âœ…
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _showInstructions() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.help_outline, color: Color(0xFF0F5392)),
            const SizedBox(width: 8),
            Text(AppStrings.reviewInstructions(context)), // âœ…
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInstructionItem(
              '1. ${AppStrings.viewDocuments(context)}',
              AppStrings.viewDocumentsInstruction(context), // âœ…
            ),
            const SizedBox(height: 12),
            _buildInstructionItem(
              '2. ${AppStrings.approveProvider(context)}',
              AppStrings.approveProviderInstruction(context), // âœ…
            ),
            const SizedBox(height: 12),
            _buildInstructionItem(
              '3. ${AppStrings.rejectRequest(context)}',
              AppStrings.rejectRequestInstruction(context), // âœ…
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF0F5392).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                AppStrings.documentsRequiredNote(context), // âœ…
                style: const TextStyle(color: Color(0xFF0F5392)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppStrings.ok(context)), // âœ…
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionItem(String title, String description) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F5392),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          description,
          style: const TextStyle(color: Colors.grey),
        ),
      ],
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
