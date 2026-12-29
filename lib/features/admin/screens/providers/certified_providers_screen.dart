import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:tenders_platform/core/constants/strings.dart'; // ✅ إضافة
import 'package:tenders_platform/core/utils/storage.dart';
import 'package:tenders_platform/features/admin/viewmodels/certified_providers_viewmodel.dart';
import 'package:tenders_platform/shared/widgets/empty_state.dart';
import 'package:tenders_platform/shared/widgets/layout/dashboard_page_background.dart';

class CertifiedProvidersScreen extends StatefulWidget {
  const CertifiedProvidersScreen({super.key});

  @override
  State<CertifiedProvidersScreen> createState() =>
      _CertifiedProvidersScreenState();
}

class _CertifiedProvidersScreenState extends State<CertifiedProvidersScreen> {
  late CertifiedProvidersViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = CertifiedProvidersViewModel();
    _loadProviders();
  }

  Future<void> _loadProviders() async {
    await _viewModel.fetchCertifiedProviders();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: Scaffold(
        backgroundColor: Colors.transparent, // ✅ إضافة هذا الس
        appBar: AppBar(
          title: Text(AppStrings.certifiedProviders(context)), // ✅
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => _loadProviders(),
              tooltip: AppStrings.refresh(context), // ✅
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () => _confirmLogout(context),
              tooltip: AppStrings.logout(context), // ✅
            ),
          ],
        ),
        body: DashboardPageBackground(
          maxWidth: 1200,
          child: Consumer<CertifiedProvidersViewModel>(
            builder: (context, vm, _) {
              if (vm.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (vm.errorMessage != null) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(
                        vm.errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => _loadProviders(),
                        child: Text(AppStrings.retry(context)), // ✅
                      ),
                    ],
                  ),
                );
              }

              if (vm.certifiedProviders.isEmpty) {
                return EmptyState(
                  icon: Icons.verified_outlined,
                  title: AppStrings.noCertifiedProviders(context), // ✅
                  subtitle: AppStrings.noCertifiedProvidersYet(context), // ✅
                );
              }

              return RefreshIndicator(
                onRefresh: () async => await _loadProviders(),
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: vm.certifiedProviders.length,
                  itemBuilder: (context, index) {
                    final provider = vm.certifiedProviders[index];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(
                          provider['business_name'] ??
                              provider['name'] ??
                              AppStrings.unknown(context), // ✅
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (provider['name'] != null)
                              Text(provider['name']),
                            Text(provider['email'] ?? ''),
                            if (provider['phone'] != null &&
                                provider['phone'].isNotEmpty)
                              Text(provider['phone']),
                            if (provider['specialization'] != null &&
                                provider['specialization'].isNotEmpty)
                              Text(
                                '${AppStrings.specialization(context)}: ${provider['specialization']}', // ✅
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.grey),
                              ),
                            if (provider['certification_date'] != null)
                              Text(
                                '${AppStrings.certificationDate(context)}: ${provider['certification_date']}', // ✅
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.green),
                              ),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.cancel, color: Colors.red),
                          tooltip:
                              AppStrings.revokeCertification(context), // ✅
                          onPressed: () {
                            final providerId =
                                provider['id'] ?? provider['user_id'];
                            if (providerId != null) {
                              _showRevokeDialog(context, providerId);
                            }
                          },
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _showRevokeDialog(BuildContext context, int providerId) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(AppStrings.revokeCertification(context)), // ✅
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppStrings.revokeCertificationMessage(context)), // ✅
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: AppStrings.revocationReason(context), // ✅
                border: const OutlineInputBorder(),
                contentPadding: const EdgeInsets.all(12),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            child: Text(AppStrings.cancel(context)), // ✅
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: Text(AppStrings.confirm(context)), // ✅
            onPressed: () {
              final vm = context.read<CertifiedProvidersViewModel>();
              vm.revokeCertification(
                providerId: providerId,
                reason: controller.text.isEmpty
                    ? AppStrings.revokedByAdmin(context) // ✅
                    : controller.text,
              );
              Navigator.pop(context);

              // إظهار رسالة نجاح
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content:
                      Text(AppStrings.certificationRevoked(context)), // ✅
                  backgroundColor: Colors.green,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext parentContext) {
    showDialog(
      context: parentContext,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppStrings.confirmLogout(context)), // ✅
        content: Text(AppStrings.confirmLogoutMessage(context)), // ✅
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(AppStrings.cancel(context)), // ✅
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await Storage().clearAll();
              if (!parentContext.mounted) return;
              parentContext.go('/login');
            },
            child: Text(
              AppStrings.logout(context), // ✅
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
