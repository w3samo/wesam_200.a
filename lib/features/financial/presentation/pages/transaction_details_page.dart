import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:open_filex/open_filex.dart';

import 'package:tenders_platform/core/constants/colors.dart';
import 'package:tenders_platform/core/constants/strings.dart'; // âœ… ط¥ط¶ط§ظپط©
import 'package:tenders_platform/core/services/financial_service.dart';
import 'package:tenders_platform/core/utils/download_helper.dart';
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
  String _errorMessage = '';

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
                  AppStrings.paymentReceipt(context as BuildContext), // âœ…
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),

              pw.SizedBox(height: 20),
              pw.Divider(),

              _pdfRow(AppStrings.transactionNumber(context as BuildContext),
                  '#${t.id}'), // âœ…
              _pdfRow(AppStrings.date(context as BuildContext),
                  t.formattedDate), // âœ…
              _pdfRow(AppStrings.amount(context as BuildContext),
                  '${t.amount.toStringAsFixed(0)} شيكل'), // âœ…
              _pdfRow(AppStrings.status(context as BuildContext),
                  t.arabicStatus), // âœ…
              _pdfRow(AppStrings.type(context as BuildContext),
                  t.arabicType), // âœ…

              pw.SizedBox(height: 12),

              pw.Text(AppStrings.description(context as BuildContext),
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)), // âœ…
              pw.Text(t.description),

              if (t.tenderTitle != null)
                _pdfRow(AppStrings.tender(context as BuildContext),
                    t.tenderTitle!), // âœ…

              if (t.bankReference != null)
                _pdfRow(AppStrings.bankReference(context as BuildContext),
                    t.bankReference!), // âœ…

              if (t.transactionNumber != null)
                _pdfRow(AppStrings.transactionRef(context as BuildContext),
                    t.transactionNumber!), // âœ…

              pw.SizedBox(height: 12),
              pw.Divider(),

              if (t.netAmount != null)
                _pdfRow(AppStrings.netAmount(context as BuildContext),
                    '${t.netAmount!.toStringAsFixed(0)} شيكل'), // âœ…

              if (t.platformFeeProvider != null)
                _pdfRow(AppStrings.platformFee(context as BuildContext),
                    '${t.platformFeeProvider!.toStringAsFixed(0)} شيكل'), // âœ…

              pw.SizedBox(height: 12),
              pw.Divider(),

              if (t.senderName != null)
                _pdfRow(AppStrings.sender(context as BuildContext),
                    t.senderName!), // âœ…

              if (t.recipientName != null)
                _pdfRow(AppStrings.recipient(context as BuildContext),
                    t.recipientName!), // âœ…

              if (t.fromUserName != null)
                _pdfRow(AppStrings.from(context as BuildContext),
                    t.fromUserName!), // âœ…

              if (t.toUserName != null)
                _pdfRow(AppStrings.to(context as BuildContext),
                    t.toUserName!), // âœ…

              if (t.notes != null) ...[
                pw.SizedBox(height: 10),
                pw.Text(AppStrings.notes(context as BuildContext),
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold)), // âœ…
                pw.Text(t.notes!),
              ],

              pw.Spacer(),

              pw.Center(
                child: pw.Text(
                  '${AppStrings.generatedOn(context as BuildContext)} ${DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now())}', // âœ…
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
      setState(() {
        _isLoading = true;
        _hasError = false;
        _errorMessage = '';
      });

      final transaction =
          await _financialService.getTransactionDetails(widget.transactionId);

      setState(() {
        _transaction = transaction;
        _isLoading = false;
        _hasError = false;
      });
    } catch (e) {
      setState(() {
        _hasError = true;
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _downloadReceipt() async {
    if (_transaction == null) return;

    setState(() {
      _isDownloading = true;
    });

    try {
      // ط§ط³طھط®ط¯ط§ظ… DownloadHelper ظ„ظ„طھط­ظ…ظٹظ„
      if (_transaction?.canDownloadReceipt == true) {
        await DownloadHelper.downloadReceipt(
          transactionId: _transaction!.id,
          fileName: 'receipt_${_transaction!.id}.pdf',
          context: context,
        );

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.downloadingReceipt(context)), // âœ…
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        // ظ…ط­ط§ظˆظ„ط© طھط­ظ…ظٹظ„ ظ…ظ† ط§ظ„ط®ط§ط¯ظ…
        Uint8List? pdfBytes;
        try {
          pdfBytes =
              await _financialService.downloadReceipt(widget.transactionId);
        } catch (e) {
          // Best-effort: failure is intentionally ignored here.
        }

        // ط¥ط°ط§ ظپط´ظ„ ط§ظ„طھط­ظ…ظٹظ„ ط£ظˆ ط§ظ„ظ…ظ„ظپ طھط§ظ„ظپطŒ ط£ظ†ط´ط¦ ظ…ظ„ظپ ظ†طµظٹ
        if (pdfBytes == null || pdfBytes.isEmpty) {
          pdfBytes = await _createPdfReceipt();
        }

        if (!mounted) return;

        // ظپطھط­ ط£ظˆ ظ…ط´ط§ط±ظƒط© ط§ظ„ظ…ظ„ظپ
        await _openOrShareFile(pdfBytes);
      }
    } catch (e) {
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

  Future<void> _openOrShareFile(Uint8List fileBytes) async {
    // ط­ط§ظˆظ„ ظپطھط­ ط§ظ„ظ…ظ„ظپ ط£ظˆظ„ط§ظ‹
    try {
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/receipt-${_transaction!.id}.pdf');
      await file.writeAsBytes(fileBytes);

      final result = await OpenFilex.open(file.path);

      if (result.type == ResultType.done) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.receiptOpened(context)), // âœ…
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 2),
          ),
        );
        return;
      } else {
        if (!mounted) return;
        throw Exception(
            '${AppStrings.cannotOpenFile(context)}: ${result.message}'); // âœ…
      }
    } catch (e) {
      // ط¥ط°ط§ ظپط´ظ„ ط§ظ„ظپطھط­طŒ ط´ط§ط±ظƒظ‡
      await _shareFile(fileBytes);
    }
  }

  Future<void> _shareFile(Uint8List fileBytes) async {
    try {
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/receipt-${_transaction!.id}.txt');
      await file.writeAsBytes(fileBytes);

      if (!mounted) return;
      await Share.shareXFiles(
        [XFile(file.path)],
        text:
            '${AppStrings.paymentReceipt(context)} - ${AppStrings.transaction(context)} #${_transaction!.id}', // âœ…
      );
    } catch (e) {
      if (!mounted) return;
      throw Exception(AppStrings.cannotShareFile(context)); // âœ…
    }
  }

  void _showErrorDialog(String error) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.errorLoadingReceipt(context)), // âœ…
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error, size: 60, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              '${AppStrings.cannotLoadReceipt(context)}:\n\n$error\n\n'
              '${AppStrings.youCan(context)}:\n'
              '1. ${AppStrings.copyReceiptDetails(context)}\n'
              '2. ${AppStrings.tryAgain(context)}\n'
              '3. ${AppStrings.contactSupport(context)}', // âœ…
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _copyTransactionInfo();
            },
            child: Text(AppStrings.copyDetails(context)), // âœ…
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppStrings.ok(context)), // âœ…
          ),
        ],
      ),
    );
  }

  void _copyTransactionInfo() {
    if (_transaction == null) return;

    final receiptInfo = '''
${AppStrings.paymentReceipt(context)}
===============================

${AppStrings.transactionNumber(context)}: #${_transaction!.id}
${AppStrings.date(context)}: ${_transaction!.formattedDate}
${AppStrings.amount(context)}: ${_transaction!.formattedAmount}
${AppStrings.status(context)}: ${_transaction!.arabicStatus}
${AppStrings.type(context)}: ${_transaction!.arabicType}

${AppStrings.description(context)}: ${_transaction!.description}
${_transaction!.tenderTitle != null ? '${AppStrings.tender(context)}: ${_transaction!.tenderTitle!}' : ''}
${_transaction!.bankReference != null ? '${AppStrings.bankReference(context)}: ${_transaction!.bankReference!}' : ''}
${_transaction!.transactionNumber != null ? '${AppStrings.transactionRef(context)}: ${_transaction!.transactionNumber!}' : ''}

${_transaction!.netAmount != null ? '${AppStrings.netAmount(context)}: ${_transaction!.netAmount!.toStringAsFixed(0)} شيكل' : ''}
${_transaction!.platformFeeProvider != null ? '${AppStrings.platformFee(context)}: ${_transaction!.platformFeeProvider!.toStringAsFixed(0)} شيكل' : ''}

${_transaction!.senderName != null ? '${AppStrings.sender(context)}: ${_transaction!.senderName!}' : ''}
${_transaction!.recipientName != null ? '${AppStrings.recipient(context)}: ${_transaction!.recipientName!}' : ''}
${_transaction!.fromUserName != null ? '${AppStrings.from(context)}: ${_transaction!.fromUserName!}' : ''}
${_transaction!.toUserName != null ? '${AppStrings.to(context)}: ${_transaction!.toUserName!}' : ''}
${_transaction!.notes != null ? '${AppStrings.notes(context)}: ${_transaction!.notes!}' : ''}
===============================
''';

    Clipboard.setData(ClipboardData(text: receiptInfo));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppStrings.receiptDetailsCopied(context)), // âœ…
        backgroundColor: AppColors.success,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String _getPaymentMethodName(String method) {
    switch (method.toLowerCase()) {
      case 'bank_transfer':
        return AppStrings.bankTransfer(context); // âœ…
      case 'wallet':
        return AppStrings.eWallet(context); // âœ…
      case 'cash':
        return AppStrings.cash(context); // âœ…
      case 'credit_card':
        return AppStrings.creditCard(context); // âœ…
      default:
        return method;
    }
  }

  Widget _buildInfoRow(String label, String value,
      {bool isAmount = false, bool isImportant = false}) {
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
                fontWeight: isAmount
                    ? FontWeight.bold
                    : (isImportant ? FontWeight.w600 : FontWeight.normal),
                color: isAmount
                    ? (_transaction!.isIncome
                        ? AppColors.success
                        : AppColors.error)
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

  Widget _buildInfoCard(
      String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.gray,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.black,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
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
        color: _transaction!.statusColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _transaction!.statusColor.withValues(alpha: 0.3),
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
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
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
            Text(
              AppStrings.financialDetails(context), // âœ…
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // ط§ظ„ظ…ط¨ظ„ط؛ ط§ظ„ط¥ط¬ظ…ط§ظ„ظٹ
            _buildInfoRow(
              AppStrings.totalAmount(context), // âœ…
              _transaction!.formattedAmount,
              isAmount: true,
              isImportant: true,
            ),

            // ط§ظ„ظ…ط¨ظ„ط؛ ط§ظ„طµط§ظپظٹ (ط¥ظ† ظˆط¬ط¯)
            if (_transaction!.netAmount != null && _transaction!.netAmount! > 0)
              _buildInfoRow(
                AppStrings.netAmount(context), // âœ…
                '${_transaction!.netAmount!.toStringAsFixed(0)} شيكل',
                isImportant: true,
              ),

            // ط§ظ„ط¹ظ…ظˆظ„ط© (ط¥ظ† ظˆط¬ط¯طھ)
            if (_transaction!.platformFeeProvider != null &&
                _transaction!.platformFeeProvider! > 0)
              _buildInfoRow(
                AppStrings.platformFee(context), // âœ…
                '${_transaction!.platformFeeProvider!.toStringAsFixed(0)} شيكل',
              ),

            // ظ†ط³ط¨ط© ط§ظ„ط¹ظ…ظˆظ„ط©
            if (_transaction!.platformFeeProvider != null &&
                _transaction!.platformFeeProvider! > 0 &&
                _transaction!.amount > 0)
              _buildInfoRow(
                AppStrings.commissionPercentage(context), // âœ…
                '${((_transaction!.platformFeeProvider! / _transaction!.amount) * 100).toStringAsFixed(1)}%',
              ),

            const SizedBox(height: 8),
            const Divider(),
            const SizedBox(height: 8),

            // ظ†ظˆط¹ ط§ظ„ظ…ط¹ط§ظ…ظ„ط©
            _buildInfoRow(AppStrings.transactionType(context),
                _transaction!.arabicType), // âœ…

            // ط§ظ„ط­ط§ظ„ط©
            _buildInfoRow(AppStrings.transactionStatus(context),
                _transaction!.arabicStatus), // âœ…

            // ط·ط±ظٹظ‚ط© ط§ظ„ط¯ظپط¹
            if (_transaction!.paymentMethod != null &&
                _transaction!.paymentMethod!.isNotEmpty)
              _buildInfoRow(AppStrings.paymentMethod(context),
                  _getPaymentMethodName(_transaction!.paymentMethod!)), // âœ…

            // ط§ظ„ظ…ط±ط¬ط¹ ط§ظ„ط¨ظ†ظƒظٹ
            if (_transaction!.bankReference != null &&
                _transaction!.bankReference!.isNotEmpty)
              _buildInfoRow(AppStrings.bankReference(context),
                  _transaction!.bankReference!,
                  isImportant: true), // âœ…

            // ط±ظ‚ظ… ط§ظ„ظ…ط¹ط§ظ…ظ„ط©
            if (_transaction!.transactionNumber != null &&
                _transaction!.transactionNumber!.isNotEmpty)
              _buildInfoRow(AppStrings.transactionRef(context),
                  _transaction!.transactionNumber!,
                  isImportant: true), // âœ…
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
            Text(
              AppStrings.additionalInfo(context), // âœ…
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // ط§ظ„طھط§ط±ظٹط® ظˆط§ظ„ظˆظ‚طھ
            _buildInfoRow(
                AppStrings.date(context), _transaction!.formattedDate), // âœ…

            // ط§ط³ظ… ط§ظ„ظ…ط³طھظ„ظ… (ط¥ظ† ظˆط¬ط¯)
            if (_transaction!.recipientName != null &&
                _transaction!.recipientName!.isNotEmpty)
              _buildInfoRow(AppStrings.recipient(context),
                  _transaction!.recipientName!), // âœ…

            // ط§ط³ظ… ط§ظ„ظ…ط±ط³ظ„ (ط¥ظ† ظˆط¬ط¯)
            if (_transaction!.senderName != null &&
                _transaction!.senderName!.isNotEmpty)
              _buildInfoRow(
                  AppStrings.sender(context), _transaction!.senderName!), // âœ…

            // ظ…ظ†/ط¥ظ„ظ‰ ظ…ظ† ط§ظ„ظƒظˆط¯ ط§ظ„ط¬ط¯ظٹط¯
            if (_transaction!.fromUserName != null &&
                _transaction!.fromUserName!.isNotEmpty)
              _buildInfoRow(
                  AppStrings.from(context), _transaction!.fromUserName!), // âœ…

            if (_transaction!.toUserName != null &&
                _transaction!.toUserName!.isNotEmpty)
              _buildInfoRow(
                  AppStrings.to(context), _transaction!.toUserName!), // âœ…

            // ط§ظ„ظ…ظ†ط§ظ‚طµط© ط§ظ„ظ…ط±طھط¨ط·ط© (ط¥ظ† ظˆط¬ط¯طھ)
            if (_transaction!.tenderTitle != null &&
                _transaction!.tenderTitle!.isNotEmpty)
              _buildInfoRow(AppStrings.tender(context),
                  _transaction!.tenderTitle!), // âœ…

            // ظ…ظ„ط§ط­ط¸ط§طھ (ط¥ظ† ظˆط¬ط¯طھ)
            if (_transaction!.notes != null && _transaction!.notes!.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  const Divider(),
                  const SizedBox(height: 8),
                  Text(
                    AppStrings.notes(context), // âœ…
                    style: const TextStyle(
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

  Widget _buildActionButtons() {
    return Column(
      children: [
        if (_transaction?.canDownloadReceipt == true)
          ElevatedButton(
            onPressed: _downloadReceipt,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              minimumSize: const Size(double.infinity, 50),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.download),
                const SizedBox(width: 8),
                Text(AppStrings.downloadReceipt(context)), // âœ…
              ],
            ),
          ),

        const SizedBox(height: 12),

        // ط²ط± ظ†ط³ط® ط§ظ„ظ…ط¹ظ„ظˆظ…ط§طھ
        OutlinedButton(
          onPressed: _copyTransactionInfo,
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppColors.primary),
            minimumSize: const Size(double.infinity, 50),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.copy),
              const SizedBox(width: 8),
              Text(AppStrings.copyTransactionInfo(context)), // âœ…
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: AppStrings.transactionDetails(context), // âœ…
        showBackButton: true,
        actions: [
          if (_transaction != null &&
              !_isDownloading &&
              _transaction?.canDownloadReceipt != true)
            IconButton(
              icon: const Icon(Icons.download),
              onPressed: _downloadReceipt,
              tooltip: AppStrings.downloadReceipt(context), // âœ…
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadTransactionDetails,
            tooltip: AppStrings.refresh(context), // âœ…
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
                      color: _transaction!.statusColor.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _transaction!.statusColor.withValues(alpha: 0.3),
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
                      color: _transaction!.isIncome
                          ? AppColors.success
                          : AppColors.error,
                    ),
                  ),

                  // Net Amount (if different)
                  if (_transaction!.netAmount != null &&
                      _transaction!.netAmount! > 0 &&
                      _transaction!.netAmount! < _transaction!.amount)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        '${AppStrings.netAmount(context)}: ${_transaction!.netAmount!.toStringAsFixed(0)} شيكل', // âœ…
                        style: const TextStyle(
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
                      const Icon(Icons.calendar_today,
                          size: 16, color: AppColors.gray),
                      const SizedBox(width: 8),
                      Text(
                        _transaction!.formattedDate,
                        style: const TextStyle(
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
                      '${AppStrings.transactionNumber(context)}: #${_transaction!.id}', // âœ…
                      style: const TextStyle(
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

          // ط¥ط¶ط§ظپط© ط§ظ„ظ…ط¹ظ„ظˆظ…ط§طھ ط§ظ„ط¥ط¶ط§ظپظٹط© ط¹ظ„ظ‰ ط´ظƒظ„ ط¨ط·ط§ظ‚ط§طھ
          if (_transaction!.fromUserName != null ||
              _transaction!.toUserName != null) ...[
            Text(
              AppStrings.partyInfo(context), // âœ…
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.black,
              ),
            ),
            const SizedBox(height: 12),

            if (_transaction!.fromUserName != null)
              _buildInfoCard(
                  AppStrings.from(context),
                  _transaction!.fromUserName!,
                  Icons.person_outline,
                  AppColors.info), // âœ…

            if (_transaction!.toUserName != null) ...[
              const SizedBox(height: 8),
              _buildInfoCard(AppStrings.to(context), _transaction!.toUserName!,
                  Icons.person, AppColors.warning), // âœ…
            ],

            const SizedBox(height: 16),
          ],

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
                        const Icon(Icons.info, color: AppColors.warning),
                        const SizedBox(width: 8),
                        Text(
                          AppStrings.pendingStatus(context), // âœ…
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      AppStrings.pendingTransactionMessage(context), // âœ…
                      style: const TextStyle(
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
                        label: Text(AppStrings.contactSupport(context)), // âœ…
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
                      const Icon(Icons.receipt_long, color: AppColors.success),
                      const SizedBox(width: 8),
                      Text(
                        AppStrings.paymentReceipt(context), // âœ…
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    AppStrings.downloadReceiptMessage(context), // âœ…
                    style: const TextStyle(
                      color: AppColors.gray,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ط§ط³طھط®ط¯ط§ظ… ط²ط± ط§ظ„طھط­ظ…ظٹظ„
                  _buildActionButtons(),

                  const SizedBox(height: 8),
                  Text(
                    AppStrings.fileWillBeSaved(context), // âœ…
                    style: TextStyle(
                      color: AppColors.gray.withValues(alpha: 0.7),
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
        title: Row(
          children: [
            const Icon(Icons.support_agent, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(AppStrings.customerService(context)), // âœ…
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppStrings.chooseContactMethod(context)), // âœ…
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.phone, color: AppColors.primary),
              title: Text(AppStrings.phoneCall(context)), // âœ…
              subtitle: const Text('+970 123 456 789'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.email, color: AppColors.primary),
              title: Text(AppStrings.email(context)), // âœ…
              subtitle: const Text('support@tendersplatform.com'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.chat, color: AppColors.primary),
              title: Text(AppStrings.liveChat(context)), // âœ…
              subtitle: Text(AppStrings.available247(context)), // âœ…
              onTap: () {
                Navigator.pop(context);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppStrings.close(context)), // âœ…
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
          const CircularProgressIndicator(
            color: AppColors.primary,
          ),
          const SizedBox(height: 20),
          Text(
            AppStrings.loadingTransactionDetails(context), // âœ…
            style: const TextStyle(
              color: AppColors.gray,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${AppStrings.transactionNumber(context)}: #${widget.transactionId}', // âœ…
            style: TextStyle(
              color: AppColors.gray.withValues(alpha: 0.7),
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
            const Icon(
              Icons.error_outline,
              size: 80,
              color: AppColors.error,
            ),
            const SizedBox(height: 20),
            Text(
              AppStrings.errorOccurred(context), // âœ…
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _errorMessage.isNotEmpty
                  ? _errorMessage
                  : AppStrings.cannotLoadTransactionDetails(context), // âœ…
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${AppStrings.transactionNumber(context)}: #${widget.transactionId}', // âœ…
              textAlign: TextAlign.center,
              style: const TextStyle(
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
                  label: Text(AppStrings.retry(context)), // âœ…
                ),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                  label: Text(AppStrings.goBack(context)), // âœ…
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gray.withValues(alpha: 0.2),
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
                    title: Text(AppStrings.reportProblem(context)), // âœ…
                    content:
                        Text(AppStrings.reportProblemMessage(context)), // âœ…
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(AppStrings.later(context)), // âœ…
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content:
                                  Text(AppStrings.reportSent(context)), // âœ…
                              backgroundColor: AppColors.success,
                            ),
                          );
                        },
                        child: Text(AppStrings.sendReport(context)), // âœ…
                      ),
                    ],
                  ),
                );
              },
              child: Text(AppStrings.reportProblem(context)), // âœ…
            ),
          ],
        ),
      ),
    );
  }
}
