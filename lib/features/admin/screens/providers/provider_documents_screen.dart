import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/pending_providers_viewmodel.dart';
import '../../models/provider_model.dart';

class ProviderDocumentsScreen extends StatefulWidget {
  final int providerId;
  final String providerName;

  const ProviderDocumentsScreen({
    super.key,
    required this.providerId,
    required this.providerName,
  });

  @override
  State<ProviderDocumentsScreen> createState() => _ProviderDocumentsScreenState();
}

class _ProviderDocumentsScreenState extends State<ProviderDocumentsScreen> {
  late PendingProvidersViewModel _viewModel;
  bool _isApproving = false;

  @override
  void initState() {
    super.initState();
    _viewModel = PendingProvidersViewModel();
    _loadDocuments();
  }

  Future<void> _loadDocuments() async {
    await _viewModel.loadProviderDocuments(widget.providerId);
  }

  Future<void> _approveProvider(BuildContext context) async {
    // التحقق من وجود وثائق كافية قبل الاعتماد
    final requiredDocumentsCount = 2; // الحد الأدنى من الوثائق المطلوبة

    // عرض تحذير إذا كانت الوثائق غير كافية
    if (_viewModel.documents.length < requiredDocumentsCount) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.warning, color: Colors.orange),
              SizedBox(width: 8),
              Text('وثائق غير كافية'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('لا يمكن اعتماد المزود للأسباب التالية:'),
              const SizedBox(height: 12),

              // الوثائق المطلوبة
              _buildRequirementItem(
                'الوثائق المطلوبة',
                'يجب رفع وثائق كافية قبل الاعتماد',
              ),

              const SizedBox(height: 8),

              // تعداد الوثائق
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    _buildDocumentStatus(
                      'عدد الوثائق المرفوعة',
                      '${_viewModel.documents.length} وثيقة',
                      _viewModel.documents.length >= requiredDocumentsCount
                          ? Colors.green
                          : Colors.red,
                    ),
                    const SizedBox(height: 8),
                    _buildDocumentStatus(
                      'الحد الأدنى المطلوب',
                      '$requiredDocumentsCount وثيقة',
                      Colors.blue,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // أنواع الوثائق المرفوعة
              if (_viewModel.documents.isNotEmpty) ...[
                const Text(
                  'الوثائق المرفوعة:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ..._viewModel.documents.map((doc) =>
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text(
                        '• ${doc.documentTypeText}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    )
                ).toList(),
              ],

              const SizedBox(height: 16),

              // رسالة إرشادية
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'يجب على المزود رفع وثائق كافية مثل:\n- بطاقة هوية\n- سجل تجاري\n- بطاقة ضريبية',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.blue,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('حسناً'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _showApproveConfirmationDialog(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
              child: const Text('مع ذلك، تابع الاعتماد'),
            ),
          ],
        ),
      );
      return;
    }

    // إذا كانت الوثائق كافية، تابع مع الاعتماد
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
            color: color.withOpacity(0.1),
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
              title: const Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green),
                  SizedBox(width: 8),
                  Text('اعتماد المزود'),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'هل أنت متأكد من اعتماد المزود "${widget.providerName}"؟',
                    style: const TextStyle(fontSize: 16),
                  ),

                  const SizedBox(height: 16),

                  // عرض ملخص الوثائق
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green.withOpacity(0.3)),
                    ),
                    child: Column(
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.verified, size: 16, color: Colors.green),
                            SizedBox(width: 8),
                            Text(
                              'الوثائق كافية',
                              style: TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'تم رفع ${_viewModel.documents.length} وثيقة',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),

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
                    onChanged: (value) {
                      setState(() {}); // تحديث واجهة المستخدم
                    },
                  ),

                  // عرض الملاحظات المضافة
                  if (notesController.text.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.blue.withOpacity(0.2)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.note, size: 14, color: Colors.blue),
                              SizedBox(width: 4),
                              Text(
                                'ملاحظاتك:',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue,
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
                  child: const Text('إلغاء'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    if (notesController.text.length > 500) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('الملاحظات طويلة جداً (الحد الأقصى 500 حرف)'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }
                    Navigator.pop(context, notesController.text);
                  },
                  child: const Text('تأكيد الاعتماد'),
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
                    'تم اعتماد المزود "${widget.providerName}" بنجاح',
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
          ),
        );

        // العودة للشاشة السابقة
        if (context.mounted) {
          Navigator.pop(context, true);
        }
      } else if (context.mounted) {
        // عرض رسالة الخطأ
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.error, color: Colors.white),
                SizedBox(width: 8),
                Expanded(
                  child: Text('فشل في اعتماد المزود'),
                ),
              ],
            ),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );

        // يمكنك عرض تفاصيل الخطأ إذا كانت متاحة
        if (_viewModel.errorMessage != null) {
          await showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('تفاصيل الخطأ'),
              content: Text(_viewModel.errorMessage!),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('حسناً'),
                ),
              ],
            ),
          );
        }
      }
    }
  }
  Future<void> _downloadDocument(ProviderDocument document) async {
    // TODO: Implement document download
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('جاري تحميل ${document.fileName}...'),
      ),
    );
  }

  Future<void> _viewDocument(ProviderDocument document) async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(document.documentTypeText),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _getDocumentIcon(document.documentType, size: 80),
              const SizedBox(height: 16),
              Text(
                document.fileName,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text('الحجم: ${(document.fileSize / 1024).toStringAsFixed(1)} KB'),
              const SizedBox(height: 8),
              if (document.notes != null)
                Text(
                  'ملاحظات: ${document.notes!}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontStyle: FontStyle.italic,
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إغلاق'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _downloadDocument(document);
              },
              child: const Text('تحميل'),
            ),
          ],
        );
      },
    );
  }

  Widget _getDocumentIcon(String documentType, {double size = 24}) {
    IconData icon;
    Color color;

    switch (documentType) {
      case 'id_card':
        icon = Icons.badge;
        color = Colors.blue;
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
        color = Colors.purple;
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
        text = 'مقبول';
        break;
      case 'rejected':
        color = Colors.red;
        text = 'مرفوض';
        break;
      default:
        color = Colors.orange;
        text = 'قيد المراجعة';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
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
        appBar: AppBar(
          title: Text('مستندات: ${widget.providerName}'),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => _loadDocuments(),
              tooltip: 'تحديث',
            ),
          ],
        ),
        body: Consumer<PendingProvidersViewModel>(
          builder: (context, viewModel, child) {
            if (viewModel.isLoading && viewModel.documents.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            if (viewModel.errorMessage != null && viewModel.documents.isEmpty) {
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
                      child: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              );
            }

            if (viewModel.documents.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.folder_open, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text(
                      'لا توجد مستندات مرفوعة',
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'المزود لم يرفع أي مستندات بعد',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: [
                // زر الاعتماد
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
                            _isApproving ? 'جاري الاعتماد...' : 'اعتماد المزود',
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

                // قائمة المستندات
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
                    color: Colors.blue.withOpacity(0.1),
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

            // معلومات المستند
            Row(
              children: [
                Chip(
                  label: Text('${(document.fileSize / 1024).toStringAsFixed(1)} KB'),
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
                  color: Colors.blue.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.note, size: 16, color: Colors.blue),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'ملاحظات: ${document.notes!}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.blueGrey,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 12),

            // أزرار الإجراءات
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.visibility, size: 16),
                    label: const Text('عرض المستند'),
                    onPressed: () => _viewDocument(document),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.blue.shade300),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.download, size: 16),
                    label: const Text('تحميل'),
                    onPressed: () => _downloadDocument(document),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}