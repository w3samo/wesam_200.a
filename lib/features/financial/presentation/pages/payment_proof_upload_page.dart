import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/constants/strings.dart'; // ✅ إضافة
import 'package:tenders_platform/core/services/financial_service.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';
import 'package:tenders_platform/shared/widgets/layout/dashboard_page_background.dart';

class PaymentProofUploadPage extends StatefulWidget {
  final int tenderId;
  final String tenderTitle;

  const PaymentProofUploadPage({
    super.key,
    required this.tenderId,
    required this.tenderTitle,
  });

  @override
  State<PaymentProofUploadPage> createState() => _PaymentProofUploadPageState();
}

class _PaymentProofUploadPageState extends State<PaymentProofUploadPage> {
  final FinancialService _financialService = FinancialService();
  final ImagePicker _picker = ImagePicker();

  File? _receiptImage;
  Uint8List? _imageBytes;
  bool _isLoading = false;
  bool _isSuccess = false;

  // Controllers
  late TextEditingController _bankController;
  late TextEditingController _notesController;
  bool _didInitLocalizedDefaults = false;

  @override
  void initState() {
    super.initState();
    _bankController = TextEditingController(
      text: 'REF-${DateTime.now().millisecondsSinceEpoch}',
    );
    _notesController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didInitLocalizedDefaults) return;

    _notesController.text =
        '${AppStrings.bankTransfer(context)} ${DateFormat('yyyy-MM-dd').format(DateTime.now())}';
    _didInitLocalizedDefaults = true;
  }

  @override
  void dispose() {
    _bankController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image != null) {
        if (kIsWeb) {
          final bytes = await image.readAsBytes();
          setState(() {
            _imageBytes = bytes;
            _receiptImage = null;
          });
        } else {
          setState(() {
            _receiptImage = File(image.path);
            _imageBytes = null;
          });
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppStrings.errorSelectingImage(context)}: $e'), // ✅
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _uploadProof() async {
    if (_receiptImage == null && _imageBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.selectImageFirst(context)), // ✅
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final result = kIsWeb && _imageBytes != null
          ? await _financialService.uploadPaymentProofWeb(
              tenderId: widget.tenderId,
              imageBytes: _imageBytes!,
              bankReference: _bankController.text,
              notes: _notesController.text,
            )
          : await _financialService.uploadPaymentProof(
              tenderId: widget.tenderId,
              receiptImage: _receiptImage!,
              bankReference: _bankController.text,
              notes: _notesController.text,
            );

      setState(() {
        _isLoading = false;
      });

      if ((result as Map).containsKey('success') && result['success'] == true) {
        setState(() {
          _isSuccess = true;
        });

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.receiptUploaded(context)), // ✅
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );

        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) Navigator.of(context).pop(true);
        });
      } else {
        if (!mounted) return;
        throw Exception(
            result['message'] ?? AppStrings.receiptUploadFailed(context)); // ✅
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppStrings.errorUploading(context)}: $e'), // ✅
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Widget _buildImagePreview() {
    final hasImage = (_receiptImage != null) || (_imageBytes != null);

    if (!hasImage) {
      return Container(
        width: double.infinity,
        height: 200,
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.image, size: 50, color: Colors.grey[400]),
            const SizedBox(height: 8),
            Text(
              AppStrings.noImageSelected(context), // ✅
              style: TextStyle(color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    if (kIsWeb && _imageBytes != null) {
      return Container(
        width: double.infinity,
        height: 200,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.memory(
            _imageBytes!,
            fit: BoxFit.cover,
          ),
        ),
      );
    } else if (!kIsWeb && _receiptImage != null) {
      return Container(
        width: double.infinity,
        height: 200,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.file(
            _receiptImage!,
            fit: BoxFit.cover,
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      height: 200,
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error, size: 50, color: Colors.orange),
          const SizedBox(height: 8),
          Text(
            AppStrings.errorLoadingImage(context), // ✅
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: AppStrings.uploadReceipt(context), // ✅
        showBackButton: true,
      ),
      body: DashboardPageBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 860),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // معلومات المناقصة
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.tenderTitle,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F5392),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${AppStrings.tenderNumber(context)}: #${widget.tenderId}', // ✅
                              style: TextStyle(
                                color: Colors.grey[700],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // إرشادات
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F5392),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFF0F5392)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.info, color: Colors.white),
                              const SizedBox(width: 8),
                              Text(
                                AppStrings.importantInfo(context), // ✅
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '• ${AppStrings.receiptInfo1(context)}\n'
                            '• ${AppStrings.receiptInfo2(context)}\n'
                            '• ${AppStrings.receiptInfo3(context)}\n'
                            '• ${AppStrings.receiptInfo4(context)}', // ✅
                            style: const TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // حقل المرجع البنكي
                    TextFormField(
                      controller: _bankController,
                      decoration: InputDecoration(
                        labelText: AppStrings.bankReference(context), // ✅
                        hintText: AppStrings.bankReferenceHint(context), // ✅
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.receipt),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // حقل الملاحظات
                    TextFormField(
                      controller: _notesController,
                      decoration: InputDecoration(
                        labelText: AppStrings.notes(context), // ✅
                        hintText: AppStrings.notesHint(context), // ✅
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.note),
                      ),
                      maxLines: 3,
                    ),

                    const SizedBox(height: 24),

                    // عنوان قسم الصورة
                    Row(
                      children: [
                        const Icon(Icons.photo, color: Color(0xFF0F5392)),
                        const SizedBox(width: 8),
                        Text(
                          AppStrings.receiptImage(context), // ✅
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppStrings.selectClearImage(context), // ✅
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // عرض الصورة
                    _buildImagePreview(),

                    const SizedBox(height: 16),

                    // زر رفع الصورة
                    ElevatedButton.icon(
                      onPressed: _pickImage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF0F5392),
                        side: const BorderSide(color: Color(0xFF0F5392)),
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      icon: Icon((_receiptImage != null || _imageBytes != null)
                          ? Icons.edit
                          : Icons.cloud_upload),
                      label: Text((_receiptImage != null || _imageBytes != null)
                              ? AppStrings.changeImage(context) // ✅
                              : AppStrings.uploadReceiptImage(context) // ✅
                          ),
                    ),

                    const SizedBox(height: 32),

                    // زر الإرسال
                    ElevatedButton(
                      onPressed: _isLoading || _isSuccess ? null : _uploadProof,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            _isSuccess ? Colors.green : const Color(0xFF0F5392),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 3,
                              ),
                            )
                          : _isSuccess
                              ? Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.check_circle),
                                    const SizedBox(width: 8),
                                    Text(AppStrings.uploadedSuccessfully(
                                        context)), // ✅
                                  ],
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.send),
                                    const SizedBox(width: 8),
                                    Text(AppStrings.sendToAdmin(context)), // ✅
                                  ],
                                ),
                    ),

                    const SizedBox(height: 16),

                    // زر إلغاء
                    OutlinedButton(
                      onPressed:
                          _isLoading ? null : () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red),
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.close, color: Colors.red),
                          const SizedBox(width: 8),
                          Text(
                            AppStrings.cancel(context), // ✅
                            style: const TextStyle(color: Colors.red),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
