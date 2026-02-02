import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tenders_platform/features/admin/screens/providers/provider_documents_screen.dart';
import '../../viewmodels/pending_providers_viewmodel.dart';
import '../../models/provider_model.dart';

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
        appBar: AppBar(
          title: const Text('المزودون بانتظار المراجعة'),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => _viewModel.loadPendingProviders(refresh: true),
              tooltip: 'تحديث القائمة',
            ),
            IconButton(
              icon: const Icon(Icons.info_outline),
              onPressed: _showInstructions,
              tooltip: 'تعليمات',
            ),
          ],
        ),
        body: Consumer<PendingProvidersViewModel>(
          builder: (context, viewModel, child) {
            // حالة التحميل
            if (viewModel.isLoading && viewModel.providers.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text(
                      'جاري تحميل بيانات المزودين...',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              );
            }

            // حالة الخطأ
            if (viewModel.errorMessage != null && viewModel.providers.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        viewModel.errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red, fontSize: 16),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.refresh),
                      label: const Text('إعادة المحاولة'),
                      onPressed: () => viewModel.loadPendingProviders(refresh: true),
                    ),
                    const SizedBox(height: 12),
                    TextButton.icon(
                      icon: const Icon(Icons.help_outline),
                      label: const Text('مساعدة'),
                      onPressed: _showInstructions,
                    ),
                  ],
                ),
              );
            }

            // حالة عدم وجود مزودين
            if (viewModel.providers.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.check_circle, size: 80, color: Colors.green),
                    const SizedBox(height: 20),
                    const Text(
                      'لا توجد طلبات مراجعة حالياً',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'جميع المزودين تمت مراجعتهم',
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.refresh),
                      label: const Text('تحديث القائمة'),
                      onPressed: () => viewModel.loadPendingProviders(refresh: true),
                    ),
                  ],
                ),
              );
            }

            // إحصائيات
            final stats = viewModel.getStats();

            return Column(
              children: [
                // شريط الإحصائيات
                Container(
                  padding: const EdgeInsets.all(12),
                  color: Colors.grey[50],
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem(
                        icon: Icons.person_outline,
                        value: '${viewModel.providers.length}',
                        label: 'المزودين',
                        color: Colors.blue,
                      ),
                      _buildStatItem(
                        icon: Icons.description,
                        value: stats['has_documents'] ? '✓' : '✗',
                        label: 'مستندات',
                        color: stats['has_documents'] ? Colors.green : Colors.orange,
                      ),
                      _buildStatItem(
                        icon: Icons.today,
                        value: '${stats['new_today']}',
                        label: 'جدد اليوم',
                        color: Colors.purple,
                      ),
                    ],
                  ),
                ),

                // قائمة المزودين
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
        floatingActionButton: Consumer<PendingProvidersViewModel>(
          builder: (context, viewModel, child) {
            if (viewModel.providers.isNotEmpty) {
              return FloatingActionButton.extended(
                icon: const Icon(Icons.refresh),
                label: const Text('تحديث'),
                onPressed: () => viewModel.loadPendingProviders(refresh: true),
                backgroundColor: Colors.blue,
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
            color: color.withOpacity(0.1),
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
    final viewModel = Provider.of<PendingProvidersViewModel>(context, listen: true);
    final documentsCount = viewModel.getDocumentsCountForProvider(provider.id);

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
            // رأس البطاقة
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.business_center, color: Colors.blue),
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
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.orange.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.access_time, size: 14, color: Colors.orange),
                      const SizedBox(width: 4),
                      const Text(
                        'قيد المراجعة',
                        style: TextStyle(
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

            // معلومات المزود
            _buildInfoRow(
              icon: Icons.email,
              label: 'البريد الإلكتروني:',
              value: provider.email,
            ),
            _buildInfoRow(
              icon: Icons.phone,
              label: 'رقم الهاتف:',
              value: provider.phone,
            ),
            if (provider.specialization != null && provider.specialization!.isNotEmpty)
              _buildInfoRow(
                icon: Icons.category,
                label: 'التخصص:',
                value: provider.specialization!,
              ),
            _buildInfoRow(
              icon: Icons.description,
              label: 'عدد المستندات:',
              value: _formatDocumentCount(documentsCount), // استخدم القيمة الفعلية
            ),
            _buildInfoRow(
              icon: Icons.calendar_today,
              label: 'تاريخ التسجيل:',
              value: _formatDate(provider.createdAt),
            ),

            const SizedBox(height: 16),
            const Divider(),

            // أزرار الإجراءات
            Column(
              children: [
                // صف الأزرار الأول
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.description, size: 18),
                        label: Text(documentsCount > 0 ? 'عرض المستندات' : 'التحقق من المستندات'),
                        onPressed: () => _viewDocuments(provider, context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.blue,
                          side: BorderSide(color: Colors.blue.shade300),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.check_circle, size: 18),
                        label: const Text('اعتماد المزود'),
                        onPressed: () => _approveProvider(provider, context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // زر الرفض
                OutlinedButton.icon(
                  icon: const Icon(Icons.cancel, size: 18),
                  label: const Text('رفض الطلب'),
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

  String _formatDocumentCount(int count) {
    if (count == 0) {
      return 'جاري التحقق...';
    } else if (count == 1) {
      return 'مستند واحد';
    } else if (count == 2) {
      return 'مستندان';
    } else if (count <= 10) {
      return '$count مستندات';
    } else {
      return '$count مستند';
    }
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

  Future<void> _viewDocuments(PendingProvider provider, BuildContext context) async {
    print('📄 عرض مستندات المزود: ${provider.businessName} (ID: ${provider.id})');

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
      // Refresh list if provider was approved from documents screen
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم تحديث القائمة'),
          duration: Duration(seconds: 2),
        ),
      );
      _viewModel.loadPendingProviders(refresh: true);
    }
  }

  Future<void> _approveProvider(PendingProvider provider, BuildContext context) async {
    print('✅ محاولة اعتماد المزود: ${provider.businessName} (ID: ${provider.id})');

    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        final TextEditingController notesController = TextEditingController();
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green),
              SizedBox(width: 8),
              Text('اعتماد المزود'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('هل أنت متأكد من اعتماد المزود "${provider.businessName}"؟'),
              const SizedBox(height: 16),
              const Text(
                'ملاحظات إضافية (اختياري):',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: notesController,
                decoration: const InputDecoration(
                  hintText: 'أدخل ملاحظات حول الاعتماد...',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.all(12),
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                print('❌ إلغاء اعتماد المزود');
                Navigator.pop(context);
              },
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                print('📝 اعتماد المزود مع الملاحظات: ${notesController.text}');
                Navigator.pop(context, notesController.text);
              },
              child: const Text('اعتماد المزود'),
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
            content: Text('تم اعتماد المزود "${provider.businessName}" بنجاح'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('فشل في اعتماد المزود'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _rejectProvider(PendingProvider provider, BuildContext context) async {
    print('❌ محاولة رفض المزود: ${provider.businessName} (ID: ${provider.id})');

    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        final TextEditingController reasonController = TextEditingController();
        bool isValid = false;

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Row(
                children: [
                  Icon(Icons.cancel, color: Colors.red),
                  SizedBox(width: 8),
                  Text('رفض طلب المزود'),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('يرجى تحديد سبب رفض طلب المزود "${provider.businessName}":'),
                  const SizedBox(height: 16),
                  TextField(
                    controller: reasonController,
                    decoration: InputDecoration(
                      hintText: 'أدخل سبب الرفض...',
                      border: const OutlineInputBorder(),
                      contentPadding: const EdgeInsets.all(12),
                      errorText: !isValid && reasonController.text.isEmpty
                          ? 'هذا الحقل مطلوب'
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
                    print('❌ إلغاء رفض المزود');
                    Navigator.pop(context);
                  },
                  child: const Text('إلغاء'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: !isValid
                      ? null
                      : () {
                    print('📝 رفض المزود بالسبب: ${reasonController.text}');
                    Navigator.pop(context, reasonController.text);
                  },
                  child: const Text('رفض المزود'),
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
            content: Text('تم رفض طلب المزود "${provider.businessName}"'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('فشل في رفض المزود'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _showInstructions() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.help_outline, color: Colors.blue),
            SizedBox(width: 8),
            Text('تعليمات المراجعة'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInstructionItem(
              '1. عرض المستندات',
              'انقر على "عرض المستندات" لمراجعة أوراق المزود القانونية',
            ),
            const SizedBox(height: 12),
            _buildInstructionItem(
              '2. اعتماد المزود',
              'بعد التأكد من صحة المستندات، انقر على "اعتماد المزود"',
            ),
            const SizedBox(height: 12),
            _buildInstructionItem(
              '3. رفض الطلب',
              'إذا كانت المستندات غير كاملة أو غير صحيحة، انقر على "رفض الطلب"',
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'ملاحظة: بعد الاعتماد، سيتم نقل المزود إلى قائمة "المزودين المعتمدين"',
                style: TextStyle(color: Colors.blue),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('حسناً'),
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
            color: Colors.blue,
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
}