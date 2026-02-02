import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/features/admin/viewmodels/certified_providers_viewmodel.dart';
import 'package:tenders_platform/shared/widgets/empty_state.dart';

class CertifiedProvidersScreen extends StatefulWidget {
  const CertifiedProvidersScreen({super.key});

  @override
  State<CertifiedProvidersScreen> createState() =>
      _CertifiedProvidersScreenState();
}

class _CertifiedProvidersScreenState
    extends State<CertifiedProvidersScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<CertifiedProvidersViewModel>().fetchCertifiedProviders();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('المزوّدون المعتمدون'),
      ),
      body: Consumer<CertifiedProvidersViewModel>(
        builder: (context, vm, _) {
          if (vm.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (vm.certifiedProviders.isEmpty) {
            return const EmptyState(
              icon: Icons.verified_outlined,
              title: 'لا يوجد مزوّدون معتمدون',
              subtitle: 'لم يتم اعتماد أي مزوّد حتى الآن',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: vm.certifiedProviders.length,
            itemBuilder: (context, index) {
              final provider = vm.certifiedProviders[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text(provider['name'] ?? '—'),
                  subtitle: Text(provider['email'] ?? ''),
                  trailing: IconButton(
                    icon: const Icon(Icons.cancel, color: Colors.red),
                    onPressed: () {
                      _showRevokeDialog(
                        context,
                        provider['id'],
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showRevokeDialog(BuildContext context, int providerId) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('إلغاء الاعتماد'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'سبب الإلغاء',
          ),
        ),
        actions: [
          TextButton(
            child: const Text('إلغاء'),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('تأكيد'),
            onPressed: () {
              context.read<CertifiedProvidersViewModel>().revokeCertification(
                providerId: providerId,
                reason: controller.text.isEmpty
                    ? 'تم الإلغاء من قبل الإدارة'
                    : controller.text,
              );
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
