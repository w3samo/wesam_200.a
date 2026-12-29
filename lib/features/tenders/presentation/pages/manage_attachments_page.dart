import 'package:flutter/material.dart';
import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/services/tender_service.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

class ManageAttachmentsPage extends StatefulWidget {
  final int tenderId;
  final String tenderTitle;

  const ManageAttachmentsPage({
    super.key,
    required this.tenderId,
    required this.tenderTitle,
  });

  @override
  State<ManageAttachmentsPage> createState() => _ManageAttachmentsPageState();
}

class _ManageAttachmentsPageState extends State<ManageAttachmentsPage> {
  final TenderService _tenderService = TenderService();
  List<dynamic> _attachments = [];
  bool _isLoading = true;
  final List<Map<String, dynamic>> _selectedFiles = [];
  final List<TextEditingController> _descriptionControllers = [];
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _loadAttachments();
  }

  @override
  void dispose() {
    for (var controller in _descriptionControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadAttachments() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final attachments =
          await _tenderService.getTenderAttachments(widget.tenderId);

      setState(() {
        _attachments = attachments;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _pickFiles() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: [
          'pdf',
          'doc',
          'docx',
          'jpg',
          'jpeg',
          'png',
          'xls',
          'xlsx',
          'zip',
          'rar'
        ],
      );

      if (result != null) {
        setState(() {
          for (var file in result.files) {
            // معالجة مختلفة لـ Web و Mobile
            if (kIsWeb) {
              // على Web، نستخدم name و bytes فقط
              _selectedFiles.add({
                'name': file.name,
                'size': file.size,
                'bytes': file.bytes,
                'isWeb': true,
              });
            } else {
              // على Mobile، نستخدم path
              final filePath = file.path;
              if (filePath != null) {
                _selectedFiles.add({
                  'name': file.name,
                  'size': file.size,
                  'path': filePath,
                  'isWeb': false,
                });
              }
            }
            _descriptionControllers.add(TextEditingController());
          }
        });
      }
    } catch (e) {
      _showError('تعذر اختيار الملفات');
    }
  }

  Future<void> _uploadFiles() async {
    if (_selectedFiles.isEmpty) {
      _showError('يرجى اختيار ملف واحد على الأقل');
      return;
    }

    setState(() {
      _isUploading = true;
    });

    int successfulUploads = 0;

    for (int i = 0; i < _selectedFiles.length; i++) {
      final file = _selectedFiles[i];
      final description = _descriptionControllers[i].text;
      final fileName = file['name'] as String;
      final isWeb = file['isWeb'] as bool;

      try {
        Map<String, dynamic> result;

        if (isWeb) {
          // رفع ملف على Web
          final bytes = file['bytes'] as List<int>?;
          if (bytes == null) {
            continue;
          }

          result = await _tenderService.uploadTenderAttachment(
            widget.tenderId,
            fileName,
            bytes,
            null, // path يكون null على Web
            description,
          );
        } else {
          // رفع ملف على Mobile
          final filePath = file['path'] as String?;
          if (filePath == null) {
            continue;
          }

          result = await _tenderService.uploadTenderAttachment(
            widget.tenderId,
            fileName,
            null, // bytes تكون null على Mobile
            filePath,
            description,
          );
        }

        if (result['success'] == true) {
          successfulUploads++;
        }
      } catch (e) {
        // Best-effort: failure is intentionally ignored here.
      }
    }

    setState(() {
      _isUploading = false;
      _selectedFiles.clear();
      for (var controller in _descriptionControllers) {
        controller.dispose();
      }
      _descriptionControllers.clear();
    });

    if (successfulUploads > 0) {
      _showSuccess('تم رفع $successfulUploads ملف بنجاح');
      _loadAttachments(); // إعادة تحميل المرفقات
    }
  }

  Future<void> _deleteAttachment(int attachmentId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text('هل أنت متأكد من حذف هذا الملف؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      // No delete-attachment endpoint exists in the API contract yet,
      // so do not pretend the file was deleted.
      _showError('حذف المرفقات غير مفعّل بعد من الخادم');
    }
  }

  void _removeSelectedFile(int index) {
    setState(() {
      _selectedFiles.removeAt(index);
      _descriptionControllers.removeAt(index).dispose();
    });
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
      ),
    );
  }

  Widget _buildAttachmentItem(dynamic attachment) {
    final fileName = attachment['file_name']?.toString() ?? 'ملف';
    final fileSize = attachment['file_size'];
    final description = attachment['description']?.toString() ?? 'بدون وصف';
    final fileType = attachment['file_type']?.toString() ?? '';

    String formattedSize = 'غير معروف';
    if (fileSize != null) {
      if (fileSize < 1024) {
        formattedSize = '$fileSize ب';
      } else if (fileSize < 1024 * 1024) {
        formattedSize = '${(fileSize / 1024).toStringAsFixed(1)} ك.ب';
      } else {
        formattedSize = '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} م.ب';
      }
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          _getFileIcon(fileName),
          color: AppColors.primary,
        ),
        title: Text(fileName),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(description),
            Text(
              '$formattedSize • $fileType',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () {
            final id = attachment['id'];
            if (id != null) {
              _deleteAttachment(id);
            }
          },
        ),
      ),
    );
  }

  Widget _buildSelectedFileItem(int index) {
    final file = _selectedFiles[index];
    final fileName = file['name'] as String;
    final fileSize = file['size'] as int;
    final isWeb = file['isWeb'] as bool;

    String formattedSize;
    if (fileSize < 1024) {
      formattedSize = '$fileSize ب';
    } else if (fileSize < 1024 * 1024) {
      formattedSize = '${(fileSize / 1024).toStringAsFixed(1)} ك.ب';
    } else {
      formattedSize = '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} م.ب';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fileName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '$formattedSize • ${isWeb ? 'Web' : 'Mobile'}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () => _removeSelectedFile(index),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _descriptionControllers[index],
              decoration: const InputDecoration(
                hintText: 'وصف الملف (اختياري)',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.all(8),
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }

  IconData _getFileIcon(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();

    if (['jpg', 'jpeg', 'png', 'gif', 'bmp'].contains(extension)) {
      return Icons.image;
    } else if (['pdf'].contains(extension)) {
      return Icons.picture_as_pdf;
    } else if (['doc', 'docx'].contains(extension)) {
      return Icons.description;
    } else if (['xls', 'xlsx'].contains(extension)) {
      return Icons.table_chart;
    } else if (['zip', 'rar'].contains(extension)) {
      return Icons.archive;
    } else {
      return Icons.insert_drive_file;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(
        title: 'مرفقات المناقصة',
        showBackButton: true,
      ),
      body: Column(
        children: [
          // معلومات المناقصة
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.primary.withValues(alpha: 0.1),
            child: Row(
              children: [
                const Icon(Icons.assignment, color: AppColors.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.tenderTitle,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'رقم المناقصة: #${widget.tenderId}',
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // قسم رفع الملفات الجديدة
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'رفع ملفات جديدة',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                if (_selectedFiles.isNotEmpty)
                  ...List.generate(_selectedFiles.length,
                      (index) => _buildSelectedFileItem(index)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _pickFiles,
                        icon: const Icon(Icons.add),
                        label: const Text('اختيار ملفات'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.lightGray,
                          foregroundColor: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (_selectedFiles.isNotEmpty)
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _isUploading ? null : _uploadFiles,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                          ),
                          child: _isUploading
                              ? const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Text('جاري الرفع'),
                                  ],
                                )
                              : const Text('رفع الملفات'),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),

          // قائمة المرفقات الحالية
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _attachments.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.attach_file,
                              size: 64,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'لا توجد مرفقات',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: ListView.builder(
                          itemCount: _attachments.length,
                          itemBuilder: (context, index) =>
                              _buildAttachmentItem(_attachments[index]),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
