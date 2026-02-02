// transaction_details_page.dart
import 'dart:typed_data';
import 'dart:io';
import 'dart:convert';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:open_file/open_file.dart';

import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/services/financial_service.dart';
import 'package:tenders_platform/shared/models/financial_model.dart';
import 'package:tenders_platform/shared/widgets/app_bar/custom_app_bar.dart';

class TransactionDetailsPage extends StatefulWidget {
  final int transactionId;

  const TransactionDetailsPage({
    super.key,
    required this.transactionId,
  });

  @override
  State<TransactionDetailsPage> createState() => _TransactionDetailsPageState();
}

class _TransactionDetailsPageState extends State<TransactionDetailsPage> {
  final FinancialService _financialService = FinancialService();

  FinancialTransaction? _transaction;
  bool _isLoading = true;
  bool _hasError = false;
  bool _isDownloading = false;

  @override
  void initState() {
    super.initState();
    _loadTransactionDetails();
  }
  Future<Uint8List> _createPdfReceipt() async {
    final pdf = pw.Document();

    final t = _transaction!;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Text(
                  'إيصال الدفع - منصة المناقصات',
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),

              pw.SizedBox(height: 20),
              pw.Divider(),

              _pdfRow('رقم المعاملة:', '#${t.id}'),
              _pdfRow('التاريخ:', t.formattedDate),
              _pdfRow('المبلغ:', '${t.amount.toStringAsFixed(0)} ₪'),
              _pdfRow('الحالة:', t.arabicStatus),
              _pdfRow('النوع:', t.arabicType),

              pw.SizedBox(height: 12),

              pw.Text('الوصف:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text(t.description),

              if (t.tenderTitle != null)
                _pdfRow('المناقصة:', t.tenderTitle!),

              if (t.bankReference != null)
                _pdfRow('المرجع البنكي:', t.bankReference!),

              if (t.transactionNumber != null)
                _pdfRow('رقم المعاملة:', t.transactionNumber!),

              pw.SizedBox(height: 12),
              pw.Divider(),

              if (t.netAmount != null)
                _pdfRow('المبلغ الصافي:', '${t.netAmount!.toStringAsFixed(0)} ₪'),

              if (t.platformFeeProvider != null)
                _pdfRow('العمولة:', '${t.platformFeeProvider!.toStringAsFixed(0)} ₪'),

              pw.SizedBox(height: 12),
              pw.Divider(),

              if (t.senderName != null)
                _pdfRow('المرسل:', t.senderName!),

              if (t.recipientName != null)
                _pdfRow('المستلم:', t.recipientName!),

              if (t.notes != null) ...[
                pw.SizedBox(height: 10),
                pw.Text('ملاحظات:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.Text(t.notes!),
              ],

              pw.Spacer(),

              pw.Center(
                child: pw.Text(
                  'تم إنشاء الإيصال بتاريخ ${DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now())}',
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }
  pw.Widget _pdfRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.Text(value),
        ],
      ),
    );
  }

  Future<void> _loadTransactionDetails() async {
    try {
      print('🔍 جلب تفاصيل معاملة #${widget.transactionId}');

      setState(() {
        _isLoading = true;
        _hasError = false;
      });

      final transaction = await _financialService.getTransactionDetails(widget.transactionId);

      setState(() {
        _transaction = transaction;
        _isLoading = false;
        _hasError = false;
      });

      print('✅ تم تحميل تفاصيل المعاملة بنجاح');

    } catch (e) {
      print('❌ خطأ في تحميل تفاصيل المعاملة: $e');

      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  Future<void> _downloadReceipt() async {
    if (_transaction == null) return;

    setState(() {
      _isDownloading = true;
    });

    try {
      print('📥 بدء تحميل إيصال المعاملة #${widget.transactionId}');

      // محاولة تحميل من الخادم
      Uint8List? pdfBytes;
      try {
        pdfBytes = await _financialService.downloadReceipt(widget.transactionId);
        print('✅ تم تحميل ${pdfBytes.length} بايت من الخادم');
      } catch (e) {
        print('⚠️ فشل تحميل من الخادم: $e');
      }

      // إذا فشل التحميل أو الملف تالف، أنشئ ملف نصي
      if (pdfBytes == null || pdfBytes.isEmpty) {
        pdfBytes = await _createPdfReceipt();
      }


      if (!mounted) return;

      // فتح أو مشاركة الملف
      await _openOrShareFile(pdfBytes);

    } catch (e) {
      print('❌ خطأ في تحميل الإيصال: $e');

      if (!mounted) return;

      _showErrorDialog(e.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isDownloading = false;
        });
      }
    }
  }

  Uint8List _createSimpleTextReceipt() {
    final receipt = '''
===========================================
        إيصال الدفع - منصة المناقصات
===========================================

🔢 رقم المعاملة: #${_transaction!.id}
📅 التاريخ: ${_transaction!.formattedDate}
💰 المبلغ: ${_transaction!.formattedAmount}
🏷️ الحالة: ${_transaction!.arabicStatus}
📋 النوع: ${_transaction!.arabicType}

📝 الوصف:
${_transaction!.description}

${_transaction!.tenderTitle != null ? '🏷️ المناقصة: ${_transaction!.tenderTitle!}' : ''}
${_transaction!.bankReference != null ? '🏦 المرجع البنكي: ${_transaction!.bankReference!}' : ''}
${_transaction!.transactionNumber != null ? '🔢 رقم المعاملة: ${_transaction!.transactionNumber!}' : ''}

💵 المبالغ:
--------
${_transaction!.netAmount != null ? '💰 الصافي: ${_transaction!.netAmount!.toStringAsFixed(0)} ₪' : ''}
${_transaction!.platformFeeProvider != null ? '📊 العمولة: ${_transaction!.platformFeeProvider!.toStringAsFixed(0)} ₪' : ''}

الأطراف:
--------
${_transaction!.senderName != null ? '👤 المرسل: ${_transaction!.senderName!}' : ''}
${_transaction!.recipientName != null ? '👤 المستلم: ${_transaction!.recipientName!}' : ''}

${_transaction!.notes != null ? '📌 ملاحظات: ${_transaction!.notes!}' : ''}
===========================================
📅 تم الإنشاء: ${DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now())}
📍 منصة المناقصات
===========================================
''';

    return Uint8List.fromList(utf8.encode(receipt));
  }

  Future<void> _openOrShareFile(Uint8List fileBytes) async {
    // حاول فتح الملف أولاً
    try {
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/receipt-${_transaction!.id}.pdf');
      await file.writeAsBytes(fileBytes);

      final result = await OpenFile.open(file.path);

      if (result.type == ResultType.done) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم فتح الإيصال'),
            backgroundColor: AppColors.success,
            duration: Duration(seconds: 2),
          ),
        );
        return;
      } else {
        print('⚠️ فشل فتح الملف: ${result.message}');
        throw Exception('تعذر فتح الملف: ${result.message}');
      }
    } catch (e) {
      print('⚠️ فشل فتح الملف: $e');

      // إذا فشل الفتح، شاركه
      await _shareFile(fileBytes);
    }
  }

  Future<void> _shareFile(Uint8List fileBytes) async {
    try {
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/receipt-${_transaction!.id}.txt');
      await file.writeAsBytes(fileBytes);

      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'إيصال الدفع - معاملة #${_transaction!.id}',
      );

    } catch (e) {
      print('❌ فشل مشاركة الملف: $e');
      throw Exception('تعذر فتح أو مشاركة الملف. حاول مرة أخرى.');
    }
  }

  void _showErrorDialog(String error) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('خطأ في تحميل الإيصال'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error, size: 60, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'تعذر تحميل الإيصال:\n\n$error\n\n'
                  'يمكنك:\n'
                  '1. نسخ تفاصيل الإيصال\n'
                  '2. المحاولة مرة أخرى\n'
                  '3. التواصل مع الدعم',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _copyReceiptInfo();
            },
            child: const Text('نسخ التفاصيل'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
  }

  void _copyReceiptInfo() {
    if (_transaction == null) return;

    final receiptInfo = '''
إيصال الدفع - منصة المناقصات
===============================

رقم المعاملة: #${_transaction!.id}
التاريخ: ${_transaction!.formattedDate}
المبلغ: ${_transaction!.formattedAmount}
الحالة: ${_transaction!.arabicStatus}
النوع: ${_transaction!.arabicType}

الوصف: ${_transaction!.description}
${_transaction!.tenderTitle != null ? 'المناقصة: ${_transaction!.tenderTitle!}' : ''}
${_transaction!.bankReference != null ? 'المرجع البنكي: ${_transaction!.bankReference!}' : ''}
${_transaction!.transactionNumber != null ? 'رقم المعاملة: ${_transaction!.transactionNumber!}' : ''}

${_transaction!.netAmount != null ? 'المبلغ الصافي: ${_transaction!.netAmount!.toStringAsFixed(0)} ₪' : ''}
${_transaction!.platformFeeProvider != null ? 'العمولة: ${_transaction!.platformFeeProvider!.toStringAsFixed(0)} ₪' : ''}

${_transaction!.senderName != null ? 'المرسل: ${_transaction!.senderName!}' : ''}
${_transaction!.recipientName != null ? 'المستلم: ${_transaction!.recipientName!}' : ''}
${_transaction!.notes != null ? 'ملاحظات: ${_transaction!.notes!}' : ''}
===============================
''';

    Clipboard.setData(ClipboardData(text: receiptInfo));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم نسخ تفاصيل الإيصال إلى الحافظة'),
        backgroundColor: AppColors.success,
        duration: Duration(seconds: 2),
      ),
    );
  }

  String _getPaymentMethodName(String method) {
    switch (method.toLowerCase()) {
      case 'bank_transfer':
        return 'تحويل بنكي';
      case 'wallet':
        return 'محفظة إلكترونية';
      case 'cash':
        return 'كاش';
      case 'credit_card':
        return 'بطاقة ائتمان';
      default:
        return method;
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes بايت';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} كيلوبايت';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} ميجابايت';
  }

  Widget _buildInfoRow(String label, String value, {bool isAmount = false, bool isImportant = false}) {
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.gray,
                  fontSize: isImportant ? 15 : 14,
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: isAmount ? 18 : (isImportant ? 16 : 14),
                  fontWeight: isAmount ? FontWeight.bold : (isImportant ? FontWeight.w600 : FontWeight.normal),
                  color: isAmount
                      ? (_transaction!.isIncome ? AppColors.success : AppColors.error)
                      : (isImportant ? AppColors.primary : null),
                ),
                textAlign: TextAlign.end,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
    );
  }

  Widget _buildStatusBadge() {
    if (_transaction == null) return Container();

    Color iconColor = _transaction!.statusColor;
    IconData icon = Icons.payment;

    if (_transaction!.type == 'withdrawal') {
      icon = Icons.arrow_upward;
    } else if (_transaction!.type == 'commission') {
      icon = Icons.percent;
    } else if (_transaction!.isIncome) {
      icon = Icons.arrow_downward;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: _transaction!.statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _transaction!.statusColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: iconColor,
            size: 16,
          ),
          const SizedBox(width: 6),
          Text(
            _transaction!.arabicStatus,
            style: TextStyle(
              color: iconColor,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeBadge() {
    if (_transaction == null) return Container();

    Color color;
    switch (_transaction!.type) {
      case 'income':
        color = AppColors.success;
        break;
      case 'withdrawal':
        color = AppColors.error;
        break;
      case 'commission':
        color = AppColors.warning;
        break;
      default:
        color = AppColors.primary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Text(
        _transaction!.arabicType,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildFinancialDetails() {
    if (_transaction == null) return Container();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'التفاصيل المالية',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // المبلغ الإجمالي
            _buildInfoRow(
              'المبلغ الإجمالي:',
              _transaction!.formattedAmount,
              isAmount: true,
              isImportant: true,
            ),

            // المبلغ الصافي (إن وجد)
            if (_transaction!.netAmount != null && _transaction!.netAmount! > 0)
              _buildInfoRow(
                'المبلغ الصافي:',
                '${_transaction!.netAmount!.toStringAsFixed(0)} ₪',
                isImportant: true,
              ),

            // العمولة (إن وجدت)
            if (_transaction!.platformFeeProvider != null && _transaction!.platformFeeProvider! > 0)
              _buildInfoRow(
                'عمولة المنصة:',
                '${_transaction!.platformFeeProvider!.toStringAsFixed(0)} ₪',
              ),

            // نسبة العمولة
            if (_transaction!.platformFeeProvider != null &&
                _transaction!.platformFeeProvider! > 0 &&
                _transaction!.amount > 0)
              _buildInfoRow(
                'نسبة العمولة:',
                '${((_transaction!.platformFeeProvider! / _transaction!.amount) * 100).toStringAsFixed(1)}%',
              ),

            const SizedBox(height: 8),
            const Divider(),
            const SizedBox(height: 8),

            // نوع المعاملة
            _buildInfoRow('نوع المعاملة:', _transaction!.arabicType),

            // الحالة
            _buildInfoRow('حالة المعاملة:', _transaction!.arabicStatus),

            // طريقة الدفع
            if (_transaction!.paymentMethod != null && _transaction!.paymentMethod!.isNotEmpty)
              _buildInfoRow('طريقة الدفع:', _getPaymentMethodName(_transaction!.paymentMethod!)),

            // المرجع البنكي
            if (_transaction!.bankReference != null && _transaction!.bankReference!.isNotEmpty)
              _buildInfoRow('المرجع البنكي:', _transaction!.bankReference!, isImportant: true),

            // رقم المعاملة
            if (_transaction!.transactionNumber != null && _transaction!.transactionNumber!.isNotEmpty)
              _buildInfoRow('رقم المعاملة:', _transaction!.transactionNumber!, isImportant: true),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionInfo() {
    if (_transaction == null) return Container();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'معلومات إضافية',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // التاريخ والوقت
            _buildInfoRow('التاريخ:', _transaction!.formattedDate),

            // اسم المستلم (إن وجد)
            if (_transaction!.recipientName != null && _transaction!.recipientName!.isNotEmpty)
              _buildInfoRow('المستلم:', _transaction!.recipientName!),

            // اسم المرسل (إن وجد)
            if (_transaction!.senderName != null && _transaction!.senderName!.isNotEmpty)
              _buildInfoRow('المرسل:', _transaction!.senderName!),

            // المناقصة المرتبطة (إن وجدت)
            if (_transaction!.tenderTitle != null && _transaction!.tenderTitle!.isNotEmpty)
              _buildInfoRow('المناقصة:', _transaction!.tenderTitle!),

            // ملاحظات (إن وجدت)
            if (_transaction!.notes != null && _transaction!.notes!.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  const Divider(),
                  const SizedBox(height: 8),
                  Text(
                    'ملاحظات:',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.gray,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.lightGray),
                    ),
                    child: Text(
                      _transaction!.notes!,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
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
        title: 'تفاصيل المعاملة',
        actions: [
          if (_transaction != null && !_isDownloading)
            IconButton(
              icon: const Icon(Icons.download),
              onPressed: _downloadReceipt,
              tooltip: 'تحميل الإيصال',
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadTransactionDetails,
            tooltip: 'تحديث',
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return _buildLoading();
    }

    if (_hasError || _transaction == null) {
      return _buildError();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Badges Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildTypeBadge(),
                      const SizedBox(width: 8),
                      _buildStatusBadge(),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Icon
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: _transaction!.statusColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _transaction!.statusColor.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      _transaction!.type == 'withdrawal'
                          ? Icons.arrow_upward
                          : (_transaction!.type == 'commission'
                          ? Icons.percent
                          : Icons.arrow_downward),
                      color: _transaction!.statusColor,
                      size: 36,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Description
                  Text(
                    _transaction!.description,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 20),

                  // Amount
                  Text(
                    _transaction!.formattedAmount,
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: _transaction!.isIncome ? AppColors.success : AppColors.error,
                    ),
                  ),

                  // Net Amount (if different)
                  if (_transaction!.netAmount != null &&
                      _transaction!.netAmount! > 0 &&
                      _transaction!.netAmount! < _transaction!.amount)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'الصافي: ${_transaction!.netAmount!.toStringAsFixed(0)} ₪',
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.gray,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                  const SizedBox(height: 8),

                  // Date
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.calendar_today, size: 16, color: AppColors.gray),
                      const SizedBox(width: 8),
                      Text(
                        _transaction!.formattedDate,
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.gray,
                        ),
                      ),
                    ],
                  ),

                  // ID
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'رقم المعاملة: #${_transaction!.id}',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.gray,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Financial Details
          _buildFinancialDetails(),

          const SizedBox(height: 16),

          // Transaction Info
          _buildTransactionInfo(),

          const SizedBox(height: 16),

          // Actions Section
          if (_transaction!.status == 'pending')
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info, color: AppColors.warning),
                        const SizedBox(width: 8),
                        const Text(
                          'معلقة',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'هذه المعاملة قيد المراجعة. ستتم معالجتها خلال 24-48 ساعة عمل.',
                      style: TextStyle(
                        color: AppColors.gray,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          _contactSupport();
                        },
                        icon: const Icon(Icons.support_agent),
                        label: const Text('تواصل مع الدعم'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Download Receipt Section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.receipt_long, color: AppColors.success),
                      const SizedBox(width: 8),
                      const Text(
                        'إيصال الدفع',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'يمكنك تحميل إيصال الدفع الرسمي للمعاملة.',
                    style: TextStyle(
                      color: AppColors.gray,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isDownloading ? null : _downloadReceipt,
                      icon: _isDownloading
                          ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.white,
                        ),
                      )
                          : const Icon(Icons.download),
                      label: Text(
                        _isDownloading ? 'جاري التحميل...' : 'تحميل الإيصال',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                        foregroundColor: AppColors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        disabledBackgroundColor: AppColors.success.withOpacity(0.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'سيتم حفظ الملف على جهازك.',
                    style: TextStyle(
                      color: AppColors.gray.withOpacity(0.7),
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _contactSupport() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.support_agent, color: AppColors.primary),
            SizedBox(width: 8),
            Text('خدمة العملاء'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('اختر طريقة التواصل:'),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.phone, color: AppColors.primary),
              title: const Text('الاتصال هاتفياً'),
              subtitle: const Text('+966 123 456 789'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.email, color: AppColors.primary),
              title: const Text('البريد الإلكتروني'),
              subtitle: const Text('support@tendersplatform.com'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.chat, color: AppColors.primary),
              title: const Text('الدردشة المباشرة'),
              subtitle: const Text('متاحة 24/7'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: AppColors.primary,
          ),
          const SizedBox(height: 20),
          Text(
            'جاري تحميل تفاصيل المعاملة...',
            style: TextStyle(
              color: AppColors.gray,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'رقم المعاملة: #${widget.transactionId}',
            style: TextStyle(
              color: AppColors.gray.withOpacity(0.7),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 80,
              color: AppColors.error,
            ),
            const SizedBox(height: 20),
            const Text(
              'عذراً، حدث خطأ',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'تعذر تحميل تفاصيل المعاملة',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'المعاملة #${widget.transactionId}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.gray,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: _loadTransactionDetails,
                  icon: const Icon(Icons.refresh),
                  label: const Text('إعادة المحاولة'),
                ),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('العودة'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gray.withOpacity(0.2),
                    foregroundColor: AppColors.gray,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('تقرير عن مشكلة'),
                    content: const Text('هل تريد إرسال تقرير عن هذه المشكلة لفريق الدعم؟'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('لاحقاً'),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('تم إرسال التقرير لفريق الدعم'),
                              backgroundColor: AppColors.success,
                            ),
                          );
                        },
                        child: const Text('إرسال التقرير'),
                      ),
                    ],
                  ),
                );
              },
              child: const Text('تقرير عن المشكلة'),
            ),
          ],
        ),
      ),
    );
  }
}